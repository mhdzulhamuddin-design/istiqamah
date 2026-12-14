import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/qari_catalog.dart';
import '../../../core/quran_repository.dart';
import '../../activity/activity_service.dart';
import '../../quran/murottal_download.dart';
import '../models/verse_timestamp.dart';
import '../services/audio_sync_service.dart';
import 'audio_settings_provider.dart';

/// Pemutar murottal global (satu [AudioPlayer] untuk seluruh aplikasi).
///
/// - Playlist per ayat: batas ayat = batas berkas (tepat, bukan perkiraan).
/// - Timeline presisi (ms) diukur dari durasi berkas aktual, di-cache
///   untuk offline. Selama bagian audio belum terukur, ayat aktif diambil
///   dari indeks trek (tetap tepat pada granularitas ayat).
/// - Menyimpan posisi terakhir untuk Smart Continue + mencatat durasi
///   murottal ke dashboard aktivitas.
class MurottalPlayer {
  MurottalPlayer._();

  final AudioPlayer player = AudioPlayer();

  /// true saat audio berbunyi.
  final ValueNotifier<bool> playing = ValueNotifier(false);

  /// Ayat yang sedang berbunyi (1-based), null bila berhenti.
  final ValueNotifier<int?> currentAyah = ValueNotifier(null);

  /// true bila ada playlist yang dimuat (mini player tampil).
  final ValueNotifier<bool> hasContent = ValueNotifier(false);

  /// true bila timeline presisi tersedia untuk posisi saat ini.
  final ValueNotifier<bool> syncReady = ValueNotifier(false);

  int? surahId;
  String surahName = '';
  String qariId = '';
  String qariLabel = '';
  int bitrate = 64;
  int verseCount = 0;

  /// true bila berkas diambil dari CDN cadangan (audio.qurancdn.com).
  bool _viaBackup = false;

  VerseTimeline? _timeline;
  List<int?> _durMs = [];

  /// Basis ayat untuk mode putar-satu-ayat (indeks 0 = ayat ke-[_ayahBase+1]).
  int _ayahBase = 0;
  DateTime? _murottalStart;
  int? _prevIndex;
  bool _manualNav = false;
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    _ready = true;
    await AudioSettingsProvider().loadAll();
    _applyRepeat();
    player.playerStateStream.listen((s) {
      playing.value = s.playing;
      if (s.playing) {
        _murottalStart ??= DateTime.now();
      } else {
        _flushMurottal();
        _saveContinue();
      }
    });
    player.positionStream.listen(_onPosition);
    player.sequenceStateStream.listen((_) => _refreshDurations());
    player.currentIndexStream.listen(_onIndex);
    AudioSettingsProvider().repeatMode.addListener(_applyRepeat);
  }

  void _applyRepeat() {
    player.setLoopMode(switch (AudioSettingsProvider().repeatMode.value) {
      1 => LoopMode.one,
      2 => LoopMode.all,
      _ => LoopMode.off,
    });
  }

  Future<AudioSource> _ayahSource(int ayahInSurah) async {
    final globalAyah =
        QuranRepository.getGlobalAyahNumber(surahId!, ayahInSurah);
    final local =
        await MurottalDownload.localPath(surahId!, qariId, bitrate, globalAyah);
    // Metadata notifikasi latar belakang: surah, ayat, qari.
    final tag = MediaItem(
      id: '${surahId!}:$globalAyah',
      album: surahName,
      title: '$surahName — Ayat $ayahInSurah',
      artist: qariLabel,
    );
    if (local != null) return AudioSource.file(local, tag: tag);
    final qari = qariById(qariId);
    final url = _viaBackup
        ? (qari?.backupUrl(surahId!, ayahInSurah) ??
            MurottalDownload.audioUrl(qariId, bitrate, globalAyah))
        : MurottalDownload.audioUrl(qariId, bitrate, globalAyah);
    return AudioSource.uri(Uri.parse(url), tag: tag);
  }

  /// Putar satu surah penuh, mulai dari [startAyah].
  /// [resumeMs] = posisi dalam ayat awal (Smart Continue).
  Future<void> playSurah({
    required int surahId,
    required String surahName,
    required String qariId,
    required String qariLabel,
    required int bitrate,
    int startAyah = 1,
    int resumeMs = 0,
    bool viaBackup = false,
  }) async {
    this.surahId = surahId;
    this.surahName = surahName;
    this.qariId = qariId;
    this.qariLabel = qariLabel;
    this.bitrate = bitrate;
    _viaBackup = viaBackup;
    try {
      verseCount = QuranRepository.verses(surahId).length;
    } catch (_) {
      verseCount = 0;
    }
    // Surah tidak valid (misalnya dari deep link) tidak punya ayat. Tanpa
    // penjaga ini clamp(0, -1) melempar ArgumentError dan pemutar mati.
    if (verseCount <= 0) {
      hasContent.value = false;
      return;
    }
    _ayahBase = 0;
    _durMs = List<int?>.filled(verseCount, null);
    _timeline =
        await AudioSyncService.loadCached(qariId, bitrate, surahId, verseCount);

    final sources = <AudioSource>[
      for (var n = 1; n <= verseCount; n++) await _ayahSource(n),
    ];
    final startIndex = (startAyah - 1).clamp(0, verseCount - 1);
    await player.setAudioSource(
      ConcatenatingAudioSource(children: sources),
      initialIndex: startIndex,
    );
    // Lanjutkan dari posisi terakhir di dalam ayat (bila ada).
    if (resumeMs > 0) {
      await player.seek(Duration(milliseconds: resumeMs));
    }
    _prevIndex = startIndex;
    hasContent.value = true;
    _refreshDurations();
    await player.play();
    _saveContinue();
  }

  /// Putar satu ayat saja.
  Future<void> playSingle({
    required int surahId,
    required String surahName,
    required int ayah,
    required String qariId,
    required String qariLabel,
    required int bitrate,
    bool viaBackup = false,
  }) async {
    this.surahId = surahId;
    this.surahName = surahName;
    this.qariId = qariId;
    this.qariLabel = qariLabel;
    this.bitrate = bitrate;
    _viaBackup = viaBackup;
    verseCount = 1;
    // Basis ayat: indeks trek 0 mewakili ayat ke-[ayah] pada surah ini.
    _ayahBase = ayah - 1;
    _durMs = [null];
    _timeline = null;
    await player.setAudioSource(await _ayahSource(ayah));
    _prevIndex = 0;
    hasContent.value = true;
    _refreshDurations();
    // Dicatat sebelum menunggu pemutaran selesai: `player.play()` baru
    // complete saat audio berhenti, sehingga kalau ditaruh sesudahnya
    // aktivitas baru tercatat setelah ayat habis.
    ActivityService.recordQuranAyat(1);
    _saveContinue(ayahOverride: ayah);
    await player.play();
  }

  Future<void> togglePlay() async {
    if (playing.value) {
      await pause();
    } else {
      await player.play();
    }
  }

  Future<void> pause() async {
    _flushMurottal();
    _saveContinue();
    await player.pause();
  }

  Future<void> stop() async {
    _flushMurottal();
    _saveContinue();
    await player.stop();
    currentAyah.value = null;
  }

  Future<void> seekTo(Duration position) => player.seek(position);

  /// Tandai navigasi manual supaya jeda otomatis di ayat berikutnya tidak
  /// ikut bekerja.
  ///
  /// Flag ini sengaja dilepas setelah `seek` selesai, bukan di dalam
  /// [_onIndex]. Sebelumnya flag hanya dilepas di `_onIndex`, sementara
  /// `currentIndexStream` dari just_audio memang pernah emits `null` (mis.
  /// saat sequence diganti). Kalau emission `null` itu terjadi sesudah pengguna
  /// menekan Next/Prev, flag-nya terkunci `true` selamanya dan fitur "berhenti
  /// di tiap ayat" mati total tanpa ada error apa pun.
  Future<void> _manualSeek(Future<void> Function() action) async {
    _manualNav = true;
    try {
      await action();
    } finally {
      // Satu giliran frame supaya _onIndex sempat membaca flag ini.
      await Future<void>.delayed(Duration.zero);
      _manualNav = false;
    }
  }

  Future<void> seekToAyah(int ayah) async {
    if (verseCount <= 0) return;
    final index = (ayah - 1).clamp(0, verseCount - 1);
    await _manualSeek(() => player.seek(Duration.zero, index: index));
  }

  Future<void> next() => _manualSeek(player.seekToNext);

  Future<void> prev() => _manualSeek(player.seekToPrevious);

  void cycleRepeat() {
    final next = (AudioSettingsProvider().repeatMode.value + 1) % 3;
    AudioSettingsProvider().setRepeatMode(next);
  }

  /// Baca ulang durasi berkas yang sudah termuat; simpan bila lengkap.
  void _refreshDurations() {
    final seq = player.sequence ?? const <IndexedAudioSource>[];
    if (seq.isEmpty || seq.length != _durMs.length) return;
    var changed = false;
    for (var i = 0; i < seq.length; i++) {
      final d = seq[i].duration;
      if (d != null && _durMs[i] == null) {
        _durMs[i] = d.inMilliseconds;
        changed = true;
      }
    }
    if (changed) {
      _rebuildTimeline();
      _updateSyncReady();
      // Segarkan ayat aktif dengan data terbaru.
      _onPosition(player.position);
    }
  }

  void _rebuildTimeline() {
    final known = <int>[];
    for (final d in _durMs) {
      if (d == null) break;
      known.add(d);
    }
    if (known.isEmpty) {
      _timeline = null;
      return;
    }
    // Gunakan cache bila sudah ada & lengkap; kalau tidak, rakit prefix.
    if (_timeline != null && _timeline!.verses.length == verseCount) return;
    _timeline = VerseTimeline.fromDurations(surahId ?? 0, known);
    if (known.length == verseCount) {
      AudioSyncService.saveCached(qariId, bitrate, surahId ?? 0, _timeline!);
    }
  }

  /// Pemetaan ayat aktif.
  ///
  /// Playlist berisi SATU berkas per ayat, dan `position` just_audio selalu
  /// relatif terhadap berkas yang sedang berbunyi (bukan kumulatif surah),
  /// sehingga batas berkas = batas ayat. Ayat aktif karena itu TEPAT diambil
  /// dari indeks trek (bukan perkiraan durasi).
  int? _ayahFromIndex(int? idx) {
    if (idx == null) return null;
    if (verseCount <= 0) return null;
    if (idx < 0 || idx >= verseCount) return null;
    return idx + 1 + _ayahBase;
  }

  void _onPosition(Duration pos) {
    final ayah = _ayahFromIndex(player.currentIndex);
    if (ayah != currentAyah.value) {
      currentAyah.value = ayah;
      if (ayah != null) _saveContinue(ayahOverride: ayah);
    }
    _updateSyncReady();
  }

  void _onIndex(int? idx) {
    _updateSyncReady();
    if (idx == null) return;
    // Auto Next MATI: jeda di awal ayat berikutnya setelah pindah alami.
    if (!_manualNav &&
        _prevIndex != null &&
        idx != _prevIndex &&
        !AudioSettingsProvider().autoNext.value &&
        playing.value) {
      player.pause();
    }
    _manualNav = false;
    _prevIndex = idx;
  }

  void _updateSyncReady() {
    // Batas ayat = batas berkas, jadi ayat aktif selalu bisa ditentukan
    // selama ada trek yang dimuat (indeks trek, bukan perkiraan durasi).
    syncReady.value = _ayahFromIndex(player.currentIndex) != null;
  }

  /// Timeline terukur (batas ms tiap ayat) untuk surah yang sedang dimuat.
  VerseTimeline? get timeline => _timeline;

  /// Catat durasi dengar ke dashboard aktivitas.
  void _flushMurottal() {
    final start = _murottalStart;
    _murottalStart = null;
    if (start == null) return;
    final seconds = DateTime.now().difference(start).inSeconds;
    if (seconds > 0) {
      ActivityService.recordMurottalSeconds(seconds);
    }
  }

  /// Smart Continue: surah + ayat + posisi terakhir.
  Future<void> _saveContinue({int? ayahOverride}) async {
    if (surahId == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('last_audio_surah', surahId!);
      final ayah = ayahOverride ?? currentAyah.value;
      if (ayah != null) await prefs.setInt('last_audio_ayah', ayah);
      await prefs.setInt('last_audio_pos_ms', player.position.inMilliseconds);
    } catch (e) {
      debugPrint('MurottalPlayer GAGAL simpan posisi terakhir: $e');
    }
  }
}

/// Akses global (pola yang sama dengan prayerProvider).
final murottalPlayer = MurottalPlayer._();

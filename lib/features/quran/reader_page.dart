import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/auth/fitur_terkunci.dart';
import '../../core/qari_catalog.dart';
import '../../core/quran_data.dart';
import '../../core/quran_repository.dart';
import '../../core/settings_provider.dart';
import 'data/bookmark_service.dart';
import 'data/catatan_ayat_service.dart';
import 'juz_data.dart';
import 'providers/last_read_provider.dart';
import 'providers/reading_history_provider.dart';
import '../../app/theme.dart';
import '../activity/activity_service.dart';
import '../audio/providers/audio_settings_provider.dart';
import '../audio/providers/murottal_player.dart';
import '../audio/presentation/mini_audio_player.dart';
import 'murottal_download.dart';
import 'quran_meta.dart';
import 'widgets/quran_pattern.dart';
import 'widgets/verse_card.dart';

class ReaderPage extends ConsumerStatefulWidget {
  final int surahId;

  /// Ayat yang langsung dituju saat halaman dibuka (dari daftar Juz).
  final int? initialAyah;

  /// Langsung putar murottal setelah dibuka (Smart Continue).
  final bool autoPlay;

  const ReaderPage(
      {super.key,
      required this.surahId,
      this.initialAyah,
      this.autoPlay = false});

  @override
  ConsumerState<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends ConsumerState<ReaderPage>
    with WidgetsBindingObserver {
  final Set<String> bookmarks = {};
  final SettingsProvider _settings = SettingsProvider();
  final ScrollController _scrollController = ScrollController();
  double _maxScrollOffset = 0;
  final Map<int, GlobalKey> _verseKeys = {};
  int? _highlightAyah;

  /// Ayat yang activity-nya sudah dicatat. Dipakai supaya catatan hanya
  /// ditambah sebesar selisih baru, bukan dihitung ulang dari nol.
  int _recordedAyat = 0;

  /// Ayat terakhir yang disimpan sebagai posisi baca terakhir.
  int? _lastSavedAyah;

  /// Timer penundaan simpan posisi, supaya tidak menulis ke database pada
  /// setiap frame saat pengguna sedang menggulir.
  Timer? _saveProgressTimer;

  /// Ayat yang sedang dicari oleh [_seekAyah], null kalau tidak ada proses
  /// lompatan yang sedang berjalan.
  int? _jumpTarget;

  /// Batas percobaan [_seekAyah] untuk mencegah pengulangan tak terbatas.
  static const int _maxJumpAttempts = 20;
  int _jumpAttempts = 0;

  /// Kapan terakhir pengguna menggulir manual (penjaga auto-scroll).
  DateTime _lastManualScroll = DateTime.fromMillisecondsSinceEpoch(0);
  bool _autoScrolling = false;

  /// Status unduhan murottal surah ini (qari & kualitas saat ini).
  bool _downloaded = false;
  bool _downloading = false;
  double _dlProgress = 0;

  /// Tinggi area tampilan yang terakhir diketahui, di-cache di
  /// [didChangeDependencies] supaya [_firstVisibleAyah] tetap aman dipanggil
  /// dari `dispose()` (di sana `MediaQuery.of` sudah dilarang).
  double _viewportHeight = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _viewportHeight = MediaQuery.maybeOf(context)?.size.height ?? 0;
  }

  @override
  void initState() {
    super.initState();
    // Diperlukan untuk menyimpan catatan bacaan saat aplikasi masuk latar
    // (tombol Home) atau ditutup dari Recent.
    WidgetsBinding.instance.addObserver(this);
    murottalPlayer.init();
    unawaited(CatatanAyatService.muat().then((_) {
      if (mounted) setState(() {});
    }));
    CatatanAyatService.versi.addListener(_onCatatanBerubah);
    _load();
    _saveLastRead();
    _checkDownloaded();
    _highlightAyah = widget.initialAyah;
    _scrollController.addListener(_trackScroll);
    murottalPlayer.currentAyah.addListener(_onSyncAyah);
    // Lompat ke ayat tujuan (mis. dari daftar Juz) setelah daftar tampil.
    if (widget.initialAyah != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToAyah());
    }
    // Auto-play berdiri sendiri, TIDAK bergantung pada `initialAyah`.
    // Sebelumnya ia berada di dalam blok di atas, sehingga `?play=1` tanpa
    // `?ayah=` (dipakai halaman "Kelola Unduhan") dibuang begitu saja: reader
    // terbuka tanpa suara dan tanpa pesan apa pun.
    if (widget.autoPlay) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _playSurahFrom(widget.initialAyah ?? 1),
      );
    }
  }

  /// Gulir ke ayat tujuan dan pastikan terlihat.
  ///
  /// [GlobalKey.currentContext] hanya bernilai untuk ayat yang sudah
  /// ter-*mount*. Karena SliverList hanya melakukan mount untuk anak di
  /// sekitar area terlihat, ayat tujuan yang jauh dari atas akan punya
  /// `currentContext == null` sehingga lompatan lama gagal diam-diam.
  ///
  /// Strateginya tiga langkah:
  ///  1. perkirakan posisi dari rasio nomor ayat supaya ayat tujuan segera
  ///     mendekati area terlihat;
  ///  2. jika masih belum ter-mount, gulir satu layar ke arah yang benar
  ///     (dibantu [_firstVisibleAyah]) sampai ketemu atau percobaan habis;
  ///  3. baru lompatan presisi ke elemen yang benar-benar ada.
  void _jumpToAyah() {
    final target = widget.initialAyah;
    if (target == null || !mounted) return;
    _jumpTarget = target;
    _jumpAttempts = 0;

    final total = QuranRepository.verses(widget.surahId).length;
    if (total > 0 && _scrollController.hasClients) {
      final max = _scrollController.position.maxScrollExtent;
      if (max > 0) {
        final fraction = (target.clamp(1, total) - 1) / total;
        _scrollController.jumpTo(fraction * max);
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _seekAyah());
  }

  /// Satu langkah [_seekAyah]: cari elemen ayat tujuan, dan bila belum
  /// ada, majukan posisi gulir satu layar ke arah yang benar.
  void _seekAyah() {
    final target = _jumpTarget;
    if (target == null || !mounted) return;

    if (_scrollController.hasClients) {
      final ctx = _verseKeys[target]?.currentContext;
      if (ctx != null) {
        _jumpTarget = null;
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
        return;
      }

      // Berhenti setelah batas percobaan supaya tidak berputar terus.
      if (_jumpAttempts++ >= _maxJumpAttempts) {
        _jumpTarget = null;
        return;
      }

      // Ayat yang sedang terlihat memberi petunjuk arah, tanpa perlu
      // mengetahui tinggi tiap ayat.
      final visible = _firstVisibleAyah();
      if (visible != null && visible != target) {
        final position = _scrollController.position;
        final step = position.viewportDimension * 0.8;
        final next = visible < target
            ? (position.pixels + step).clamp(0.0, position.maxScrollExtent)
            : (position.pixels - step).clamp(0.0, position.maxScrollExtent);
        _scrollController.jumpTo(next);
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _seekAyah());
  }

  void _trackScroll() {
    if (!_scrollController.hasClients) return;
    final offset = _scrollController.offset;
    if (offset > _maxScrollOffset) _maxScrollOffset = offset;
    // Abaikan peristiwa gulir dari auto-scroll sinkronisasi.
    if (!_autoScrolling) {
      _lastManualScroll = DateTime.now();
    }
    // Jadwalkan simpan posisi baca (menunda, bukan tiap frame).
    _scheduleSaveProgress();
  }

  /// Ayat pertama yang terlihat di layar, dipakai sebagai "posisi baca".
  ///
  /// Panjang layar diambil dari [_viewportHeight] yang di-cache, bukan langsung
  /// dari `MediaQuery.of(context)`. Alasannya fungsi ini juga dipanggil dari
  /// `dispose()`, dan `MediaQuery.of` di situ melempar
  /// "Looking up a deactivated widget's ancestor" karena elemen sudah berstatus
  /// defunct sebelum `dispose()` dijalankan.
  int? _firstVisibleAyah() {
    if (!_scrollController.hasClients) return null;
    final screenHeight = _viewportHeight;
    if (screenHeight <= 0) return null;
    for (final entry in _verseKeys.entries) {
      final box = entry.value.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize || !box.attached) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top >= 0 && top < screenHeight) return entry.key;
    }
    return null;
  }

  /// Simpan posisi baca terakhir dengan jeda, mengikuti promise di
  /// [LastReadProvider.saveProgress] supaya kartu "Lanjut Baca" benar-benar
  /// mengetahui ayat terakhir yang dibaca.
  void _scheduleSaveProgress() {
    _saveProgressTimer?.cancel();
    _saveProgressTimer = Timer(
      const Duration(milliseconds: 700),
      _saveProgressNow,
    );
  }

  /// Tulis posisi baca sekarang juga, tanpa menunda.
  void _saveProgressNow() {
    _saveProgressTimer?.cancel();
    _saveProgressTimer = null;
    final ayah = _firstVisibleAyah();
    if (ayah == null || ayah == _lastSavedAyah) return;
    _lastSavedAyah = ayah;
    ref.read(lastReadProvider.notifier).saveProgress(
          surahId: widget.surahId,
          verseNumber: ayah,
        );
    _recordHistory(ayah);
  }

  /// Catat ayat ke "Riwayat Bacaan".
  ///
  /// Tabel `reading_history` tidak pernah terisi karena `addHistory()` tidak
  /// pernah dipanggil dari mana pun - halaman Riwayat karena itu selalu
  /// menampilkan "Belum Ada Riwayat Bacaan". Ini titik yang sama dengan posisi
  /// baca, jadi cukup satu pemicu.
  void _recordHistory(int ayah) {
    // surahName, readAt, dan page sudah diisi sendiri oleh repository.
    unawaited(
      ref
          .read(readingHistoryProvider.notifier)
          .addHistory(
            surahId: widget.surahId,
            verseNumber: ayah,
            juz: JuzData.juzOf(widget.surahId, ayah),
          )
          .catchError((Object e) {
        debugPrint('gagal menyimpan riwayat bacaan: $e');
      }),
    );
  }

  /// Ikuti ayat aktif dari pemutar: highlight + auto-scroll sinkron.
  void _onSyncAyah() {
    if (!mounted) return;
    final ayah = murottalPlayer.currentAyah.value;
    if (ayah == null) return;
    if (murottalPlayer.surahId != widget.surahId) return;
    if (!AudioSettingsProvider().autoScroll.value) return;
    // Jangan ganggu pengguna yang baru saja menggulir manual.
    if (DateTime.now().difference(_lastManualScroll).inSeconds < 4) return;
    final key = _verseKeys[ayah];
    final ctx = key?.currentContext;
    if (ctx == null) return;
    _autoScrolling = true;
    Scrollable.ensureVisible(
      ctx,
      alignment: 0.3,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
    ).whenComplete(() {
      _autoScrolling = false;
      // Tandai agar guliran programatik ini tak dihitung manual.
      _lastManualScroll = DateTime.now();
    });
  }

  /// Catat ayat yang dibaca diam berdasarkan guliran terjauh.
  ///
  /// Dipanggil dari dua tempat: saat lifecycle aplikasi berubah dan saat
  /// halaman dibuang. Pemanggilan kedua tetap dipertahankan sebagai
  /// jaring pengaman, dan karena hanya SELISIH baru yang ditambahkan,
  /// tidak ada risiko ayat terhitung dua kali.
  void _flushSilentReading() {
    if (!_scrollController.hasClients) return;
    final maxExtent = _scrollController.position.maxScrollExtent;
    if (maxExtent <= 0) return;
    final fraction = (_maxScrollOffset / maxExtent).clamp(0.0, 1.0);
    final total = QuranRepository.verses(widget.surahId).length;
    final read = (fraction * total).round();
    final delta = read - _recordedAyat;
    if (delta <= 0) return;
    _recordedAyat = read;
    ActivityService.recordQuranAyat(delta);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Android bisa menghentikan proses tanpa warning saat pengguna menekan
    // Home atau menggeser aplikasi dari Recent. Berbeda dengan `dispose()`,
    // callback ini selalu dipanggil, jadi catatan bacaan dan posisi baca
    // tetap aman.
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _flushSilentReading();
      _saveProgressNow();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _saveProgressTimer?.cancel();
    _flushSilentReading();
    // Disposal tidak boleh menyentuh `ref`, jadi posisi baca terakhir
    // disimpan lewat jalur yang sama seperti saat lifecycle berubah.
    final ayah = _firstVisibleAyah();
    if (ayah != null && ayah != _lastSavedAyah) {
      _lastSavedAyah = ayah;
      unawaited(
        ref.read(lastReadProvider.notifier).saveProgress(
              surahId: widget.surahId,
              verseNumber: ayah,
            ),
      );
    }
    murottalPlayer.currentAyah.removeListener(_onSyncAyah);
    CatatanAyatService.versi.removeListener(_onCatatanBerubah);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    // Bookmark dibaca dari database, bukan SharedPreferences.
    final semua = await BookmarkService.instance.semuaKunci();
    if (!mounted) return;
    setState(() {
      bookmarks
        ..clear()
        ..addAll(semua);
    });
  }

  Future<void> _saveLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_read_surah', widget.surahId);
  }

  int _globalStart() => QuranRepository.getGlobalAyahNumber(widget.surahId, 1);

  /// Cek apakah surah ini sudah punya unduhan lengkap (qari & kualitas
  /// apa pun). Pemutaran memakai varian yang tersimpan, jadi statusnya tidak
  /// boleh bergantung pada pilihan qari/kualitas yang sedang aktif.
  Future<void> _checkDownloaded() async {
    final variant = await MurottalDownload.downloadedVariant(widget.surahId);
    if (mounted) setState(() => _downloaded = variant != null);
  }

  /// Mulai unduh seluruh surah (qari & kualitas saat ini).
  Future<void> _startDownload() async {
    final verses = QuranRepository.verses(widget.surahId);
    setState(() {
      _downloading = true;
      _dlProgress = 0;
    });
    try {
      await MurottalDownload.downloadSurah(
        surahId: widget.surahId,
        qariId: _getQariIdentifier(),
        bitrate: _getAudioQualityBitrate(),
        verseCount: verses.length,
        globalStart: _globalStart(),
        onProgress: (p) {
          if (mounted) setState(() => _dlProgress = p);
        },
      );
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _downloaded = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(terjemahTeks('✓ Surah terunduh, bisa diputar offline'))),
      );
    } on CancelledDownload {
      if (mounted) {
        setState(() => _downloading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(terjemahTeks('Unduhan dibatalkan'))),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _downloading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                terjemahTeks('Gagal mengunduh. Periksa koneksi internet.'))),
      );
    }
  }

  Future<void> _confirmDeleteDownload() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl)),
        title: const Text('Hapus unduhan?', style: TextStyle(fontSize: 17)),
        content: const Text(
          'Berkas audio surah ini akan dihapus dari perangkat.',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(terjemahTeks('Batal')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              // Aksi menghapus memakai warna bahaya dari tema, bukan abu-abu
              // yang sama untuk semua tombol.
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(terjemahTeks('Hapus')),
          ),
        ],
      ),
    );
    if (ok == true) {
      await MurottalDownload.deleteSurah(widget.surahId);
      if (!mounted) return;
      setState(() => _downloaded = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(terjemahTeks('Unduhan surah dihapus'))),
      );
    }
  }

  Widget _downloadButton() {
    final accent = accentColorOnSurface(context);

    if (_downloaded) {
      return IconButton(
        onPressed: _confirmDeleteDownload,
        icon: Icon(Icons.cloud_done_rounded, color: accent),
        tooltip: 'Sudah terunduh — ketuk untuk hapus',
      );
    }
    if (_downloading) {
      return IconButton(
        onPressed: () => MurottalDownload.cancel(widget.surahId),
        tooltip:
            'Mengunduh ${(_dlProgress * 100).round()}% — ketuk untuk batal',
        icon: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            value: _dlProgress,
            strokeWidth: 3,
            color: accent,
          ),
        ),
      );
    }
    return IconButton(
      onPressed: _startDownload,
      icon: Icon(
        Icons.download_for_offline_outlined,
        color: accent,
      ),
      tooltip: 'Unduh surah untuk didengar offline',
    );
  }

  Future<void> _toggle(int n) async {
    // Bookmark hanya ditulis kalau pengguna sudah masuk. Menahan di sini,
    // bukan di BookmarkService, karena tempat dialog "Masuk dulu" perlu
    // BuildContext dan service tidak memilikinya.
    final k = BookmarkService.kunci(widget.surahId, n);
    bool? kiniDitandai;
    final jalan = await Writer(ref).jalankan(
      context,
      () async {
        kiniDitandai = await BookmarkService.instance.toggle(
          widget.surahId,
          n,
        );
      },
      fitur: 'bookmark',
    );
    if (!mounted || !jalan) return;
    setState(() {
      kiniDitandai! ? bookmarks.add(k) : bookmarks.remove(k);
    });
  }

  String _getQariIdentifier() =>
      qariByLabel(_settings.selectedQari.value).everyAyahId;

  int _getAudioQualityBitrate() {
    final qualityMap = {
      'Standar': 64,
      'Tinggi': 128,
      'Sangat Tinggi': 192,
    };
    return qualityMap[_settings.audioQuality.value] ?? 64;
  }

  /// Qari, bitrate, dan CDN efektif untuk pemutaran.
  ///
  /// Varian terunduh diutamakan supaya bisa diputar tanpa jaringan. Kalau
  /// belum ada unduhan, sumber dicari lewat [MurottalDownload.resolvePlayback]
  /// yang juga berpindah ke CDN cadangan bila CDN utama bermasalah.
  Future<({String qari, int bitrate, bool viaBackup})> _effectiveAudio() async {
    final variant = await MurottalDownload.downloadedVariant(widget.surahId);
    if (variant != null) {
      return (
        qari: variant['qari'] as String,
        bitrate: variant['bitrate'] as int,
        viaBackup: false,
      );
    }
    final audio = await MurottalDownload.resolvePlayback(
      qariByLabel(_settings.selectedQari.value),
      _getAudioQualityBitrate(),
    );
    return (
      qari: audio.qari.everyAyahId,
      bitrate: audio.bitrate,
      viaBackup: audio.viaBackup,
    );
  }

  void _audioError([Object? error]) {
    if (!mounted) return;
    // Detail teknis tetap masuk log supaya 403/404 dan perangkat tanpa
    // koneksi bisa dibedakan saat menelusuri laporan.
    if (error != null) debugPrint('Gagal memutar murottal: $error');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              terjemahTeks('Gagal memutar audio. Periksa koneksi internet.'))),
    );
  }

  /// Interupsi bukan kegagalan: just_audio melempar ini saat sumber lama
  /// digantikan sumber baru (mis. pengguna menekan Putar dua kali). Dulu
  /// exception ini ikut ditangkap dan memunculkan pesan "koneksi internet"
  /// padahal audio yang baru justru sedang diputar.
  static bool _isInterruption(Object e) => e is PlayerInterruptedException;

  Future<void> _playAyah(int ayahNumber) async {
    try {
      final surah = QuranRepository.surah(widget.surahId);
      final audio = await _effectiveAudio();
      await murottalPlayer.playSingle(
        surahId: widget.surahId,
        surahName: surah?.latin ?? 'Surah ${widget.surahId}',
        ayah: ayahNumber,
        qariId: audio.qari,
        qariLabel: _settings.selectedQari.value,
        bitrate: audio.bitrate,
        viaBackup: audio.viaBackup,
      );
    } catch (e) {
      if (_isInterruption(e)) return;
      _audioError(e);
    }
  }

  Future<void> _stopAudio() => murottalPlayer.stop();

  Future<void> _playSurah() => _playSurahFrom(1);

  Future<void> _playSurahFrom(int startAyah) async {
    try {
      final surah = QuranRepository.surah(widget.surahId);
      final audio = await _effectiveAudio();
      await murottalPlayer.playSurah(
        surahId: widget.surahId,
        surahName: surah?.latin ?? 'Surah ${widget.surahId}',
        qariId: audio.qari,
        qariLabel: _settings.selectedQari.value,
        bitrate: audio.bitrate,
        startAyah: startAyah,
        viaBackup: audio.viaBackup,
      );
    } catch (e) {
      if (_isInterruption(e)) return;
      _audioError(e);
    }
  }

  /// Salin ayat beserta terjemahan dan sumbernya.
  ///
  /// Sebelumnya tombol "lainnya" hanya menampilkan pesan bahwa fitur salin
  /// akan datang. Karena pengguna sudah terbiasa menyalin ayat untuk dibagikan,
  /// aksi ini sekarang langsung bekerja.
  void _onCatatanBerubah() {
    if (mounted) setState(() {});
  }

  /// Buka editor catatan untuk satu ayat.
  Future<void> _tulisCatatan(VerseInfo verse) async {
    final pengendali = TextEditingController(
      text: CatatanAyatService.untuk(widget.surahId, verse.number)?.teks ?? '',
    );
    final teks = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Catatan Ayat ${verse.number}'),
        content: TextField(
          controller: pengendali,
          autofocus: true,
          maxLines: 5,
          maxLength: 500,
          decoration: const InputDecoration(
            hintText: 'Tulis renungan atau catatanmu...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          if (CatatanAyatService.untuk(widget.surahId, verse.number) != null)
            TextButton(
              onPressed: () async {
                await CatatanAyatService.hapus(
                  widget.surahId,
                  verse.number,
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text('Hapus'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, pengendali.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    pengendali.dispose();
    if (teks == null || !mounted) return;
    await CatatanAyatService.simpan(widget.surahId, verse.number, teks);
  }

  Future<void> _copyVerse(VerseInfo verse) async {
    final surah = QuranRepository.surah(widget.surahId);
    final label = surah?.latin ?? 'Surah ${widget.surahId}';
    final teks = '${verse.arabic}\n\n"${verse.translation}"\n\n'
        '(QS. $label: ${verse.number})';
    await Clipboard.setData(ClipboardData(text: teks));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(terjemahTeks('Ayat disalin ke papan klip'))),
    );
  }

  /// Pengaturan baca cepat: ukuran teks, terjemahan, dan transliterasi.
  ///
  /// Sebelumnya semua pengaturan ini hanya bisa diubah dari halaman
  /// Pengaturan, sehingga pembaca harus keluar dari surah yang sedang dibaca.
  /// Sheet ini menjaga konteks bacaan tetap terbuka.
  Future<void> _showReadingSettings() {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => _ReadingSettingsSheet(settings: _settings),
    );
  }

  @override
  Widget build(BuildContext context) {
    final surah = QuranRepository.surah(widget.surahId);
    final verses = QuranRepository.verses(widget.surahId);

    if (surah == null) {
      return Scaffold(
        appBar: AppBar(title: Text(terjemahTeks('Surah tidak ditemukan'))),
        body: Center(child: Text(terjemahTeks('Surah tidak ditemukan'))),
      );
    }

    final juz = JuzData.juzOf(widget.surahId, 1) ?? 1;
    final accent = accentColorOnSurface(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 62,
        titleSpacing: 4,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              surah.latin,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                height: 1.2,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Juz $juz • ${surah.verses} ayat',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: mutedTextColor(context),
              ),
            ),
          ],
        ),
        actions: [
          _downloadButton(),
          ListenableBuilder(
            listenable: murottalPlayer.playing,
            builder: (context, _) {
              final active = murottalPlayer.surahId == widget.surahId &&
                  murottalPlayer.playing.value;
              return IconButton(
                onPressed: active ? _stopAudio : _playSurah,
                icon: Icon(
                  active
                      ? Icons.stop_circle_rounded
                      : Icons.play_circle_fill_rounded,
                  color: accent,
                  size: 26,
                ),
                tooltip: active ? 'Stop' : 'Putar Surah',
              );
            },
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, color: accent, size: 22),
            tooltip: 'Menu lainnya',
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            onSelected: (value) {
              switch (value) {
                case 'settings':
                  _showReadingSettings();
                  break;
                case 'bookmark':
                  context.push('/bookmark');
                  break;
                case 'history':
                  context.push('/reading-history');
                  break;
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'settings',
                child: _MenuRow(
                  icon: Icons.text_fields_rounded,
                  label: 'Pengaturan baca',
                ),
              ),
              PopupMenuItem(
                value: 'bookmark',
                child: _MenuRow(
                  icon: Icons.bookmark_border_rounded,
                  label: 'Bookmark saya',
                ),
              ),
              PopupMenuItem(
                value: 'history',
                child: _MenuRow(
                  icon: Icons.history_rounded,
                  label: 'Riwayat bacaan',
                ),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: AnimatedBuilder(
            animation: _scrollController,
            builder: (context, _) {
              var progress = 0.0;
              if (_scrollController.hasClients &&
                  _scrollController.position.hasContentDimensions) {
                final max = _scrollController.position.maxScrollExtent;
                if (max > 0) {
                  progress = (_scrollController.offset / max).clamp(0.0, 1.0);
                }
              }
              return LinearProgressIndicator(
                value: progress,
                minHeight: 3,
                backgroundColor: accent.withValues(alpha: 0.10),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              );
            },
          ),
        ),
      ),
      // Mini player sinkron (sembunyi sendiri bila tak ada audio).
      bottomNavigationBar: const MiniAudioPlayer(),
      body: Column(
        children: [
          // Quran Content
          Expanded(
            child: ListenableBuilder(
              listenable: murottalPlayer.hasContent,
              builder: (context, _) => ListView(
                controller: _scrollController,
                // Mini player sudah memakai SafeArea. Saat player tampil,
                // jangan tambahkan inset sistem lagi. Saat player kosong,
                // isi halaman tetap perlu menghindari tombol navigasi sistem.
                padding: EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  murottalPlayer.hasContent.value
                      ? AppSpacing.bottomContent
                      : AppSpacing.bottomContentWithSafeArea(context),
                ),
                children: [
                  _buildHeader(surah),
                  const SizedBox(height: 20),
                  ...verses.map((v) => Container(
                        key: _verseKeys.putIfAbsent(
                          v.number,
                          () => GlobalKey(),
                        ),
                        child: _verse(v),
                      )),
                  _buildSurahNavigation(surah),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(SurahInfo surah) {
    final primary = AppColors.primary;
    final juz = JuzData.juzOf(surah.id, 1) ?? 1;
    final showBismillah = surah.id != 1 && surah.id != 9;

    return Container(
      decoration: BoxDecoration(
        gradient: SettingsProvider().headerGradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadow.melayang(primary),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(child: QuranPattern(opacity: 0.2)),
          Positioned(
            top: -80,
            right: -48,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.14),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _HeaderChip(
                      icon: Icons.place_outlined,
                      label: placeLabel(surah.place),
                    ),
                    _HeaderChip(
                      icon: Icons.format_list_numbered_rounded,
                      label: '${surah.verses} ayat',
                    ),
                    _HeaderChip(
                      icon: Icons.layers_rounded,
                      label: 'Juz $juz',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  surah.arabic,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 41,
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                    letterSpacing: 0.2,
                    color: Colors.white,
                    fontFamilyFallback: kFontCadanganArab,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  surah.latin,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  surah.meaning,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.76),
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 12,
                        color: AppColors.gold.withValues(alpha: 0.9),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ListenableBuilder(
                        listenable: murottalPlayer.playing,
                        builder: (context, _) {
                          final active =
                              murottalPlayer.surahId == widget.surahId &&
                                  murottalPlayer.playing.value;
                          return FilledButton.icon(
                            onPressed: active ? _stopAudio : _playSurah,
                            icon: Icon(
                              active
                                  ? Icons.stop_rounded
                                  : Icons.play_arrow_rounded,
                              size: 20,
                            ),
                            label: Text(
                              active ? 'Hentikan Murottal' : 'Putar Surah',
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: primary,
                              minimumSize: const Size.fromHeight(46),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Tooltip(
                      message: 'Pengaturan baca',
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: _showReadingSettings,
                          child: SizedBox(
                            width: 48,
                            height: 46,
                            child: Icon(
                              Icons.text_fields_rounded,
                              color: Colors.white.withValues(alpha: 0.95),
                              size: 21,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (showBismillah) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Text(
                      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 19,
                        height: 1.8,
                        color: Colors.white.withValues(alpha: 0.92),
                        fontFamilyFallback: kFontCadanganArab,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Kartu penutup setelah ayat terakhir: ajakan berpindah surah tanpa harus
  /// kembali ke daftar terlebih dahulu.
  Widget _buildSurahNavigation(SurahInfo surah) {
    final previous = surah.id > 1 ? QuranRepository.surah(surah.id - 1) : null;
    final next = surah.id < QuranRepository.surahs.length
        ? QuranRepository.surah(surah.id + 1)
        : null;
    if (previous == null && next == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = accentColorOnSurface(context);

    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
        boxShadow: isDark ? null : AppShadow.kartu(AppColors.primary),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_rounded, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Selesai membaca ${surah.latin}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Lanjutkan ke surah berikutnya atau kembali sebentar.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: mutedTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (previous != null)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openSurah(previous.id),
                    icon: Icon(Icons.arrow_back_rounded, size: 17),
                    label: Text(terjemahTeks('Sebelumnya')),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(42),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                  ),
                ),
              if (previous != null && next != null) const SizedBox(width: 10),
              if (next != null)
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _openSurah(next.id),
                    icon: Icon(Icons.arrow_forward_rounded, size: 17),
                    label: Text(terjemahTeks('Berikutnya')),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(42),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _openSurah(int surahId) {
    context.pushReplacement('/quran/$surahId');
  }

  Widget _verse(VerseInfo v) {
    final isTarget = _highlightAyah == v.number;
    final bookmarked = bookmarks.contains('${widget.surahId}:${v.number}');

    return ListenableBuilder(
      listenable: Listenable.merge([
        murottalPlayer.currentAyah,
        murottalPlayer.playing,
        AudioSettingsProvider().highlightAyat,
      ]),
      builder: (context, _) {
        final sameSurah = murottalPlayer.surahId == widget.surahId;
        final active =
            sameSurah && murottalPlayer.currentAyah.value == v.number;
        final highlighted =
            isTarget || (active && AudioSettingsProvider().highlightAyat.value);
        final sounding = active && murottalPlayer.playing.value;

        return ValueListenableBuilder<double>(
          valueListenable: _settings.arabicFontSize,
          builder: (context, arabicSize, _) {
            return ValueListenableBuilder<double>(
              valueListenable: _settings.translationFontSize,
              builder: (context, translationSize, _) {
                return ValueListenableBuilder<bool>(
                  valueListenable: _settings.showTranslation,
                  builder: (context, showTranslation, _) {
                    return ValueListenableBuilder<bool>(
                      valueListenable: _settings.showTransliteration,
                      builder: (context, showTransliteration, _) {
                        return VerseCard(
                          verse: v,
                          highlighted: highlighted,
                          active: active,
                          sounding: sounding,
                          bookmarked: bookmarked,
                          arabicSize: arabicSize,
                          translationSize: translationSize,
                          showTranslation: showTranslation,
                          showTransliteration: showTransliteration,
                          onBookmark: () => _toggle(v.number),
                          onPlay: () {
                            if (sounding) {
                              _stopAudio();
                            } else {
                              _playAyah(v.number);
                            }
                          },
                          onCopy: () => _copyVerse(v),
                          catatan:
                              CatatanAyatService.untuk(widget.surahId, v.number)
                                  ?.teks,
                          onCatatan: () => _tulisCatatan(v),
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

/// Chip kecil di header surah: tempat turun, jumlah ayat, dan juz.
class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: Colors.white.withValues(alpha: 0.76),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu baris menu di popup appbar pembaca.
class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: mutedTextColor(context)),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

/// Panel pengaturan baca yang bisa dibuka tanpa meninggalkan surah.
class _ReadingSettingsSheet extends StatelessWidget {
  const _ReadingSettingsSheet({required this.settings});

  final SettingsProvider settings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([
        settings.arabicFontSize,
        settings.translationFontSize,
        settings.showTranslation,
        settings.showTransliteration,
      ]),
      builder: (context, _) {
        final arabicSize = settings.arabicFontSize.value;
        final translationSize = settings.translationFontSize.value;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            AppSpacing.bottomContentWithSafeArea(context),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      Icons.text_fields_rounded,
                      color: accentColorOnSurface(context),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Pengaturan baca',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          'Sesuaikan kenyamanan membaca',
                          style: TextStyle(
                            fontSize: 11,
                            color: mutedTextColor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: settings.resetFontSizes,
                    child: Text(terjemahTeks('Reset')),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: arabicSize,
                        height: 1.9,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurface,
                        fontFamilyFallback: kFontCadanganArab,
                      ),
                    ),
                    if (settings.showTranslation.value) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Dengan nama Allah Yang Maha Pengasih, '
                        'Maha Penyayang.',
                        style: TextStyle(
                          fontSize: translationSize,
                          height: 1.5,
                          color: bodyTextColor(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _FontSizeControl(
                label: 'Ukuran teks Arab',
                value: arabicSize,
                min: SettingsProvider.arabicFontMin,
                max: SettingsProvider.arabicFontMax,
                onChanged: settings.setArabicFontSize,
              ),
              const SizedBox(height: 10),
              _FontSizeControl(
                label: 'Ukuran terjemahan',
                value: translationSize,
                min: SettingsProvider.translationFontMin,
                max: SettingsProvider.translationFontMax,
                onChanged: settings.setTranslationFontSize,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _QuickSizeChip(
                    label: 'Kecil',
                    onTap: () => settings.applyFontScale(0.85),
                  ),
                  _QuickSizeChip(
                    label: 'Sedang',
                    onTap: () => settings.applyFontScale(1),
                  ),
                  _QuickSizeChip(
                    label: 'Besar',
                    onTap: () => settings.applyFontScale(1.2),
                  ),
                  _QuickSizeChip(
                    label: 'Ekstra',
                    onTap: () => settings.applyFontScale(1.4),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  children: [
                    SwitchListTile.adaptive(
                      value: settings.showTranslation.value,
                      onChanged: settings.setShowTranslation,
                      secondary: Icon(
                        Icons.translate_rounded,
                        color: accentColorOnSurface(context),
                        size: 20,
                      ),
                      title: const Text(
                        'Terjemahan',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: const Text(
                        'Tampilkan arti ayat',
                        style: TextStyle(fontSize: 11),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      dense: true,
                    ),
                    Divider(
                      height: 1,
                      indent: 14,
                      endIndent: 14,
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                    SwitchListTile.adaptive(
                      value: settings.showTransliteration.value,
                      onChanged: settings.setShowTransliteration,
                      secondary: Icon(
                        Icons.record_voice_over_rounded,
                        color: accentColorOnSurface(context),
                        size: 20,
                      ),
                      title: const Text(
                        'Transliterasi',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: const Text(
                        'Tampilkan bacaan Latin',
                        style: TextStyle(fontSize: 11),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      dense: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Pengatur satu ukuran font dengan slider dan tombol langkah.
class _FontSizeControl extends StatelessWidget {
  const _FontSizeControl({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = accentColorOnSurface(context);
    final current = value.clamp(min, max).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                '${current.round()}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ),
          ],
        ),
        Row(
          children: [
            _StepButton(
              icon: Icons.remove_rounded,
              onPressed: current <= min
                  ? null
                  : () => onChanged((current - 1).clamp(min, max).toDouble()),
            ),
            Expanded(
              child: Slider(
                value: current,
                min: min,
                max: max,
                divisions: (max - min).round(),
                onChanged: onChanged,
              ),
            ),
            _StepButton(
              icon: Icons.add_rounded,
              onPressed: current >= max
                  ? null
                  : () => onChanged((current + 1).clamp(min, max).toDouble()),
            ),
          ],
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(
            icon,
            size: 18,
            color: onPressed == null
                ? scheme.onSurface.withValues(alpha: 0.3)
                : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _QuickSizeChip extends StatelessWidget {
  const _QuickSizeChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ActionChip(
      label: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      backgroundColor: scheme.surface,
      side: BorderSide(
        color: scheme.outlineVariant.withValues(alpha: 0.7),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
    );
  }
}

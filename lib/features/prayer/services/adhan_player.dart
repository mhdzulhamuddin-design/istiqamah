import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

/// Player khusus untuk adzan, memakai engine `audioplayers` yang TERPISAH
/// dari `just_audio`/`just_audio_background`.
///
/// Alasan: `just_audio_background` hanya mendukung SATU [AudioPlayer]
/// (milik murottal). Membuat player just_audio kedua untuk adzan membuat
/// antrean background tercampur dan playback gagal. Dengan engine terpisah,
/// adzan bisa bunyi tanpa mengganggu murottal.
///
/// Fitur: volume adzan tersimpan (0.0–1.0) + getar berdenyut selama adzan
/// berbunyi (bisa dimatikan lewat preferensi `adhan_vibrate`).
class AdhanPlayer {
  AdhanPlayer._() {
    // Getar harus berhenti sendiri ketika adzan selesai. Sebelumnya tidak ada
    // listener sama sekali atas selesai-nya playback, sehingga [_isPlaying]
    // tetap `true` dan HP bergetar 1,2 detik tiap 3 detik terus berlanjut
    // sampai pengguna menekan tombol Tutup.
    _player.onPlayerComplete.listen((_) {
      _isPlaying = false;
      _stopVibration();
    });
    _player.onPlayerStateChanged.listen((state) {
      if (state == PlayerState.stopped) {
        _isPlaying = false;
        _stopVibration();
      }
    });
  }
  static final AdhanPlayer _instance = AdhanPlayer._();
  static AdhanPlayer get instance => _instance;

  static const String _volumeKey = 'adhan_volume';
  static const String _vibrateKey = 'adhan_vibrate';

  final AudioPlayer _player = AudioPlayer(playerId: 'adhan_player');
  bool _isPlaying = false;
  String? _currentPrayer;
  double _volume = 1.0;
  Timer? _vibrateTimer;

  bool get isPlaying => _isPlaying;
  String? get currentPrayer => _currentPrayer;
  double get volume => _volume;

  Future<void> _configure() async {
    try {
      await _player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: true,
            stayAwake: true,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.alarm,
            audioFocus: AndroidAudioFocus.gain,
          ),
        ),
      );
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.setVolume(_volume);
    } catch (e) {
      debugPrint('AdhanPlayer configure gagal: $e');
    }
  }

  /// Putar adzan untuk sholat tertentu.
  Future<void> playAdhan(String prayerName) async {
    try {
      await _player.stop();
      _isPlaying = true;
      _currentPrayer = prayerName;

      _volume = await getAdzanVolume();
      await _configure();
      await _player.play(AssetSource('audio/adzan.mp3'));
      // Set ulang volume SETELAH play agar pasti menempel di platform
      // (sebagian device mengabaikan setVolume saat player idle).
      try {
        await _player.setVolume(_volume);
      } catch (e) {
        debugPrint('AdhanPlayer set volume setelah play gagal: $e');
      }
      await _saveLastAdhan(prayerName);
      await _startVibration();
      debugPrint('AdhanPlayer: memutar adzan $prayerName (vol=$_volume)');
    } catch (e) {
      debugPrint('AdhanPlayer GAGAL: $e');
      _isPlaying = false;
      _currentPrayer = null;
      rethrow;
    }
  }

  /// Hentikan adzan yang sedang diputar (sekaligus hentikan getar).
  Future<void> stop() async {
    _stopVibration();
    try {
      await _player.stop();
    } catch (e) {
      debugPrint('AdhanPlayer stop gagal: $e');
    }
    _isPlaying = false;
    _currentPrayer = null;
  }

  // ========== VOLUME ADZAN (0.0 – 1.0, tersimpan) ==========

  /// Ambil volume adzan tersimpan (default 1.0 = 100%).
  Future<double> getAdzanVolume() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getDouble(_volumeKey) ?? 1.0).clamp(0.0, 1.0);
    } catch (_) {
      return 1.0;
    }
  }

  /// Ubah volume adzan, langsung berlaku bila sedang berbunyi.
  Future<void> setAdzanVolume(double value) async {
    _volume = value.clamp(0.0, 1.0);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_volumeKey, _volume);
    } catch (e) {
      debugPrint('AdhanPlayer GAGAL simpan volume: $e');
    }
    try {
      await _player.setVolume(_volume);
    } catch (e) {
      debugPrint('AdhanPlayer set volume gagal: $e');
    }
  }

  // ========== GETAR SAAT ADZAN ==========

  /// True bila getar adzan diaktifkan pengguna (default: aktif).
  Future<bool> isVibrateEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_vibrateKey) ?? true;
    } catch (e) {
      debugPrint('AdhanPlayer GAGAL baca setelan getar: $e');
      return true;
    }
  }

  /// Ubah preferensi getar adzan.
  Future<void> setVibrateEnabled(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_vibrateKey, value);
    } catch (e) {
      debugPrint('AdhanPlayer GAGAL simpan setelan getar: $e');
    }
    if (!value) _stopVibration();
  }

  /// Denyut getar berulang selama adzan berbunyi (pola 1 detik getar,
  /// 2 detik jeda). Berhenti sendiri saat adzan selesai, dan juga saat
  /// [stop] dipanggil.
  Future<void> _startVibration() async {
    _stopVibration();
    try {
      if (!await isVibrateEnabled()) return;
      if (!await Vibration.hasVibrator()) return;
      // Denyut pertama langsung, lalu diulang tiap 3 detik.
      await Vibration.vibrate(duration: 1200);
      _vibrateTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
        try {
          if (_isPlaying) {
            await Vibration.vibrate(duration: 1200);
          }
        } catch (e) {
          debugPrint('AdhanPlayer denyut getar gagal: $e');
        }
      });
    } catch (e) {
      debugPrint('AdhanPlayer vibrate gagal: $e');
    }
  }

  void _stopVibration() {
    _vibrateTimer?.cancel();
    _vibrateTimer = null;
    try {
      Vibration.cancel();
    } catch (e) {
      debugPrint('AdhanPlayer stop getar gagal: $e');
    }
  }

  /// Simpan waktu adzan terakhir untuk setiap sholat.
  Future<void> _saveLastAdhan(String prayerName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'last_adhan_$prayerName',
        DateTime.now().toIso8601String(),
      );
    } catch (e) {
      debugPrint('AdhanPlayer GAGAL simpan waktu adzan $prayerName: $e');
    }
  }

  /// Ambil waktu adzan terakhir.
  Future<DateTime?> getLastAdhan(String prayerName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString('last_adhan_$prayerName');
      if (str != null) return DateTime.parse(str);
    } catch (e) {
      debugPrint('AdhanPlayer GAGAL baca waktu adzan $prayerName: $e');
    }
    return null;
  }

  void dispose() {
    _stopVibration();
    _player.dispose();
  }
}

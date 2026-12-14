import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan sinkronisasi murottal (tersimpan permanen).
class AudioSettingsProvider {
  static final AudioSettingsProvider _instance =
      AudioSettingsProvider._internal();
  factory AudioSettingsProvider() => _instance;
  AudioSettingsProvider._internal();

  /// Highlight ayat yang sedang berbunyi.
  final ValueNotifier<bool> highlightAyat = ValueNotifier(true);

  /// Gulir otomatis ke ayat aktif.
  final ValueNotifier<bool> autoScroll = ValueNotifier(true);

  /// Lanjut otomatis ke ayat berikutnya.
  final ValueNotifier<bool> autoNext = ValueNotifier(true);

  /// 0 = Mati, 1 = Ulangi ayat, 2 = Ulangi surah.
  final ValueNotifier<int> repeatMode = ValueNotifier(0);

  Future<void> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    highlightAyat.value = prefs.getBool('audio_highlight') ?? true;
    autoScroll.value = prefs.getBool('audio_autoscroll') ?? true;
    autoNext.value = prefs.getBool('audio_autonext') ?? true;
    repeatMode.value = prefs.getInt('audio_repeat') ?? 0;
  }

  Future<void> setHighlight(bool v) async {
    highlightAyat.value = v;
    (await SharedPreferences.getInstance()).setBool('audio_highlight', v);
  }

  Future<void> setAutoScroll(bool v) async {
    autoScroll.value = v;
    (await SharedPreferences.getInstance()).setBool('audio_autoscroll', v);
  }

  Future<void> setAutoNext(bool v) async {
    autoNext.value = v;
    (await SharedPreferences.getInstance()).setBool('audio_autonext', v);
  }

  Future<void> setRepeatMode(int v) async {
    repeatMode.value = v.clamp(0, 2);
    (await SharedPreferences.getInstance())
        .setInt('audio_repeat', repeatMode.value);
  }
}

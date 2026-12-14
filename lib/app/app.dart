import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/settings_provider.dart';
import '../features/news/kabar_islam_page.dart';
import '../features/activity/istiqamah_page.dart';
import '../features/video/kajian_page.dart';
import '../features/home/home_page.dart';
import '../features/quran/surah_list_page.dart';
import '../features/quran/reader_page.dart';
import '../features/quran/presentation/reading_history_page.dart';
import '../features/bookmark/bookmark_page.dart';
import '../features/search/search_page.dart';
import '../features/home/all_features_page.dart';
import '../features/settings/settings_page.dart';
import '../features/settings/edit_profil_page.dart';
import '../features/notifications/pemberitahuan_page.dart';
import '../features/support/support_pages.dart';
import '../features/prayer/presentation/prayer_schedule_page.dart';
import '../features/prayer/presentation/prayer_history_page.dart';
import '../features/prayer/presentation/prayer_statistics_page.dart';
import '../features/backup/backup_page.dart';
import '../features/prayer/presentation/panduan_sholat_page.dart';
import '../features/prayer/presentation/prayer_reminder_settings_page.dart';
import '../features/prayer/presentation/adhan_alarm_page.dart';
import '../features/prayer/location_page.dart';
import '../features/qiblat/qiblat_page.dart';
import '../features/doa/doa_page.dart';
import '../features/tasbih/tasbih_page.dart';
import '../features/splash/splash_page.dart';
import '../features/calendar/hijri_calendar_page.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/daftar_page.dart';
import '../features/auth/presentation/lupa_sandi_page.dart';
import '../core/auth/auth_providers.dart';
import '../core/sync/sinkronisasi_service.dart';
import '../shared/widgets/exit_on_back_press.dart';
import '../features/audio/presentation/audio_player_page.dart';
import '../features/audio/presentation/audio_settings_page.dart';
import '../features/audio/presentation/audio_downloads_page.dart';
import '../features/ads/konfigurasi_iklan.dart';
import '../features/ads/pengatur_app_open.dart';
import 'theme.dart';

final themeModeProvider = ValueNotifier(ThemeMode.light);

class IstiqamahApp extends ConsumerWidget {
  const IstiqamahApp({super.key});
  static final router = GoRouter(initialLocation: '/splash', routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
    // Tab utama: tombol back HP menutup aplikasi (double-press).
    GoRoute(
      path: '/',
      builder: (_, __) => const ExitOnBackPress(child: HomePage()),
    ),
    GoRoute(
      path: '/quran',
      builder: (_, __) => const ExitOnBackPress(child: SurahListPage()),
    ),
    GoRoute(
      path: '/all-surahs',
      builder: (_, __) => const AllSurahsPage(),
    ),
    GoRoute(
      path: '/prayer-times',
      builder: (_, __) => const ExitOnBackPress(child: PrayerSchedulePage()),
    ),
    GoRoute(
      path: '/istiqamah',
      builder: (_, __) => const IstiqamahPage(),
    ),
    GoRoute(
      path: '/settings',
      builder: (_, __) => const ExitOnBackPress(child: SettingsPage()),
    ),
    GoRoute(
      path: '/edit-profil',
      builder: (_, __) => const EditProfilPage(),
    ),
    GoRoute(
      path: '/pemberitahuan',
      builder: (_, __) => const PemberitahuanPage(),
    ),
    GoRoute(
      path: '/quran/:id',
      builder: (_, s) {
        // Deep link bisa ditulis siapa saja. `int.parse` pada `/quran/abc`
        // melempar FormatException, dan `/quran/999` membuat reader mencari
        // surah yang tidak ada. Jepit ke rentang 1..114 supaya aplikasi tidak
        // crashing hanya karena URL salah.
        final mentah = int.tryParse(s.pathParameters['id'] ?? '');
        final surahId =
            (mentah == null || mentah < 1 || mentah > 114) ? 1 : mentah;
        return ReaderPage(
          surahId: surahId,
          initialAyah: int.tryParse(s.uri.queryParameters['ayah'] ?? ''),
          autoPlay: s.uri.queryParameters['play'] == '1',
        );
      },
    ),
    GoRoute(path: '/bookmark', builder: (_, __) => const BookmarkPage()),
    GoRoute(path: '/search', builder: (_, __) => const SearchPage()),
    GoRoute(
      path: '/all-features',
      builder: (_, __) => const AllFeaturesPage(),
    ),
    GoRoute(
      path: '/kabar-islam',
      builder: (_, __) => const KabarIslamPage(),
    ),
    GoRoute(
      path: '/kajian',
      builder: (_, __) => const KajianPage(),
    ),
    GoRoute(path: '/help', builder: (_, __) => const HelpCenterPage()),
    GoRoute(path: '/privacy', builder: (_, __) => const PrivacyPolicyPage()),
    GoRoute(path: '/about', builder: (_, __) => const AboutPage()),
    GoRoute(path: '/feedback', builder: (_, __) => const FeedbackPage()),
    GoRoute(
        path: '/prayer-history', builder: (_, __) => const PrayerHistoryPage()),
    GoRoute(
        path: '/prayer-statistics',
        builder: (_, __) => const PrayerStatisticsPage()),
    GoRoute(
        path: '/prayer-reminders',
        builder: (_, __) => const PrayerReminderSettingsPage()),
    GoRoute(
        path: '/panduan-sholat', builder: (_, __) => const PanduanSholatPage()),
    GoRoute(path: '/backup', builder: (_, __) => const BackupPage()),
    GoRoute(path: '/location', builder: (_, __) => const LocationPage()),
    GoRoute(path: '/qiblat', builder: (_, __) => const QiblatPage()),
    GoRoute(path: '/doa', builder: (_, __) => const DoaPage()),
    GoRoute(path: '/tasbih', builder: (_, __) => const TasbihPage()),
    GoRoute(path: '/calendar', builder: (_, __) => const HijriCalendarPage()),
    // Autentikasi bersifat opsional. Aplikasi ini offline-first, jadi tidak
    // ada penjaga rute yang memaksa masuk: pengguna yang tidak punya akun
    // tetap bisa memakai semua fitur lokal. Halaman ini dipakai saat
    // pengguna ingin menyinkronkan data.
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/daftar', builder: (_, __) => const DaftarPage()),
    GoRoute(path: '/lupa-sandi', builder: (_, __) => const LupaSandiPage()),
    GoRoute(path: '/audio-player', builder: (_, __) => const AudioPlayerPage()),
    GoRoute(
        path: '/audio-settings', builder: (_, __) => const AudioSettingsPage()),
    GoRoute(
        path: '/audio-downloads',
        builder: (_, __) => const AudioDownloadsPage()),
    GoRoute(
        path: '/reading-history',
        builder: (_, __) => const ReadingHistoryPage()),
    GoRoute(
      path: '/adhan-alarm',
      builder: (_, s) => AdhanAlarmPage(
        prayerName: s.uri.queryParameters['prayer'] ?? 'Shalat',
        locationName: s.uri.queryParameters['location'] ?? '',
      ),
    ),
  ]);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Sinkronisasi dijalankan tepat setelah pengguna berhasil masuk, bukan
    // saat aplikasi dibuka. Menjalankannya di awal akan mengirim data lokal
    // ke cloud sebelum pengguna sempat memutuskan apa pun, dan itu sama
    // dengan menimpa data akun dengan data perangkat ini.
    ref.listen(authStateProvider, (sebelum, sesudah) {
      final uid = sesudah.valueOrNull?.uid;
      if (uid == null) return;
      // Tidak menunggu: sinkronisasi berjalan di latar belakang dan
      // kegagalannya tidak boleh menghalangi aplikasi.
      unawaited(SinkronisasiService.instance.sinkronkan(uid));
    });

    return ValueListenableBuilder(
      valueListenable: themeModeProvider,
      builder: (_, mode, __) => ValueListenableBuilder<String>(
        valueListenable: SettingsProvider().headerTheme,
        builder: (context, themeId, __) => ValueListenableBuilder<String>(
          valueListenable: SettingsProvider().bahasa,
          builder: (context, kodeBahasa, __) => MaterialApp.router(
            title: 'Istiqamah',
            debugShowCheckedModeBanner: false,
            theme: buildLightTheme(SettingsProvider().headerPrimary),
            darkTheme: buildDarkTheme(SettingsProvider().headerPrimary),
            themeMode: mode,
            locale: SettingsProvider().locale,
            supportedLocales: const [Locale('id'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: router,
            // Pengatur App Open Ad membungkus seluruh aplikasi, karena iklannya
            // muncul saat aplikasi masuk ke latar depan, bukan saat pengguna
            // menekan tombol tertentu.
            builder: (context, child) => KonfigurasiIklan.diaktifkan
                ? PengaturAppOpen(child: child ?? const SizedBox.shrink())
                : (child ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}

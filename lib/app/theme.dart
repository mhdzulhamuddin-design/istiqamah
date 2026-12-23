import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/settings_provider.dart';

/// Warna inti aplikasi.
///
/// Identitas visualnya dijaga: hijau zamrud sebagai warna utama, krem hangat
/// sebagai latar, dan emas sebagai aksen. Perubahan modernize yang dilakukan
/// sengaja tidak mengubah identitas ini, hanya membuat penggunaannya konsisten.
class AppColors {
  /// Aksen emas. Nama lama [secondary] masih dipakai banyak halaman, jadi
  /// keduanya disediakan. [gold] yang dipakai untuk kode baru.
  ///
  /// Dipakai untuk sorotan tipis, bukan sebagai warna dominan, karena
  /// kontrasnya terhadap krem terlalu rendah untuk teks.
  static const Color gold = Color(0xFFD4AF37);

  /// Aksen emas yang lebih gelap, untuk teks di atas krem.
  static const Color goldTua = Color(0xFF9A7B1F);

  /// Emas terang untuk ikon/teks di atas kartu gelap.
  static const Color goldLight = Color(0xFFF2D27A);

  /// Alias lama untuk [gold]. Dipakai oleh halaman yang belum dimigrasi.
  static const Color secondary = gold;

  /// Latar terang. Putih kehijauan yang lembut: lebih bersih dari krem lama,
  /// tapi tetap memberi ruang bagi kartu putih untuk terlihat melayang.
  static const Color cream = Color(0xFFF5F8F6);

  /// Latar gelap. Biru-hijau tua, bukan hitam murni, supaya tidak menyilaukan
  /// dan tetap selaras dengan aksen emerald.
  static const Color dark = Color(0xFF0F1714);

  /// Permukaan kartu pada tema gelap.
  static const Color darkSurface = Color(0xFF18231E);

  static const Color textLight = Color(0xFFF8F6F0);
  static const Color textDark = Color(0xFF1A1A1A);

  /// Warna utama mengikuti tema header yang dipilih di Pengaturan,
  /// sehingga seluruh layar ikut berganti warna.
  static Color get primary => SettingsProvider().headerPrimary;
  static Color get primaryDark => SettingsProvider().headerDark;
}

/// Skala radius.
///
/// Sebelumnya tiap layar menulis angka sendiri (12, 16, 20, 24...) sehingga
/// sudut kartu berbeda-beda antar halaman dan itu yang paling sering membuat
/// tampilan terasa tidak konsisten. Angka di sini dipakai seragam.
class AppRadius {
  const AppRadius._();

  /// Chip kecil, tag, badge.
  static const double sm = 12;

  /// Input, tombol kecil.
  static const double md = 16;

  /// Kartu. Nilai paling sering dipakai.
  static const double lg = 22;

  /// Kartu besar, sheet, dialog.
  static const double xl = 28;

  /// Lingkaran penuh, dipakai untuk avatar dan tombol bulat.
  static const double full = 999;
}

/// Skala jarak.
///
/// Pokok margin 4 agar mudah diingat: semua jarak kelipatan 4.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;

  /// Jarak standar antar-kartu. Nilai yang paling sering dipakai.
  static const double xl = 20;

  static const double xxl = 28;

  /// Jarak konten ke tepi bawah halaman.
  ///
  /// tidak perlu menambahkan `viewPadding.bottom` lagi. Bottom navigation
  /// sudah memakai `SafeArea`, jadi menambahkan inset sistem sekali lagi
  /// membuat ruang kosong di bawah konten terlihat terlalu jauh.
  static const double bottomContent = lg;

  /// Padding bawah untuk halaman yang tidak memakai bottom navigation.
  ///
  /// Halaman seperti ini masih perlu menghindari tombol navigasi sistem,
  /// jadi inset bawah ditambahkan ke jarak dasar.
  static double bottomContentWithSafeArea(BuildContext context) =>
      bottomContent + MediaQuery.viewPaddingOf(context).bottom;
}

/// Bayangan halus untuk kartu.
///
/// elevation bawaan Material menghasilkan bayangan yang terlalu gelap untuk
/// latar krem, dan membuat tampilan terasa berat. Bayangan di sini dibuat
/// dari warna primer dengan alpha rendah, jadi selalu serasi dengan tema
/// warna pilihan pengguna.
class AppShadow {
  const AppShadow._();

  /// Bayangan standar untuk kartu yang datar di atas krem.
  static List<BoxShadow> kartu(Color warna) => <BoxShadow>[
        BoxShadow(
          color: warna.withValues(alpha: 0.06),
          blurRadius: 12,
          offset: const Offset(0, 3),
        ),
        BoxShadow(
          color: warna.withValues(alpha: 0.03),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
      ];

  /// Bayangan untuk elemen yang melayang, misalnya header lengket.
  static List<BoxShadow> melayang(Color warna) => <BoxShadow>[
        BoxShadow(
          color: warna.withValues(alpha: 0.12),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  /// Bayangan berlapis untuk kartu beranda bergaya modern.
  ///
  /// Lapisan pertama menjaga kartu tetap terangkat dari latar krem, lapisan
  /// kedua memberi pantulan warna tema yang tipis. Di mode gelap bayangan
  /// hitam lebih dalam karena kontras latar memang rendah.
  static List<BoxShadow> modern(Color warna, {bool dark = false}) =>
      <BoxShadow>[
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? 0.38 : 0.045),
          blurRadius: dark ? 30 : 24,
          offset: Offset(0, dark ? 12 : 10),
        ),
        BoxShadow(
          color: warna.withValues(alpha: dark ? 0.20 : 0.07),
          blurRadius: dark ? 16 : 14,
          offset: const Offset(0, 3),
        ),
      ];
}

/// Font cadangan untuk huruf Arab.
///
/// Font bawaan Material (Roboto) tidak memuat glif Arab, jadi tanpa daftar
/// ini teks Arab akan bergantung sepenuhnya pada pencarian font bawaan sistem.
/// Android punya Noto Naskh Arabic, tapi menuliskannya eksplisit membuat
/// perilakunya sama di semua perangkat dan tidak berubah kalau nama font
/// bawaan sistem ikut berubah.
const List<String> kFontCadanganArab = <String>[
  'Noto Naskh Arabic',
  'Noto Sans Arabic',
  'Traditional Arabic',
  'Geeza Pro',
];

/// Tema terang. [primary] mengikuti pilihan warna header di Pengaturan.
ThemeData buildLightTheme(Color primary) {
  final scheme = ColorScheme.fromSeed(
    seedColor: primary,
    brightness: Brightness.light,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Roboto',
    fontFamilyFallback: kFontCadanganArab,
    scaffoldBackgroundColor: AppColors.cream,

    // Skala tipografi diambil dari ColorScheme supaya kontras teks sudah
    // dijamin oleh Flutter, bukan ditebak manual.
    textTheme: _teksSkala(scheme, Colors.black.withValues(alpha: 0.54)),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.6),
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      // Bayangan diberi warna primer, bukan abu-abu bawaan Material.
      // elevation wajib di sini: tanpa itu shadowColor tidak dihitung sama
      // sekali dan kartu tetap terlihat datar.
      elevation: 1,
      shadowColor: primary.withValues(alpha: 0.10),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.textDark,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.2,
        color: AppColors.textDark,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: primary.withValues(alpha: 0.12),
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      elevation: 0,
      height: 68,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? primary : scheme.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
        final isSelected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: isSelected ? 25 : 23,
          color: isSelected
              ? primary
              : scheme.onSurfaceVariant.withValues(alpha: 0.65),
        );
      }),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: TextStyle(color: scheme.onInverseSurface, fontSize: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.full),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.full),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.full),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      side: BorderSide.none,
      showCheckmark: false,
      backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
      selectedColor: primary.withValues(alpha: 0.16),
      labelStyle: const TextStyle(fontWeight: FontWeight.w700),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? scheme.onPrimary : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? primary
            : scheme.surfaceContainerHighest,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: primary,
      linearTrackColor: primary.withValues(alpha: 0.12),
      circularTrackColor: primary.withValues(alpha: 0.12),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}

/// Tema gelap. [primary] mengikuti pilihan warna header di Pengaturan.
ThemeData buildDarkTheme(Color primary) {
  final scheme = ColorScheme.fromSeed(
    seedColor: primary,
    brightness: Brightness.dark,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Roboto',
    fontFamilyFallback: kFontCadanganArab,
    scaffoldBackgroundColor: AppColors.dark,
    textTheme: _teksSkala(scheme, Colors.white.withValues(alpha: 0.62)),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.5),
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: AppColors.darkSurface,
      // Di latar gelap, bayangan nyaris tidak terlihat. Yang benar-benar
      // memisahkan kartu dari latar adalah garis tipis, jadi di tema gelap
      // garis yang jadi pemisah utama dan elevation diturunkan.
      elevation: 0,
      shadowColor: primary.withValues(alpha: 0.10),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.09)),
      ),
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.textLight,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.2,
        color: AppColors.textLight,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.darkSurface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: primary.withValues(alpha: 0.24),
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      elevation: 0,
      height: 68,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected
              ? Color.lerp(primary, Colors.white, 0.45)
              : Colors.white.withValues(alpha: 0.62),
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
        final isSelected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: isSelected ? 25 : 23,
          color: isSelected
              ? Color.lerp(primary, Colors.white, 0.45)
              : Colors.white.withValues(alpha: 0.55),
        );
      }),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: TextStyle(color: scheme.onInverseSurface, fontSize: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.full),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.full),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.full),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      side: BorderSide.none,
      showCheckmark: false,
      backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
      selectedColor: primary.withValues(alpha: 0.28),
      labelStyle: const TextStyle(fontWeight: FontWeight.w700),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? scheme.onPrimary : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? primary
            : scheme.surfaceContainerHighest,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: primary,
      linearTrackColor: primary.withValues(alpha: 0.2),
      circularTrackColor: primary.withValues(alpha: 0.2),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}

/// Tipografi dasar.
///
/// Dimodifikasi sedikit dari bawaan ColorScheme: ukuran judul diperkecil
/// supaya tidak-too dominating, dan [kSecondary] dipakai untuk teks sekunder
/// di banyak halaman sebagai pengganti `Colors.grey.shade600` yang sekarang
/// dipakai bergantian-gantian.
TextTheme _teksSkala(ColorScheme scheme, Color secondary) {
  final dasar = Typography.material2021(platform: TargetPlatform.android).black;
  return TextTheme(
    displaySmall: dasar.displaySmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -1.0,
      height: 1.12,
    ),
    headlineMedium: dasar.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.7,
      height: 1.18,
    ),
    headlineSmall: dasar.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.6,
      height: 1.18,
    ),
    titleLarge: dasar.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
      height: 1.22,
    ),
    titleMedium: dasar.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
      height: 1.3,
    ),
    titleSmall: dasar.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    bodyLarge: dasar.bodyLarge?.copyWith(height: 1.5),
    bodyMedium: dasar.bodyMedium?.copyWith(height: 1.5),
    bodySmall: dasar.bodySmall?.copyWith(height: 1.45),
    // labelLarge dipakai semua tombol. Ukurannya ditetapkan di sini, bukan di
    // filledButtonTheme, karena textStyle di situ diterapkan lewat
    // DefaultTextStyle sehingga keluarga fontnya hilang dan teks jatuh ke font
    // bawaan mesin.
    labelLarge: dasar.labelLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),
  ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
}

/// Terjemahan antarmuka sesuai bahasa yang dipilih pengguna.
AppStrings strings(BuildContext context) =>
    AppStrings(SettingsProvider().bahasa.value);

/// Versi tanpa [BuildContext], untuk teks di widget statis/konstanta.
String terjemahTeks(String teks) =>
    AppStrings(SettingsProvider().bahasa.value).terjemah(teks);

/// Widget ikon untuk sebuah [IconData].
///
/// Kalau [asset] diberikan, aset gambar lokal yang dipakai (ilustrasi warna).
/// Jika tidak, memakai [Icon] Material biasa yang diwarnai [color].
Widget appIcon(
  IconData icon, {
  Color? color,
  double size = 24,
  String? asset,
  bool circular = false,
}) {
  if (asset != null) {
    // Aset ikon berisi simbol transparan; latar gradasi dan bingkai emas
    // digambar di sini supaya warnanya mengikuti tema yang dipilih pengguna
    // (emerald, toska, biru, ungu, marun, abu gelap, senja).
    return ValueListenableBuilder<String>(
      valueListenable: SettingsProvider().headerTheme,
      builder: (context, _, __) {
        final tema = SettingsProvider();
        final radius = circular ? size / 2 : size * 0.24;
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [tema.headerPrimary, tema.headerDark],
            ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: AppColors.gold.withValues(alpha: 0.78),
              width: size >= 40 ? 1.5 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Image.asset(
              asset,
              width: size,
              height: size,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
        );
      },
    );
  }
  return Icon(icon, color: color, size: size);
}

/// Ikon fitur dengan jarak padding yang sama seperti di grid Beranda.
///
/// [size] adalah diameter wadah, bukan ukuran gambar. Ukuran ikon dihitung
/// dari wadah dikurangi padding, supaya ikon selalu berada di dalamnya.
Widget appFeatureIcon(
  IconData icon, {
  Color? color,
  double size = 54,
  String? asset,
  bool circular = false,
}) {
  // Aset ikon baru sudah memakai bingkai membulat sendiri, jadi paddingnya
  // tipis agar simbol tampil besar di dalam wadah. Ikon Material tetap
  // diberi ruang lebih karena glifnya tidak punya bingkai.
  final padding = size * (asset != null ? 2 / 54 : 8 / 54);
  return Padding(
    padding: EdgeInsets.all(padding),
    child: appIcon(
      icon,
      color: color,
      size: size - padding * 2,
      asset: asset,
      circular: circular,
    ),
  );
}

/// Warna aksen tema yang tetap terbaca di atas permukaan terang maupun gelap.
///
/// Warna utama (hijau zamrud, marun, dan seterusnya) cukup gelap. Di tema
/// gelap, warna itu nyaris menyatu dengan latar sehingga ikon dan teks aksen
/// perlu dicampur putih. Di tema terang, warna aslinya sudah tepat.
Color accentColorOnSurface(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark
      ? Color.lerp(AppColors.primary, Colors.white, 0.52)!
      : AppColors.primary;
}

/// Warna teks sekunder yang terbaca di tema terang maupun gelap.
Color mutedTextColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? Colors.grey.shade400
        : Colors.grey.shade600;

/// Warna teks isi (terjemahan) yang mengikuti tema.
Color bodyTextColor(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.85);

/// Latar halaman fitur: putih dengan sentuhan mint tipis di tema terang,
/// dan latar gelap tema di mode malam.
///
/// Dipakai halaman Jadwal Shalat, Riwayat, Statistik, dan Panduan agar terasa
/// satu keluarga dengan Beranda dan Al-Qur'an.
Color pageBackgroundColor(BuildContext context) {
  final theme = Theme.of(context);
  if (theme.brightness == Brightness.dark) {
    return theme.scaffoldBackgroundColor;
  }
  return Color.alphaBlend(
    AppColors.primary.withValues(alpha: 0.035),
    Colors.white,
  );
}

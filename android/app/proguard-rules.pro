# Aturan R8 / ProGuard untuk Istiqamah.
#
# Berkas ini dipakai hanya untuk build release (minifyEnabled +
# shrinkResources). Tanpa berkas ini, Gradle gagal karena proguardFiles
# merujuk file yang tidak ada.
#
# Prinsipnya: JANGAN menebak-nebak nama kelas internal pustaka.
#
# Percobaan pertama berkas ini berisi tebakan seperti
# "-keep class * extends io. DriftGeneratedSchema" dan
# "-keep,allowobfuscation class * extends _i1.$Something". Keduanya tidak
# ada di pustaka mana pun, dan R8 menolak mengompilasinya. Salah satunya
# bahkan gagal karena spasi di dalam nama kelas, sehingga R8 membacanya
# sebagai dua hal terpisah.
#
# Sebaliknya, tiap pustaka di bawah sudah membawa aturannya sendiri dan AgP
# mengambilnya otomatis: flutter, flutter_local_notifications, just_audio,
# audio_service, youtube_player_flutter, drift, path_provider, url_launcher,
# gson.
#
# Jadi di sini hanya ditulis yang benar-benar hilang setelah R8. Setiap aturan
# di bawah disertai bukti pengukuran di perangkat, bukan tebakan.

# --- milik aplikasi sendiri ---
-keep class app.istiqamah.app.** { *; }

# --- yang hilang setelah R8 dan tidak-covered aturan pustaka ---

# 1. FILE SUARA ADZAN. TANPA INI, ADZAN TIDAK PERNAH BERBUNYU DI RILIS.
#
#    BUKTI dari perangkat (SM-A546E, Android 16, 2 Oktober 2026, 02:50):
#
#      GAGAL menjadwalkan notifikasi id=1 "Waktu Shalat Subuh":
#        PlatformException(invalid_sound,
#          The resource adzan could not be found)
#
#    Kelima id (1 sampai 5) gagal dengan pesan sama persis.
#
#    Penyebab: shrinkResources=true melihat res/raw/adzan.mp3 sebagai file
#    yang tidak dirujuk kode Java, lalu menghapusnya. Setelah itu res/raw/
#    kosong di dalam APK. Plugin mencari suara lewat
#    RawResourceAndroidNotificationSound('adzan'), yang berubah menjadi
#    android.resource://app.istiqamah.app/raw/adzan. Karena file-nya sudah
#    dihapus, penjadwalan gagal dan adzan tidak pernah berbunyi.
#
#    Build debug selalu normal karena shrinkResources hanya jalan di release.
#    Persis kelas bug yang paling berbahaya: terlihat benar saat
#    pengembangan, hilang total saat rilis.
#
#    Dua opsi ProGuard sudah dicoba dan DITOLAK R8, keduanya "Unknown option":
#    -keepraw dan -keepresourcefiles. Aturan -keep untuk kelas juga tidak
#    berlaku di sini, karena yang hilang adalah FILE sumber daya.
#
#    Satu-satunya cara resmi adalah berkas res/raw/keep.xml dengan
#    tools:keep="@raw/adzan". Di sana dokumentasinya lengkap.
#
#    Catatan: ekstensi file TIDAK boleh ditulis di tools:keep. Cukup
#    "@raw/adzan", bukan "@raw/adzan.mp3". Kalau ekstensi ikut ditulis,
#    aturannya diabaikan diam-diam dan sumber dayanya tetap dibuang.

# 2. Atribut generik. Plugin flutter_local_notifications menyimpan daftar
#    notifikasi terjadwal di SharedPreferences memakai Gson. Gson memulihkan
#    tipe generic dari Signature di bytecode. R8 membuang atribut itu, sehingga
#    field List<NotificationDetails> terbaca sebagai List mentah, dan Gson
#    melempar "Missing type parameter".
#
#    BUKTI (SM-A546E, Android 16):
#      release: java.lang.RuntimeException: Missing type parameter.
#        at ...FlutterLocalNotificationsPlugin.loadScheduledNotifications
#        -> Unable to start receiver ScheduledNotificationBootReceiver
#      debug: galat yang sama TIDAK muncul sama sekali.
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# 3. Model notifikasi milik plugin. Nama fieldnya dibaca Gson lewat refleksi,
#    jadi tidak boleh di-obfuscate.
-keep class com.dexterous.flutterlocalnotifications.models.** { *; }

# 4. KELAS ANONIM TypeToken milik plugin.
#
#    Plugin menulis:
#        new TypeToken<ArrayList<NotificationDetails>>() {}.getType()
#
#    TypeTokenBx mengambil generic type dari Signature milik kelas anonim itu.
#    Kalau R8 menghapus kelas anonimnya, Signature ikut hilang dan Gson hanya
#    melihat ArrayList mentah, sehingga melempar "Missing type parameter".
#
#    Percobaan hanya dengan -keepattributes Signature GAGAL: galat yang sama
#    persis masih muncul. Atribut Signature tidak berguna kalau kelas yang
#    memegangnya sudah dihapus.
-keep class com.dexterous.flutterlocalnotifications.**$* { *; }
-keep class * extends com.google.gson.reflect.TypeToken { *; }
-keep,allowobfuscation,allowoptimization class com.google.gson.reflect.TypeToken
-dontwarn com.google.gson.**

# 5. Receiver dan service ditulis MANUAL di AndroidManifest, dan sejak versi
#    17 plugin tidak lagi mendeklarasikan receiver apa pun. Tanpa aturan ini,
#    R8 bisa mengganti nama receiver itu, dan notifikasi terjadwal berhenti
#    muncul.
#
#    BUKTI (SM-A546E): ketiga nama receiver UTUH di dalam classes.dex setelah
#    R8, dan PendingIntent di dumpsys alarm masih memuat nama aslinya.
-keep class com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver { *; }
-keep class com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver { *; }
-keep class com.dexterous.flutterlocalnotifications.ActionBroadcastReceiver { *; }

# 6. audio_service: activity dan receiver-nya dirujuk dari manifest.
-keep class com.ryanheise.audioservice.AudioServiceActivity { *; }
-keep class com.ryanheise.audioservice.AudioService { *; }
-keep class com.ryanheise.audioservice.MediaButtonReceiver { *; }

# --- peringatkan, jangan dibuang ---
# Pustaka berikut punya kelas yang hanya dipakai di perangkat tertentu.
# R8 akan memperingatkan soal hal yang tidak dirujuk di perangkat uji;
# peringatan itu bukan alasan build gagal, jadi silenced deliberately.
-dontwarn org.conscrypt.**
-dontwarn javax.annotation.**
-dontwarn sun.misc.**
-dontwarn com.google.android.youtube.**
-dontwarn io.flutter.embedding.**

# --- Firebase (firebase_core, firebase_auth, cloud_firestore, google_sign_in) ---
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-keepnames class com.google.firebase.auth.FirebaseAuth { *; }
-keepnames class com.google.firebase.auth.FirebaseUser { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# --- Google Mobile Ads (AdMob) ---
-keep class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.gms.ads.**

# --- just_audio / audio_service ---
-keep class com.ryanheise.audioservice.** { *; }
-keep class com.ryanheise.just_audio.** { *; }
-dontwarn com.ryanheise.**

# --- youtube_player_flutter ---
-keep class com.pierfrancescosoffritti.youtube.** { *; }
-dontwarn com.pierfrancescosoffritti.youtube.**

# --- drift / sqlite3 ---
-keep class org.sqlite.** { *; }
-dontwarn org.sqlite.**

# --- jangan biarkan R8 buang resource audio (adzan.mp3, dll.) ---
# Aturan ini pelengkap res/raw/keep.xml di android/app/src/main/res/raw/
-keep class app.istiqamah.app.R$raw { *; }

/// Bacaan yang BUKAN ayat Al-Qur'an.
///
/// Ayat Al-Qur'an sendiri tidak ditulis di sini. Halaman panduan membacanya
/// lewat [Bacaan.dariQuran], jadi teks Arab, terjemahan, dan transliterasi
/// semuanya datang dari asset yang sama dengan halaman baca Al-Qur'an.
/// Dengan begitu tidak ada salinan kedua yang bisa berbeda, dan kesalahan
/// ketik pada teks Arab tidak mungkin masuk lewat file ini.
///
/// Kalimat di bawah disusun ulang mengikuti dua rujukan:
///
/// * NU Online Jabar, "Tuntunan Shalat Lengkap dengan Bacaannya dari Takbir
///   Sampai Salam".
/// * Muslim.or.id, "Bacaan Salat Sesuai Sunnah Nabi".
///
/// Keduanya sepakat pada inti bacaan. Kalau ada lafal yang berbeda, dipilih
/// salah satu yang paling masyhur dan perbedaannya dijelaskan pada catatan.
/// Ejaan Arab dipakai yang ringkas agar mudah dibaca oleh pemula.
library;

class BacaanNonQuran {
  const BacaanNonQuran._();

  /// Niat sholat fardhu. Lafalnya mengikuti tuntunan NU Online Jabar.
  /// Yang berubah hanya nama waktu dan jumlah rakaatnya.
  static const niat = [
    // Subuh.
    'أُصَلِّي فَرْضَ الصُّبْحِ رَكْعَتَيْنِ مُسْتَقْبِلَ الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
    // Dzuhur.
    'أُصَلِّي فَرْضَ الظُّهْرِ أَرْبَعَ رَكَعَاتٍ مُسْتَقْبِلَ الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
    // Ashar.
    'أُصَلِّي فَرْضَ الْعَصْرِ أَرْبَعَ رَكَعَاتٍ مُسْتَقْبِلَ الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
    // Maghrib.
    'أُصَلِّي فَرْضَ الْمَغْرِبِ ثَلَاثَ رَكَعَاتٍ مُسْتَقْبِلَ الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
    // Isya.
    'أُصَلِّي فَرْضَ الْعِشَاءِ أَرْبَعَ رَكَعَاتٍ مُسْتَقْبِلَ الْقِبْلَةِ أَدَاءً لِلَّهِ تَعَالَى',
  ];

  /// Urutan waktu sholat: Subuh, Dzuhur, Ashar, Maghrib, Isya.
  static const urutanWaktu = ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'];

  static String niatUntuk(int indexWaktu) =>
      niat[indexWaktu.clamp(0, niat.length - 1)];

  static const latinNiat = [
    'Ushalli fardhas subhi rak\'ataini mustaqbilal qiblati adaa\'an lillaahi '
        'ta\'aalaa.',
    'Ushalli fardhaz zuhri arba\'a raka\'aatin mustaqbilal qiblati adaa\'an '
        'lillaahi ta\'aalaa.',
    'Ushalli fardhal \'ashri arba\'a raka\'aatin mustaqbilal qiblati adaa\'an '
        'lillaahi ta\'aalaa.',
    'Ushalli fardhal maghribi tsalaatsa raka\'aatin mustaqbilal qiblati '
        'adaa\'an lillaahi ta\'aalaa.',
    'Ushalli fardhal \'isyaa\'i arba\'a raka\'aatin mustaqbilal qiblati '
        'adaa\'an lillaahi ta\'aalaa.',
  ];

  static String latinNiatUntuk(int indexWaktu) =>
      latinNiat[indexWaktu.clamp(0, latinNiat.length - 1)];

  static const artiNiat = [
    'Aku berniat sholat fardhu Subuh dua rakaat, menghadap kiblat, tunai '
        'karena Allah Ta\'ala.',
    'Aku berniat sholat fardhu Dzuhur empat rakaat, menghadap kiblat, tunai '
        'karena Allah Ta\'ala.',
    'Aku berniat sholat fardhu Ashar empat rakaat, menghadap kiblat, tunai '
        'karena Allah Ta\'ala.',
    'Aku berniat sholat fardhu Maghrib tiga rakaat, menghadap kiblat, tunai '
        'karena Allah Ta\'ala.',
    'Aku berniat sholat fardhu Isya empat rakaat, menghadap kiblat, tunai '
        'karena Allah Ta\'ala.',
  ];

  static String artiNiatUntuk(int indexWaktu) =>
      artiNiat[indexWaktu.clamp(0, artiNiat.length - 1)];

  static const catatanNiat =
      'Yang wajib adalah niat di dalam hati, bukan melafalkannya. Lafal di '
      'atas boleh diucapkan untuk membantu. Kalau sholat berjamaah, tambahkan '
      '"ma\'muuman" (makmum) atau "imaaman" (imam) sebelum "lillaahi '
      'ta\'aalaa".';

  /// Ta'awudz, dibaca sebelum basmalah dan Al-Fatihah pada rakaat pertama.
  static const taawudz = 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ';
  static const latinTaawudz = 'A\'uudzu billaahi minasy syaithaanir rajiim.';
  static const artiTaawudz =
      'Aku berlindung kepada Allah dari godaan setan yang terkutuk.';

  /// Basmalah, dibaca sebelum Al-Fatihah.
  static const bismillah = 'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ';
  static const latinBismillah = 'Bismillaahir rahmaanir rahiim.';
  static const artiBismillah =
      'Dengan nama Allah Yang Maha Pengasih lagi Maha Penyayang.';

  /// Takbiratul ihram, wajib diucapkan sekali pada awal sholat.
  static const takbir = 'اللَّهُ أَكْبَرُ';
  static const latinTakbir = 'Allaahu akbar.';
  static const artiTakbir = 'Allah Maha Besar.';
  static const catatanTakbir =
      'Wajib. Dibaca sambil mengangkat kedua tangan, lalu diikuti seluruh '
      'gerakan sholat sampai salam.';

  /// Doa iftitah versi NU Online Jabar.
  static const iftitah =
      'اللَّهُ أَكْبَرُ كَبِيرًا وَالْحَمْدُ لِلَّهِ كَثِيرًا وَسُبْحَانَ اللَّهِ بُكْرَةً وَأَصِيلًا، '
      'إِنِّي وَجَّهْتُ وَجْهِيَ لِلَّذِي فَطَرَ السَّمَاوَاتِ وَالْأَرْضَ حَنِيفًا مُسْلِمًا '
      'وَمَا أَنَا مِنَ الْمُشْرِكِينَ، إِنَّ صَلَاتِي وَنُسُكِي وَمَحْيَايَ وَمَمَاتِي '
      'لِلَّهِ رَبِّ الْعَالَمِينَ، لَا شَرِيكَ لَهُ وَبِذَلِكَ أُمِرْتُ وَأَنَا مِنَ '
      'الْمُسْلِمِينَ';
  static const latinIftitah =
      'Allaahu akbar kabiiraa, wal hamdu lillaahi katsiiraa, wa '
      'subhaanallaahi bukrataw wa ashiilaa. Innii wajjahtu wajhiya lilladzii '
      'fatharas samaawaati wal ardha haniifam muslimaw wa maa ana minal '
      'musyrikiin. Inna shalaatii wa nusukii wa mahyaaya wa mamaatii lillaahi '
      'rabbil \'aalamiin. Laa syariika lahu wa bidzaalika umirtu wa ana minal '
      'muslimiin.';
  static const artiIftitah =
      'Allah Maha Besar dengan segala kebesaran-Nya, segala puji bagi Allah '
      'dengan pujian yang sebanyak-banyaknya, dan Maha Suci Allah sepanjang '
      'pagi dan petang. Aku menghadapkan wajahku kepada Zat yang menciptakan '
      'langit dan bumi dengan penuh ketulusan dan kepasrahan, dan aku bukan '
      'termasuk orang-orang yang musyrik. Sesungguhnya sholatku, ibadahku, '
      'hidupku, dan matiku semuanya untuk Allah, Tuhan seluruh alam. Tidak ada '
      'sekutu bagi-Nya, dan dengan demikianlah aku diperintahkan, dan aku '
      'termasuk orang-orang yang berserah diri.';
  static const catatanIftitah =
      'Sunnah, dibaca sambil berdiri setelah takbiratul ihram. Ada beberapa '
      'versi doa iftitah yang diajarkan Rasulullah.';

  /// Doa iftitah versi Muslim.or.id, boleh dipilih sebagai ganti versi di
  /// atas. Keduanya sah dan sama-sama bersumber dari hadits.
  static const iftitahAlternatif =
      'اللَّهُمَّ بَاعِدْ بَيْنِي وَبَيْنَ خَطَايَايَ كَمَا بَاعَدْتَ بَيْنَ الْمَشْرِقِ '
      'وَالْمَغْرِبِ، اللَّهُمَّ نَقِّنِي مِنْ خَطَايَايَ كَمَا يُنَقَّى الثَّوْبُ الْأَبْيَضُ '
      'مِنَ الدَّنَسِ، اللَّهُمَّ اغْسِلْنِي مِنْ خَطَايَايَ بِالثَّلْجِ وَالْمَاءِ وَالْبَرَدِ';
  static const latinIftitahAlternatif =
      'Allaahumma baa\'id bainii wa baina khathaayaaya kamaa baa\'adta bainal '
      'masyriqi wal maghrib. Allaahumma naqqinii min khathaayaaya kamaa '
      'yunaqqats tsaubul abyadhu minad danas. Allaahummagh-silnii min '
      'khathaayaaya bits tsalji wal maa\'i wal barad.';
  static const artiIftitahAlternatif =
      'Ya Allah, jauhkanlah antara aku dan kesalahan-kesalahanku sebagaimana '
      'Engkau menjauhkan antara timur dan barat. Ya Allah, bersihkanlah aku '
      'dari kesalahan-kesalahanku sebagaimana kain putih dibersihkan dari '
      'kotoran. Ya Allah, cucilah aku dari kesalahan-kesalahanku dengan air, '
      'salju, dan embun.';
  static const catatanIftitahAlternatif =
      'Sunnah. Pilih salah satu doa iftitah; tidak perlu membaca keduanya.';

  /// Tasbih saat ruku.
  static const tasbihRuku = 'سُبْحَانَ رَبِّيَ الْعَظِيمِ';
  static const latinTasbihRuku = 'Subhaana rabbiyal \'azhiim.';
  static const artiTasbihRuku = 'Maha Suci Tuhanku Yang Maha Agung.';
  static const catatanTasbihRuku =
      'Dibaca minimal sekali, tiga kali lebih utama.';

  /// Bacaan bangkit dari ruku (i'tidal).
  static const itidal =
      'سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ، رَبَّنَا وَلَكَ الْحَمْدُ';
  static const latinItidal =
      'Sami\'allaahu liman hamidah, rabbanaa wa lakal hamd.';
  static const artiItidal =
      'Allah mendengar siapa yang memuji-Nya. Wahai Tuhan kami, bagi-Mu '
      'segala puji.';
  static const catatanItidal =
      'Imam dan orang yang sholat sendiri membaca keduanya. Makmum cukup '
      'membaca "rabbanaa wa lakal hamd".';

  /// Tasbih saat sujud.
  static const tasbihSujud = 'سُبْحَانَ رَبِّيَ الْأَعْلَى';
  static const latinTasbihSujud = 'Subhaana rabbiyal a\'laa.';
  static const artiTasbihSujud = 'Maha Suci Tuhanku Yang Maha Tinggi.';
  static const catatanTasbihSujud =
      'Dibaca minimal sekali di setiap sujud, tiga kali lebih utama.';

  /// Doa tambahan saat sujud, diriwayatkan Muslim.
  static const doaSujud = 'سُبُّوحٌ قُدُّوسٌ رَبُّ الْمَلَائِكَةِ وَالرُّوحِ';
  static const latinDoaSujud =
      'Subbuuhun qudduusun rabbul malaa\'ikati war ruuh.';
  static const artiDoaSujud =
      'Maha Suci lagi Maha Suci, Tuhan para malaikat dan Jibril.';
  static const catatanDoaSujud =
      'Sunnah, boleh dibaca sebagai tambahan saat ruku atau sujud.';

  /// Doa saat duduk di antara dua sujud.
  static const tasbihDuduk = 'رَبِّ اغْفِرْ لِي، رَبِّ اغْفِرْ لِي';
  static const latinTasbihDuduk = 'Rabbighfir lii, rabbighfir lii.';
  static const artiTasbihDuduk =
      'Wahai Tuhanku, ampunilah aku. Wahai Tuhanku, ampunilah aku.';
  static const catatanTasbihDuduk =
      'Dibaca saat duduk di antara dua sujud. Ada juga riwayat versi yang '
      'lebih panjang: "Rabbighfirlii warhamnii wajburnii warfa\'nii '
      'warzuqnii wahdinii wa \'aafinii wa\'fu \'annii".';

  /// Tasyahhud, dibaca pada duduk awal dan duduk akhir.
  static const tasyahhudAwal =
      'التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ '
      'وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلَامُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، '
      'أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ';
  static const latinTasyahhudAwal =
      'At tahiyyaatu lillaahi wash shalawaatu wath thayyibaat. As salaamu '
      '\'alaika ayyuhan nabiyyu wa rahmatullaahi wa barakaatuhu. As salaamu '
      '\'alainaa wa \'alaa \'ibaadillaahish shaalihiin. Asyhadu allaa ilaaha '
      'illallaah, wa asyhadu anna Muhammadan \'abduhu wa rasuuluh.';
  static const artiTasyahhudAwal =
      'Segala penghormatan, segala shalawat, dan segala kebaikan adalah milik '
      'Allah. Keselamatan atasmu wahai Nabi, beserta rahmat dan berkah Allah. '
      'Keselamatan atas kami dan atas hamba-hamba Allah yang shalih. Aku '
      'bersaksi bahwa tidak ada tuhan selain Allah, dan aku bersaksi bahwa '
      'Muhammad adalah hamba dan utusan-Nya.';
  static const catatanTasyahhudAwal =
      'Dibaca pada duduk setelah sujud kedua di rakaat kedua, sebelum berdiri '
      'ke rakaat ketiga.';

  /// Shalawat Ibrahimiyah, dibaca setelah tasyahhud pada duduk terakhir.
  static const shalawatIbrahimiyah =
      'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ '
      'وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ. اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ '
      'وَعَلَى آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، '
      'إِنَّكَ حَمِيدٌ مَجِيدٌ';
  static const latinShalawatIbrahimiyah =
      'Allaahumma shalli \'alaa Muhammadin wa \'alaa aali Muhammad, kamaa '
      'shallaita \'alaa Ibraahiima wa \'alaa aali Ibraahiim, innaka hamiidum '
      'majiid. Allaahumma baarik \'alaa Muhammadin wa \'alaa aali Muhammad, '
      'kamaa baarakta \'alaa Ibraahiima wa \'alaa aali Ibraahiim, innaka '
      'hamiidum majiid.';
  static const artiShalawatIbrahimiyah =
      'Ya Allah, limpahkanlah shalawat kepada Nabi Muhammad dan keluarga Nabi '
      'Muhammad, sebagaimana Engkau melimpahkan shalawat kepada Nabi Ibrahim '
      'dan keluarga Nabi Ibrahim. Sesungguhnya Engkau Maha Terpuji lagi Maha '
      'Mulia. Ya Allah, berikanlah keberkahan kepada Nabi Muhammad dan '
      'keluarga Nabi Muhammad, sebagaimana Engkau memberkahi Nabi Ibrahim dan '
      'keluarga Nabi Ibrahim. Sesungguhnya Engkau Maha Terpuji lagi Maha '
      'Mulia.';
  static const catatanShalawatIbrahimiyah =
      'Dibaca setelah tasyahhud pada duduk terakhir (tasyahhud akhir).';

  /// Doa di akhir duduk sebelum salam.
  static const doaDuduk =
      'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عَذَابِ جَهَنَّمَ، وَمِنْ عَذَابِ الْقَبْرِ، '
      'وَمِنْ فِتْنَةِ الْمَحْيَا وَالْمَمَاتِ، وَمِنْ شَرِّ فِتْنَةِ الْمَسِيحِ الدَّجَّالِ';
  static const latinDoaDuduk =
      'Allaahumma innii a\'uudzu bika min \'adzaabi jahannam, wa min '
      '\'adzaabil qabri, wa min fitnatil mahyaa wal mamaati, wa min syarri '
      'fitnatil masiihid dajjaal.';
  static const artiDoaDuduk =
      'Ya Allah, aku berlindung kepada-Mu dari siksa neraka Jahanam, dari '
      'siksa kubur, dari fitnah kehidupan dan kematian, dan dari kejahatan '
      'fitnah al-Masih Dajjal.';
  static const catatanDoaDuduk =
      'Sunnah, dibaca setelah shalawat sebelum salam. Banyak doa lain yang '
      'boleh dibaca, tidak harus ini.';

  /// Salam penutup, diucapkan sambil menoleh ke kanan lalu ke kiri.
  static const salam = 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ';
  static const latinSalam = 'Assalaamu \'alaikum wa rahmatullaah.';
  static const artiSalam =
      'Semoga keselamatan dan rahmat Allah dilimpahkan kepadamu.';
  static const catatanSalam =
      'Wajib, menutup sholat. Diucapkan dua kali: menoleh ke kanan lalu ke '
      'kiri.';

  /// Istighfar setelah salam.
  static const istighfar = 'أَسْتَغْفِرُ اللَّهَ';
  static const latinIstighfar = 'Astaghfirullaah.';
  static const artiIstighfar = 'Ya Allah, ampunilah aku.';
  static const catatanIstighfar = 'Dibaca 3 kali setelah salam.';

  /// Tasbih setelah salam, sunnah.
  static const tasbihSalam =
      'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ، '
      'وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ';
  static const latinTasbihSalam =
      'Subhaanallaah, wal hamdu lillaah, wa laa ilaaha illallaah, wallaahu '
      'akbar, wa laa haula wa laa quwwata illaa billaah.';
  static const artiTasbihSalam =
      'Maha Suci Allah, segala puji bagi Allah, tidak ada tuhan selain Allah, '
      'Allah Maha Besar, dan tidak ada daya serta kekuatan kecuali dengan '
      'pertolongan Allah.';
  static const catatanTasbihSalam =
      'Sunnah. Boleh juga membaca tasbih, tahmid, dan takbir masing-masing 33 '
      'kali setelah sholat.';
}

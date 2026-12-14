/// Kumpulan hadits pilihan untuk ditampilkan bergantian di Beranda.
///
/// Sengaja tidak bergantung pada jaringan maupun API: hadits tetap tersedia
/// saat offline, dan teks serta sumbernya ditulis eksplisit supaya bisa
/// dilacak.
class HadithQuote {
  const HadithQuote({
    required this.arabic,
    required this.text,
    required this.source,
  });

  final String arabic;
  final String text;
  final String source;
}

class HadithRepository {
  const HadithRepository._();

  /// Hadits dipilih deterministik dari tanggal kalender, jadi hari yang sama
  /// selalu menampilkan hadits yang sama.
  static HadithQuote untukTanggal(DateTime date) {
    final mulaiTahun = DateTime(date.year);
    final hariKe = date.difference(mulaiTahun).inDays;
    return _daftar[hariKe % _daftar.length];
  }

  static const List<HadithQuote> _daftar = [
    HadithQuote(
      arabic:
          'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى',
      text: 'Sesungguhnya setiap amal itu tergantung niatnya, dan '
          'sesungguhnya setiap orang hanya mendapatkan apa yang diniatkannya.',
      source: 'HR. Bukhari & Muslim',
    ),
    HadithQuote(
      arabic:
          'مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا، سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ',
      text: 'Barangsiapa menempuh jalan untuk mencari ilmu, Allah akan '
          'memudahkan baginya jalan menuju surga.',
      source: 'HR. Muslim',
    ),
    HadithQuote(
      arabic:
          'لَا يُؤْمِنُ أَحَدُكُمْ حَتَّى يُحِبَّ لِأَخِيهِ مَا يُحِبُّ لِنَفْسِهِ',
      text: 'Tidak beriman salah seorang di antara kalian sampai ia '
          'mencintai saudaranya sebagaimana ia mencintai dirinya sendiri.',
      source: 'HR. Bukhari & Muslim',
    ),
    HadithQuote(
      arabic:
          'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الْآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
      text: 'Barangsiapa beriman kepada Allah dan hari akhir, hendaklah ia '
          'berkata yang baik atau diam.',
      source: 'HR. Bukhari & Muslim',
    ),
    HadithQuote(
      arabic: 'إِنَّمَا بُعِثْتُ لِأُتَمِّمَ مَكَارِمَ الْأَخْلَاقِ',
      text: 'Sesungguhnya aku diutus untuk menyempurnakan akhlak yang mulia.',
      source: 'HR. Ahmad',
    ),
    HadithQuote(
      arabic: 'خَيْرُ النَّاسِ أَنْفَعُهُمْ لِلنَّاسِ',
      text: 'Sebaik-baik manusia adalah orang yang paling banyak memberi '
          'manfaat kepada manusia.',
      source: 'HR. ath-Thabrani',
    ),
    HadithQuote(
      arabic: 'الطُّهُورُ شَطْرُ الْإِيمَانِ',
      text: 'Kesucian itu setengah dari iman.',
      source: 'HR. Muslim',
    ),
    HadithQuote(
      arabic:
          'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الْآخِرِ فَلْيُكْرِمْ ضَيْفَهُ',
      text: 'Barangsiapa beriman kepada Allah dan hari akhir, hendaklah ia '
          'memuliakan tamunya.',
      source: 'HR. Bukhari & Muslim',
    ),
    HadithQuote(
      arabic: 'مَنْ غَشَّ فَلَيْسَ مِنَّا',
      text: 'Barangsiapa menipu, maka ia bukan dari golongan kami.',
      source: 'HR. Muslim',
    ),
    HadithQuote(
      arabic:
          'إِنَّ اللَّهَ لَا يَنْظُرُ إِلَى أَجْسَادِكُمْ وَلَا إِلَى صُوَرِكُمْ، وَلَكِنْ يَنْظُرُ إِلَى قُلُوبِكُمْ وَأَعْمَالِكُمْ',
      text: 'Allah tidak melihat tubuh dan rupa kalian, tetapi Dia melihat '
          'hati dan amal kalian.',
      source: 'HR. Muslim',
    ),
    HadithQuote(
      arabic: 'مَا نَقَصَتْ صَدَقَةٌ مِنْ مَالٍ',
      text: 'Sedekah tidak akan mengurangi harta.',
      source: 'HR. Muslim',
    ),
    HadithQuote(
      arabic:
          'مَنْ فَرَّجَ عَنْ مُسْلِمٍ كُرْبَةً مِنْ كُرَبِ الدُّنْيَا فَرَّجَ اللَّهُ عَنْهُ كُرْبَةً مِنْ كُرَبِ يَوْمِ الْقِيَامَةِ',
      text: 'Barangsiapa melapangkan satu kesusahan seorang muslim, Allah akan '
          'melapangkannya dari kesusahan di hari kiamat.',
      source: 'HR. Muslim',
    ),
    HadithQuote(
      arabic: 'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
      text: 'Sebaik-baik kalian adalah orang yang belajar Al-Qur\'an dan '
          'mengajarkannya.',
      source: 'HR. Bukhari',
    ),
    HadithQuote(
      arabic: 'مَنْ دَلَّ عَلَى خَيْرٍ فَلَهُ مِثْلُ أَجْرِ فَاعِلِهِ',
      text: 'Barangsiapa menunjuki jalan kebaikan, baginya pahala seperti '
          'pahala orang yang melakukannya.',
      source: 'HR. Muslim',
    ),
  ];
}

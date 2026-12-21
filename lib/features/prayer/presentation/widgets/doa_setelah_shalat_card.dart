import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/modern_card.dart';

/// Satu doa dalam rangkaian usai shalat fardhu.
class _Doa {
  const _Doa({
    required this.judul,
    required this.arab,
    required this.latin,
    required this.terjemah,
    this.jumlah,
  });

  final String judul;
  final String arab;
  final String latin;
  final String terjemah;
  final String? jumlah;
}

const _rangkaian = <_Doa>[
  _Doa(
    judul: 'Istighfar',
    jumlah: '3×',
    arab: 'أَسْتَغْفِرُ اللهَ الْعَظِـيْمَ لِيْ وَلِوَالِدَيَّ وَلِأَصْحَابِ الْحُقُوْقِ عَلَيَّ وَلِجَمِيْعِ الْمُؤْمِنِيْنَ وَالْمُؤْمِنَاتِ وَالْمُسْلِمِيْنَ وَالْمُسْلِمَاتِ الْأَحْيَاءِ مِنْهُمْ وَالْأَمْوَاتِ',
    latin: "Astaghfirullâh al-`adhîm lî wa liwâlidayya wa li ash ḫâbil-huquq `alayya walijami`il-mu’minîna wal-mu’minâti wal-muslimîna wal-muslimâti al-aḫyâ’i wal-amwât(i)",
    terjemah: 'Aku memohon ampunan kepada Allah yang Mahaagung, untuk diriku, kedua orang tuaku, sahabat-sahabat yang masih punya hak atasku, seluruh mukmin dan muslim yang masih hidup maupun yang telah wafat.',
  ),
  _Doa(
    judul: 'Tauhid',
    jumlah: '3×',
    arab: 'لَاإِلٰهَ إِلَّا اللهُ وَحْدَهُ لَا شَرِيْكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ يُحْيِيْ وَيُمِيْتُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيْرٌ',
    latin: "Lâ ilâha illallâhu waḫdahu lâ syarîka lah(u), lahul-mulku wa lahul-ḫamdu yuḫyî wayumîtu wa huwa ‘ala kulli syai’in qadîr(un)",
    terjemah: 'Tiada Tuhan yang haq disembah kecuali Allah semata, tiada sekutu bagi-Nya. Milik-Nya segala kerajaan dan segala puji. Dzat yang menghidupkan dan mematikan, Mahakuasa atas segala sesuatu.',
  ),
  _Doa(
    judul: 'Allahumma antas-salam',
    arab: 'اَللّٰهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ وَإِلَيْكَ يَعُوْدُ السَّلَامُ فَحَيِّنَا رَبَّنَا بِالسَّلَامِ وَأَدْخِلْنَا الْـجَنَّةَ دَارَ السَّلَامِ تَبَارَكْتَ رَبَّنَا وَتَعَالَيْتَ يَا ذَاالْـجَلَالِ وَاْلإِكْرَامِ',
    latin: "Allâhumma antas-salâm(u) wa minkas-salam(u) wa ilaika ya`udus-salâm(u) faḫayyinâ rabbanâ bis-salam(i) wa adkhilnâl-jannata dâras-salam(i) tabârakta rabbanâ wa ta`alaita yâ dzal-jalâli wal-ikram(i)",
    terjemah: 'Ya Allah, Engkaulah Dzat yang memberi keselamatan, dari-Mu keselamatan datang, dan kepada-Mu ia kembali. Hidupkanlah kami dengan selamat, masukkan kami ke surga rumah keselamatan. Maha suci dan Maha luhur Engkau, wahai Tuhan yang memiliki keagungan dan kemuliaan.',
  ),
  _Doa(
    judul: 'Al-Fatihah',
    arab: 'أَعُوْذُ بِاللهِ مِنَ الشَّيْطَانِ الرَّجِيْمِ. بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ، اَلْحَمْدُ لِلّٰهِ رَبِّ الْعٰلَمِيْنَ، الرَّحْمٰنِ الرَّحِيْمِ، مٰلِكِ يَوْمِ الدِّيْنِ، اِيَّاكَ نَعْبُدُ وَاِيَّاكَ نَسْتَعِيْنُ، اِهْدِنَا الصِّرَاطَ الْمُسْتَقِيْمَ، صِرَاطَ الَّذِيْنَ اَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوْبِ عَلَيْهِمْ وَلَا الضَّاۤلِّيْنَ. اٰمِيْن',
    latin: "A`ûdzu billahi minasy-syaithânir-rajîm(i). Bismillâhir-raḫmânir-raḫîm(i). Al-ḫamdulillâhi rabbil-`âlamîn(a). Arraḫmânir-raḫîm. Mâliki yaumid-dîn(i). Iyyâka na`budu wa iyyâka nasta`în(u). Ihdinash-shirâtal-mustqîm(a). Shirâtal-ladzîna an`amta `alaihim ghairil-maghdûbi `alaihim wa lâdl-dlâllîn(a). Âmîn",
    terjemah: 'Aku berlindung kepada Allah dari setan yang terlontar. Dengan nama Allah Yang Maha Pengasih lagi Maha Penyayang. Segala puji bagi Allah, Tuhan semesta alam. Hanya kepada-Mu kami menyembah dan hanya kepada-Mu kami memohon pertolongan. Tunjukkanlah kami jalan yang lurus. Amin.',
  ),
  _Doa(
    judul: 'Ayat Kursi',
    arab: 'اَللّٰهُ لَآ اِلٰهَ اِلَّا هُوَ ۚ اَلْحَيُّ الْقَيُّوْمُ ەۚ لَا تَأْخُذُهٗ سِنَةٌ وَّلَا نَوْمٌ ۗ لَهٗ مَا فِى السَّمٰوٰتِ وَمَا فِى الْاَرْضِ ۗ مَنْ ذَا الَّذِيْ يَشْفَعُ عِنْدَهٗٓ اِلَّا بِاِذْنِهٖ ۗ يَعْلَمُ مَا بَيْنَ اَيْدِيْهِمْ وَمَا خَلْفَهُمْ ۚ وَلَا يُحِيْطُوْنَ بِشَيْءٍ مِّنْ عِلْمِهٖٓ اِلَّا بِمَا شَاۤءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمٰوٰتِ وَالْاَرْضَ ۚ وَلَا يَـُٔوْدُهٗ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيْمُ',
    latin: "Allâhu lâ ilâha illâ huwal-ḫayyul-qayyûmu lâ ta’khudzuhu sinatun wa lâ naum(un). Lahu mâ fis-samâwâti wa mâ fil-ardl(i). Man dzal-ladzî yasyfa`u `indahu illâ bi idznih(i). Wasi`a kursiyyuhus-samâwâti wal-ardla wa lâ ya’ûduhu ḫifdhuhumâ wa huwa l-`aliyyul-`adhim",
    terjemah: 'Allah, tidak ada Tuhan selain Dia. Yang Mahahidup, terus mengurus makhluk-Nya, tidak mengantuk dan tidak tidur. Milik-Nya langit dan bumi. Kursi-Nya meliputi langit dan bumi. Dialah Yang Mahatinggi, Mahabesar.',
  ),
  _Doa(
    judul: 'Ayat Ali Imran',
    arab: 'شَهِدَ اللهُ أَنَّهُ لَا إِلٰهَ إِلَّا هُوَ وَالْمَلَائِكَةُ وَأُولُو الْعِلْمِ قَائِمًا بِالْقِسْطِ، لَا إِلٰهَ إِلَّا هُوَ الْعَزِيزُ الْحَكِيمُ، إِنَّ الدِّينَ عِنْدَ اللّٰهِ الْإِسْلَامُ، قُلِ اللّٰهُمَّ مَالِكَ الْمُلْكِ تُؤْتِي الْمُلْكَ مَنْ تَشَاءُ وَتَنْزِعُ الْمُلْكَ مِمَّنْ تَشَاءُ وَتُعِزُّ مَنْ تَشَاءُ وَتُذِلُّ مَنْ تَشَاءُ، بِيَدِكَ الْخَيْرُ، إِنَّكَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ. تُوْلِجُ اللَّيْلَ فِي النَّهَارِ وَتُوْلِجُ النَّهَارَ فِي اللَّيْلِ، وَتُخْرِجُ الْحَيَّ مِنَ الْمَيِّتِ وَتُخْرِجُ الْمَيِّتَ مِنَ الْحَيِّ، وَتَرْزُقُ مَنْ تَشَاءُ بِغَيْرِ حِسَابٍ',
    latin: "Syahidallâhu annahu lâ ilâha illâ huwa wal-mala’ikatu wa ûlûl ilmi qâiman bil-qisth(i). Lâ ilâha illâ huwal-`azizul hakîm(u). Innad-dîna `indallâhil-islam(u). Qulillâhumma mâlikal-mulki tu’tîl-mulka man tasyâ’u wa tanzi`ul-mulka mimman tasyâ’u watu`izzu man tasyâ’u wa tudzillu man tasyâ’u biyadikal-khair(u). Tûlijul-laila fin-nahâri wa tûlijun-nahâra fil-laili, wa tukhrijul-hayya minal-mayyiti wa tukhrijul-mayyita minal-hayyi, wa tarzuqu man tasyâ’u bighairi hisâb(in)",
    terjemah: 'Allah menyatakan tidak ada Tuhan melainkan Dia, Yang menegakkan keadilan. Agama di sisi Allah ialah Islam. Ya Tuhan pemilik kekuasaan, Engkau berikan dan cabut kekuasaan kepada siapa Engkau kehendaki. Engkau masukkan malam ke siang dan siang ke malam, serta memberi rezeki tanpa perhitungan.',
  ),
  _Doa(
    judul: 'Tasbih, tahmid, takbir',
    jumlah: '33×',
    arab: 'سُبْحَانَ اللهِ ۞ اَلْحَمْدُ لِلّٰهِ ۞ اَللهُ أَكْبَرُ',
    latin: 'Subhânallâh(i) 33x • Al-hamdulillâh(i) 33x • Allâhu akbar(u) 33x',
    terjemah: 'Mahasuci Allah (33×), segala puji bagi Allah (33×), Allah Mahabesar (33×).',
  ),
  _Doa(
    judul: 'Allahu akbar kabiran',
    arab: 'اَللهُ أَكْبَرُ كَبِيْرًا وَالْحَمْدُ لِلّٰهِ كَثِيْرًا وَسُبْحَانَ اللهِ بُكْرَةً وَأَصِيْلًا، لَاإِلٰهَ إِلَّا اللهُ وَحْدَهُ لَا شَرِيْكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ يُحْيِيْ وَيُمِيْتُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيْرٌ، لَاحَوْلَ وَلَاقُوَّةَ إِلَّابِاللهِ الْعَلِـيِّ الْعَظِيْمِ',
    latin: "Allâhu akbaru kabîran wal-hamdulillâhi katsîran wa subhânallâhi bukratan wa ashîla(n). Lâ ilâha illâhu wahdahu lâ syarîka lah(u). Lahul-mulku walahul-hamdu yuhyî wa yumîtu wa huwa `ala kulli syai’in qadîr(un). Lâ haula wa lâ quwwata illâ billâhil-`aliyyil-adhîm(i)",
    terjemah: 'Allah Mahabesar dengan segala kebesaran, segala puji bagi Allah dengan pujian yang banyak, Mahasuci Allah pagi dan sore. Tiada Tuhan kecuali Allah semata. Tiada daya dan kekuatan kecuali dengan pertolongan Allah Yang Mahatinggi, Mahaagung.',
  ),
  _Doa(
    judul: 'Allahumma la mani‘a',
    arab: 'اَللّٰهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا هَادِيَ لِمَا أَضْلَلْتَ، وَلَا مُبَدِّلَ لِمَا حَكَمْتَ، وَلَا رَآدَّ لِمَا قَضَيْتَ، وَلَا يَنْفَعُ ذَاالْجَدِّ مِنْكَ الْجَدُّ، لَاإِلٰهَ إِلَّا أَنْتَ',
    latin: "Allâhumma lâ mâni`a limâ a`thaita, wa lâ mu`tiya limâ mana`ta, wa lâ hâdiya limâ adl-lalta, wa lâ mubaddila limâ hakamta, wa lâ râdda limâ qadaita, wa lâ yanfa`u dzal-jaddi minkal-jad(u), lâ ilâha illâ anta",
    terjemah: 'Ya Allah, tidak ada yang dapat mencegah apa yang Engkau berikan, memberi apa yang Engkau cegah, memberi petunjuk apa yang Engkau sesatkan, mengganti apa yang Engkau putuskan, atau menolak apa yang telah Engkau tentukan. Tidak ada tuhan selain Engkau.',
  ),
  _Doa(
    judul: 'Shalawat',
    arab: 'اَللّٰهُمَّ صَلِّ عَلَى سَيِّدِنَا مُحَمَّدٍ عَبْدِكَ وَرَسُوْلِكَ النَّبِيِّ الْأُمِّـيِّ وَعَلى اٰلِهِ وَصَحْبِهِ وَسَلِّمْ',
    latin: "Allâhumma shalli `ala sayyidinâ Muhammadin `abdika wa rasûlikan-nabiyyil-ummiyyi wa `ala âlihi wa shahbihi wa sallam",
    terjemah: 'Ya Allah, limpahkan rahmat dan keselamatan kepada junjungan kami Nabi Muhammad ﷺ, hamba dan utusan-Mu yang ummi, beserta keluarga dan sahabatnya.',
  ),
  _Doa(
    judul: 'Hasbunallah',
    arab: 'وَحَسْبُنَا اللهُ وَنِعْمَ الْوَكِيْلُ، لَاحَوْلَ وَلَاقُوَّةَ إِلَّابِاللهِ الْعَلِيِّ الْعَظِيْمِ',
    latin: 'Wa hasbunâllâhu wa ni`mal wakîl(u), lâ haula wa lâ quwwata illâ billâhil-`aliyyil `adhîm(i)',
    terjemah: 'Cukuplah Allah menjadi penolong kami, dan Dia sebaik-baik yang diserahi. Tiada daya dan kekuatan melainkan dengan pertolongan Allah Yang Mahatinggi, Mahaagung.',
  ),
  _Doa(
    judul: 'Istighfar penutup',
    arab: 'أَسْتَغْفِرُ اللهَ الْعَظِـيْمَ',
    latin: 'Astaghfirullâh al-`adhîm(i)',
    terjemah: 'Aku memohon ampun kepada Allah yang Mahaagung.',
  ),
  _Doa(
    judul: 'Doa lengkap',
    arab: 'بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيْمِ. الْحَمْدُ لِلّٰهِ رَبِّ الْعَالَمِيْنَ حَمْدًا يُّوَافِيْ نِعَمَهُ وَ يُكَافِئُ مَزِيْدَهُ يَا رَبَّنَا لَكَ الْحَمْدُ كَمَا يَنْبَغِيْ لِجَلَالِ وَجْهِكَ وَعَظِيْمِ سُلْطَانِكَ. اللّٰهُمَّ صَلِّ وسَلِّمْ عَلَى سَيِّدِنَا مُحَمَّدٍ وَ آلِ سَيِّدِنَا مُحَمَّدٍ. اَللّٰهُمَّ صَلِّ وَسَلِّمْ عَلٰى سَيِّدِنَا مُحَمَّدٍ صَلَاةً تُنْجِيْنَا بِهَا مِنْ جَمِيْعِ الْأَهْوَالِ وَالْآفَاتِ وَتَقْضِيْ لَنَا بِهَا مِنْ جَمِيْعِ الْحَاجَاتِ وَتُطَهِّرُنَا بِهَا مِنْ جَمِيْعِ السَيِّئَاتِ وَتَرْفَعُنَا بِهَا عِنْدَكَ أَعْلَى الدَّرَجَاتِ وَتُبَلِّغُنَا بِهَا أَقْصَى الْغَايَاتِ مِنْ جَمِيْعِ الْخَيْرَاتِ فِي الْحَيَاةِ وَبَعْدَ الْمَمَاتِ. اَللّٰهُمَّ إِنَّا نَسْأَلُكَ اللُّطْفَ فِيْمَا جَرَتْ بِهِ الْمَقَادِيْرُ. اَللّٰهُمَّ إِنَّا نَسْأَلُكَ مِنْ خَيْرِ مَا سَأَلَكَ مِنْهُ سَيِّدُنَا مُحَـمَّدٌ عَبْدُكَ وَرَسُوْلُكَ. وَنَعُوْذُ بِكَ مِنْ شَرِّ مَا اسْتَعَاذَكَ مِنْهُ سَيِّدُنَا وَنَبِيُّنَا مُحَـمَّدٌ عَبْدُكَ وَرَسُوْلُكَ. اَللّٰهُمَّ إِنَّا نَسْأَلُكَ مُوْجِبَاتِ رَحْمَتِكَ وَعَزَائِمَ مَغْفِرَتِكَ وَالسَّلَامَةَ مِنْ كُلِّ إِثْمٍ وَالْغَنِيْمَةَ مِنْ كُلِّ بِرٍّ وَالْفَوْزَ بِالْجَنَّةِ وَالنَّجَاةَ مِنَ النَّارِ وَالْعَفْوَ عِنْدَ الْحِسَابِ. رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً إِنَّكَ أَنْتَ الْوَهَّابُ. رَبَّنَا اغْفِرْ لَنَا وَلِوَالِدِيْنَا كَمَا رَبَّوْنَا صِغَارًا، وَلِجَمِيْعِ الْمُؤْمِنِيْنَ وَالْمُؤْمِنَاتِ وَالْمُسْلِمِيْنَ وَالْمُسْلِمَاتِ الْأَحْيَاءِ مِنْهُمْ وَالْأَمْوَاتِ. رَبَّنَا اٰتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْاٰخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ. وَصَلَّى اللهُ عَلَى سَيِّدِنَا مُحَمَّدٍ وَعَلَى اٰلِهِ وَصَحْبِهِ وَسَلَّمَ وَالْحَمْدُ لِلّٰهِ رَبِّ الْعَالَمِيْنَ',
    latin: "Bismillâhir-rahmânir-rahîm(i). Al-ḫamdulillâhi rabbil-`âlamîn(a), ḫamdan yuwâfî ni`amahu wa yukâfi’u mazîdahu yâ rabbanâ lakal-ḫamdu kamâ yanbaghî lijalâli wajhika wa `adhimi sulthânik(a). Allâhumma shalli wa sallim `ala sayyidinâ Muḫammadin wa âlihi sayyidinâ Muḫammad(in). Allâhumma shalli wa sallim `ala sayyidinâ Muḫammadin shalâtan tunjînâ bihâ min jamî`il-ahwâli wal-âfâti wa taqdî lanâ bihâ min jamî’il-ḫâjâti wa tuthahhirunâ bihâ min jamî`is-sayyi’ati wa tarfa`unâ bihâ `indaka a`lad-darajâti wa tuballighunâ bihâ aqshal-ghâyâti min jamî`il-khairâti fil-ḫayâti wa ba`dal-mamât(i). Allâhumma innâ nas’alukal-luthfa fîmâ jarat bihil-maqâdîru. Allâhumma innâ nas’aluka min khairi mâ sa’alaka minhu sayyidinâ Muḫammadun `abduka wa rasûluka. Wa na`ûdzu bika min sharri mâ sta`âdza ka minhu sayyidinâ wa nabiyyunâ Muḫammadun `abduka wa rasûluka. Allâhumma innâ nas’aluka mûjibâti raḫmatikâ wa `azâ’ima maghfiratika was-salâmata min kulli itsmin wal-ghanîmata min kulli birrin wal-fauza bil-jannati wan-najâta minan-nâri wal-`afwa `indal-ḫisâb(i). Rabbanâ lâ tuzigh qulûbanâ ba`da idz hadaitanâ wa hab lanâ min ladunka raḫmatan innaka antal-wahhâb(u). Rabbanâgh-fir lanâ wa liwâlidînâ kamâ rabbaunâ shighâra(n). Wa lijamî`il-mu’minîna wal-mu’minâti wal-muslimîna wal-muslimâti al-aḫyâ’i minhum wal-amwâti. Rabbanâ âtinâ fid-dunyâ ḫasanatan wa fil-âkhirati ḫasanatan wa qinâ `adzaban-nâri. Wa shallallâhu `ala sayyidinâ Muḫammadin wa `ala âlihi wa shaḫbihi wa sallama wal-ḫamdulillâhi rabbil-`âlamîn(a)",
    terjemah: 'Dengan nama Allah Yang Maha Pengasih. Segala puji bagi Allah, Tuhan semesta alam, pujian yang sesuai dengan nikmat-Nya. Ya Tuhan kami, bagi-Mu segala puji sebagaimana patut bagi keagungan-Mu. Ya Allah, limpahkan rahmat dan salam kepada Nabi Muhammad dan keluarganya. Ya Allah, dengan shalawat itu selamatkan kami dari semua keadaan menakutkan dan cobaan, penuhi kebutuhan kami, bersihkan kami dari kejelekan, angkat derajat kami, dan sampaikan kami pada tujuan kebaikan di hidup dan setelah mati. Ya Allah, kami mohon kelembutan dalam takdir-Mu, mohon kebaikan yang pernah dimohonkan Nabi Muhammad, berlindung dari keburukan yang beliau jauhi. Kami mohon sebab-sebab rahmat-Mu, ampunan-Mu, selamat dari dosa, keuntungan kebaikan, surga, keselamatan dari neraka, dan pengampunan saat hisab. Ya Tuhan kami, jangan sesatkan hati kami setelah Engkau beri petunjuk, berilah kami rahmat dari-Mu. Ampunilah kami dan orang tua kami. Berilah kebaikan di dunia dan akhirat, peliharalah kami dari siksa neraka. Shalawat dan salam untuk Nabi Muhammad, keluarga, dan sahabatnya. Segala puji bagi Allah, Tuhan semesta alam.',
  ),
];


/// Kartu doa usai shalat fardhu dengan rangkaian lengkap yang bisa dibuka.
class DoaSetelahShalatCard extends StatefulWidget {
  const DoaSetelahShalatCard({super.key});

  @override
  State<DoaSetelahShalatCard> createState() => _DoaSetelahShalatCardState();
}

class _DoaSetelahShalatCardState extends State<DoaSetelahShalatCard> {
  bool _diperluas = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final emas = isDark ? AppColors.goldLight : AppColors.goldTua;
    final skema = Theme.of(context).colorScheme;
    final daftar = _diperluas ? _rangkaian : _rangkaian.take(1).toList();

    return ModernCard(
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.22),
                  ),
                ),
                child: Icon(
                  Icons.auto_stories_rounded,
                  color: emas,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Doa Umum Setelah Shalat',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    letterSpacing: -0.15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Rangkaian doa usai shalat fardhu. Mulai dengan istighfar, '
            'lalu ikuti doa-doa berikut.',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: mutedTextColor(context),
            ),
          ),
          const SizedBox(height: 12),
          for (final doa in daftar) ...[
            if (doa != daftar.first) const SizedBox(height: 14),
            if (doa != daftar.first)
              Divider(
                height: 1,
                color: skema.outlineVariant.withValues(alpha: 0.45),
              ),
            if (doa != daftar.first) const SizedBox(height: 12),
            _buildDoa(context, doa, emas),
          ],
          const SizedBox(height: 12),
          Center(
            child: TextButton.icon(
              onPressed: () => setState(() => _diperluas = !_diperluas),
              icon: Icon(
                _diperluas ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                size: 18,
              ),
              label: Text(
                _diperluas
                    ? 'Tampilkan lebih sedikit'
                    : 'Lihat rangkaian lengkap (${_rangkaian.length} doa)',
              ),
            ),
          ),
          Text(
            'Sumber: quran.nu.or.id/doa/doa-shalat',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9.5,
              color: mutedTextColor(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoa(BuildContext context, _Doa doa, Color emas) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              doa.judul,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: emas,
              ),
            ),
            if (doa.jumlah != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  doa.jumlah!,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: emas,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
                .withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context)
                  .colorScheme
                  .outlineVariant
                  .withValues(alpha: 0.45),
            ),
          ),
          child: Text(
            doa.arab,
            textDirection: ui.TextDirection.rtl,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              height: 1.8,
              fontWeight: FontWeight.w500,
              fontFamilyFallback: kFontCadanganArab,
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          doa.latin,
          style: TextStyle(
            fontSize: 10.5,
            height: 1.4,
            color: mutedTextColor(context),
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          doa.terjemah,
          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            color: bodyTextColor(context),
          ),
        ),
      ],
    );
  }
}

/// Label tempat turun surah.
///
/// Data di `chapters_indonesia.json` masih memakai bahasa Inggris
/// ("meccan"/"medinan"). Kalau ditampilkan apa adanya, daftar surah terlihat
/// setengah jadi. Semua halaman memakai helper ini supaya labelnya seragam:
/// "Makkiyah" dan "Madaniyah".
bool isMakkiyah(String place) {
  final value = place.toLowerCase();
  return value.contains('mecc') || value.contains('makk');
}

String placeLabel(String place) => isMakkiyah(place) ? 'Makkiyah' : 'Madaniyah';

import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/video/kajian_feed_service.dart';

/// RSS publik YouTube tidak butuh API key. Tes ini menjaga penguraiannya tetap
/// benar supaya video baru dari kanal ustad otomatis muncul di halaman Kajian.
void main() {
  const rss = '''
<feed xmlns:yt="http://www.youtube.com/xml/schemas/2015">
  <entry>
    <id>yt:video:abc123</id>
    <yt:videoId>abc123</yt:videoId>
    <title>Kajian &amp; Tafsir Al-Qur'an</title>
    <published>2026-11-21T10:00:00+00:00</published>
  </entry>
  <entry>
    <id>yt:video:xyz789</id>
    <yt:videoId>xyz789</yt:videoId>
    <title>Tabligh Akbar</title>
    <published>2026-11-20T08:30:00+00:00</published>
  </entry>
</feed>
''';

  test('parseRss mengurai seluruh entri dan mendekode entitas XML', () {
    const kanal = 'Hanan Attaki';
    const kategori = 'Hanan Attaki';

    final hasil = KajianFeedService.parseRss(rss, kanal, kategori);

    expect(hasil, hasLength(2));
    expect(hasil.first.id, 'abc123');
    expect(hasil.first.title, "Kajian & Tafsir Al-Qur'an");
    expect(hasil.first.channel, kanal);
    expect(hasil.first.category, kategori);
    expect(hasil.first.published, DateTime.parse('2026-11-21T10:00:00Z'));
    expect(hasil.last.id, 'xyz789');
  });

  test('parseRss mengabaikan entri tanpa videoId', () {
    const rusak = '''
<feed><entry><title>Tanpa id</title></entry>
<entry><yt:videoId>oke456</yt:videoId><title>Ada id</title></entry></feed>
''';
    final hasil = KajianFeedService.parseRss(rusak, 'Kanal', 'UAS');
    expect(hasil, hasLength(1));
    expect(hasil.single.id, 'oke456');
  });
}

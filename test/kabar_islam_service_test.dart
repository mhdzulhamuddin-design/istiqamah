import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/news/kabar_islam_service.dart';

void main() {
  test('RSS Khazanah diparse dengan benar', () {
    const xml = '''
<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0"
  xmlns:content="http://purl.org/rss/1.0/modules/content/"
  xmlns:media="http://search.yahoo.com/mrss/">
  <channel>
    <title>Republika Online - Khazanah</title>
    <item>
      <title><![CDATA[Bimbingan Haji 2027]]></title>
      <link>https://example.com/berita/1</link>
      <pubDate>Mon, 09 Nov 2026 15:45:01 +0700</pubDate>
      <category><![CDATA[Khazanah]]></category>
      <media:content url="https://example.com/image.jpg" />
      <description><![CDATA[<p>Biro jasa &amp; layanan haji.</p>]]></description>
    </item>
    <item>
      <title>Hanya judul</title>
      <link>https://example.com/berita/2</link>
    </item>
  </channel>
</rss>
''';

    final items = KabarIslamService.parseBerita(xml);

    expect(items, hasLength(2));

    final pertama = items.first;
    expect(pertama.title, 'Bimbingan Haji 2027');
    expect(pertama.url, 'https://example.com/berita/1');
    expect(pertama.source, 'Republika');
    expect(pertama.category, 'Khazanah');
    expect(pertama.imageUrl, 'https://example.com/image.jpg');
    expect(pertama.publishedAt, isNotNull);
    expect(pertama.description, 'Biro jasa & layanan haji.');

    final kedua = items.last;
    expect(kedua.title, 'Hanya judul');
    expect(kedua.category, 'Khazanah');
    expect(kedua.description, isEmpty);
    expect(kedua.publishedAt, isNull);
    expect(kedua.imageUrl, isNull);
  });
}

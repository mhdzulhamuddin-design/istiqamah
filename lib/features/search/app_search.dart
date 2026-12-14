import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_features.dart';
import '../../core/quran_repository.dart';
import '../doa/doa_repository.dart';

/// Jenis hasil pencarian.
enum SearchKind { feature, surah, doa }

extension SearchKindLabel on SearchKind {
  String get label => switch (this) {
        SearchKind.feature => 'Fitur',
        SearchKind.surah => 'Surah',
        SearchKind.doa => 'Doa',
      };
}

/// Satu hasil pencarian yang seragam untuk semua jenis sumber.
@immutable
class SearchHit {
  const SearchHit({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.route,
    this.icon,
    this.iconAsset,
    this.badge,
    this.rtlText,
  });

  final SearchKind kind;
  final String title;
  final String subtitle;
  final String route;

  /// Ikon untuk hasil fitur. Surah/doa memakai gaya bilah sendiri.
  final IconData? icon;

  /// Aset ikon berwarna pengganti [icon], kalau tersedia.
  final String? iconAsset;

  /// Teks kecil di kanan (mis. nama Arab surah).
  final String? badge;

  /// Teks Arab untuk hasil doa, ditampilkan RTL.
  final String? rtlText;
}

/// Hasil pencarian yang sudah dikelompokkan per jenis, siap ditampilkan.
@immutable
class SearchResults {
  const SearchResults({required this.hits, required this.query});

  final List<SearchHit> hits;
  final String query;

  bool get isEmpty => hits.isEmpty;

  /// Pisahkan hasil per jenis, hanya untuk yang punya isi.
  Map<SearchKind, List<SearchHit>> get byKind {
    final map = <SearchKind, List<SearchHit>>{};
    for (final hit in hits) {
      map.putIfAbsent(hit.kind, () => []).add(hit);
    }
    return map;
  }
}

/// Pencarian terpadu untuk seluruh aplikasi.
///
/// Mencari tiga sumber sekaligus: fitur aplikasi, surah Al-Qur'an, dan doa.
/// Keduanya yang statis (fitur & surah) tersedia offline, sementara doa
/// diambil dari cache lokal sehingga pencarian tetap jalan tanpa internet.
class AppSearch {
  const AppSearch._();

  /// Batas hasil per jenis, supaya doa yang jumlahnya banyak tidak
  /// menabrak daftar fitur di tampilan.
  static const int limitPerKind = 20;

  /// Cache doa agar tidak dibaca berulang dari SharedPreferences tiap ketikan.
  static List<OnlineDoa>? _doaCache;
  static Future<void>? _doaLoad;

  /// Pastikan cache doa sudah terisi. Pembacaan hanya dijalankan satu kali;
  ///[_doaLoad] mencegah proses baca ganda ketika beberapa ketikan cepat
  /// datang bersamaan.
  static Future<void> _ensureDoas() async {
    if (_doaCache != null) return;
    _doaLoad ??= _doaLoadInternal();
    await _doaLoad;
  }

  static Future<List<OnlineDoa>> _doaLoadInternal() async {
    try {
      final cached = await DoaRepository.loadCachedDoas();
      if (cached.isNotEmpty) _doaCache = cached;
      return _doaCache ?? const [];
    } catch (_) {
      return const [];
    } finally {
      _doaLoad = null;
    }
  }

  /// Jalankan pencarian penuh untuk [query].
  static Future<SearchResults> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const SearchResults(hits: [], query: '');

    // Doa baru bisa dicari setelah cache terisi, jadi muat dulu (offline).
    await _ensureDoas();

    final hits = <SearchHit>[
      ..._searchFeatures(q),
      ..._searchSurahs(q),
      ..._searchDoas(q),
    ];
    return SearchResults(hits: hits, query: q);
  }

  static List<SearchHit> _searchFeatures(String q) => [
        for (final f in AppFeatures.search(q).take(limitPerKind))
          SearchHit(
            kind: SearchKind.feature,
            title: f.title,
            subtitle: f.subtitle,
            route: f.route,
            icon: f.icon,
            iconAsset: f.iconAsset,
          ),
      ];

  static List<SearchHit> _searchSurahs(String q) => [
        for (final s in QuranRepository.search(q).take(limitPerKind))
          SearchHit(
            kind: SearchKind.surah,
            title: s.latin,
            subtitle: '${s.meaning} • ${s.verses} ayat',
            route: '/quran/${s.id}',
            badge: '${s.id}',
            rtlText: s.arabic,
          ),
      ];

  static List<SearchHit> _searchDoas(String q) {
    final terms =
        q.toLowerCase().split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    final out = <SearchHit>[];
    for (final d in _doaCache ?? const <OnlineDoa>[]) {
      final hay = '${d.judul} ${d.latin} ${d.artinya} ${d.ayat}'.toLowerCase();
      // Semua kata kunci harus cocok, sama seperti pencarian fitur.
      if (terms.every(hay.contains)) {
        out.add(
          SearchHit(
            kind: SearchKind.doa,
            title: d.judul,
            subtitle: d.artinya,
            route: '/doa',
            rtlText: d.arab,
          ),
        );
        if (out.length >= limitPerKind) break;
      }
    }
    return out;
  }

  /// Surah yang paling sering dibuka, dipakai sebagai saran awal.
  static List<SearchHit> popularSurahs() => [
        for (final id in const [1, 2, 18, 36, 55, 67, 112])
          if (QuranRepository.surah(id) case final s?)
            SearchHit(
              kind: SearchKind.surah,
              title: s.latin,
              subtitle: '${s.meaning} • ${s.verses} ayat',
              route: '/quran/${s.id}',
              badge: '${s.id}',
              rtlText: s.arabic,
            ),
      ];
}

/// Menyimpan daftar pencarian terakhir agar bisa diketuk ulang.
class RecentSearches {
  const RecentSearches._();

  static const _key = 'recent_searches';
  static const _max = 8;

  static Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? const [];
  }

  /// Tambahkan [term] di depan daftar, buang duplikat & batasi [_max].
  static Future<void> add(String term) async {
    final t = term.trim();
    if (t.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? <String>[];
    list.removeWhere((e) => e.toLowerCase() == t.toLowerCase());
    list.insert(0, t);
    if (list.length > _max) list.removeRange(_max, list.length);
    await prefs.setStringList(_key, list);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../app/theme.dart';

/// Widget thumbnail yang memakai cache di disk.
///
/// Thumbnail YouTube tidak ikut aset aplikasi, jadi tanpa cache setiap
/// pembukaan halaman menarik 12 thumbnail lagi. Cache sederhana ini menyimpan
/// berkas hasil unduhan di direktori aplikasi, sehingga tampilan tetap cepat
/// dan tetap muncul saat offline (untuk thumbnail yang pernah dimuat).
class CachedThumbnail extends StatefulWidget {
  const CachedThumbnail({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
  });

  final String url;
  final BoxFit fit;

  @override
  State<CachedThumbnail> createState() => _CachedThumbnailState();
}

class _CachedThumbnailState extends State<CachedThumbnail> {
  File? _file;
  bool _ready = false;
  int _loadId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant CachedThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) _load();
  }

  Future<void> _load() async {
    final loadId = ++_loadId;
    final file = await ThumbnailDiskCache.instance.get(widget.url);
    if (!mounted || loadId != _loadId) return;
    setState(() {
      _file = file;
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const CachedThumbnailPlaceholder();

    final file = _file;
    if (file != null && file.existsSync() && file.lengthSync() > 0) {
      return Image.file(
        file,
        fit: widget.fit,
        errorBuilder: (_, __, ___) => const CachedThumbnailPlaceholder(),
      );
    }
    return const CachedThumbnailPlaceholder();
  }
}

class CachedThumbnailPlaceholder extends StatelessWidget {
  const CachedThumbnailPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryDark,
            Color.alphaBlend(
              AppColors.primary.withValues(alpha: 0.55),
              AppColors.primaryDark,
            ),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.video_library_rounded,
          color: Colors.white.withValues(alpha: 0.18),
          size: 42,
        ),
      ),
    );
  }
}

/// Unduhan + penyimpanan thumbnail ke direktori aplikasi.
///
/// Tidak ada mekanisme pembersihan otomatis selain penulisan ulang berkas
/// yang sudah ada; ukurannya kecil (ratusan KB per thumbnail).
class ThumbnailDiskCache {
  ThumbnailDiskCache._();

  static final ThumbnailDiskCache instance = ThumbnailDiskCache._();

  final Map<String, Future<File?>> _inFlight = {};

  Future<File?> get(String url) async {
    try {
      final dir = await getApplicationSupportDirectory();
      final cacheDir = Directory('${dir.path}/thumbnail_cache');
      await cacheDir.create(recursive: true);

      final file = File('${cacheDir.path}/${_hash(url)}.jpg');
      if (await file.exists() && await file.length() > 0) return file;

      final inFlight = _inFlight[url];
      if (inFlight != null) return inFlight;

      final future = _download(url, file);
      _inFlight[url] = future;
      return future;
    } catch (error) {
      debugPrint('ThumbnailDiskCache gagal: $error');
      return null;
    }
  }

  Future<File?> _download(String url, File file) async {
    try {
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        if (await file.exists()) {
          try {
            await file.delete();
          } catch (_) {}
        }
        return null;
      }
      await file.writeAsBytes(response.bodyBytes, flush: true);
      return file;
    } catch (error) {
      debugPrint('Download thumbnail gagal: $error');
      if (await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }
      return null;
    } finally {
      _inFlight.remove(url);
    }
  }

  /// FNV-1a sederhana, cukup untuk 12 gambar thumbnail.
  String _hash(String value) {
    var hash = 0x811c9dc5;
    for (final codeUnit in value.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16);
  }
}

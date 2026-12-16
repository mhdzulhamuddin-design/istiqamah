import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';

import '../../../app/theme.dart';

/// Pembaca buku PDF "Risalah Tuntunan Shalat Lengkap".
///
/// PDF dibundling sebagai aset, lalu disalin sekali ke direktori dokumen
/// aplikasi karena [PDFView] membutuhkan path berkas nyata, bukan aset.
class TuntunanShalatPage extends StatefulWidget {
  const TuntunanShalatPage({super.key});

  @override
  State<TuntunanShalatPage> createState() => _TuntunanShalatPageState();
}

class _TuntunanShalatPageState extends State<TuntunanShalatPage> {
  static const _aset = 'assets/pdf/tuntunan_shalat_lengkap.pdf';

  String? _lokasiBerkas;
  String? _galat;
  PDFViewController? _pengatur;
  int _halaman = 0;
  int _jumlah = 0;

  @override
  void initState() {
    super.initState();
    _siapkanBerkas();
  }

  Future<void> _siapkanBerkas() async {
    try {
      final data = await rootBundle.load(_aset);
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      final dir = await getApplicationDocumentsDirectory();
      final berkas = File('${dir.path}/tuntunan_shalat_lengkap.pdf');
      if (!berkas.existsSync() || berkas.lengthSync() != bytes.length) {
        await berkas.writeAsBytes(bytes, flush: true);
      }
      if (!mounted) return;
      setState(() => _lokasiBerkas = berkas.path);
    } catch (e) {
      if (!mounted) return;
      setState(() => _galat = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Tuntunan Shalat Lengkap'),
      ),
      body: Column(
        children: [
          if (_lokasiBerkas != null) ...[
            Container(
              width: double.infinity,
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                _jumlah > 0
                    ? 'Halaman ${_halaman + 1} dari $_jumlah'
                    : 'Menyiapkan halaman...',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: mutedTextColor(context),
                ),
              ),
            ),
            Expanded(
              child: PDFView(
                filePath: _lokasiBerkas,
                enableSwipe: true,
                swipeHorizontal: false,
                autoSpacing: true,
                pageFling: true,
                pageSnap: true,
                fitPolicy: FitPolicy.WIDTH,
                backgroundColor: Colors.transparent,
                onRender: (jumlah) {
                  if (!mounted) return;
                  setState(() => _jumlah = jumlah ?? 0);
                },
                onPageChanged: (halaman, total) {
                  if (!mounted) return;
                  setState(() {
                    _halaman = halaman ?? 0;
                    _jumlah = total ?? 0;
                  });
                },
                onViewCreated: (pengatur) => _pengatur = pengatur,
                onError: (error) {
                  if (!mounted) return;
                  setState(() => _galat = error.toString());
                },
              ),
            ),
          ],
          if (_lokasiBerkas == null && _galat == null)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_galat != null)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Gagal membuka buku: $_galat',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: mutedTextColor(context)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

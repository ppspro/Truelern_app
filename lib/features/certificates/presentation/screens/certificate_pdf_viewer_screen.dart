import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/theme/app_colors.dart';

class CertificatePdfViewerScreen extends StatefulWidget {
  const CertificatePdfViewerScreen({
    super.key,
    required this.filePath,
    required this.title,
  });

  final String filePath;
  final String title;

  @override
  State<CertificatePdfViewerScreen> createState() =>
      _CertificatePdfViewerScreenState();
}

class _CertificatePdfViewerScreenState
    extends State<CertificatePdfViewerScreen> {
  String? _error;
  int _pages = 0;
  int _page = 0;
  bool _isSaving = false;

  Future<void> _saveToDownloads() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final source = File(widget.filePath);
      if (!await source.exists()) {
        throw Exception('PDF file not found.');
      }

      final safeName = widget.title
          .replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_')
          .replaceAll(RegExp(r'^_+|_+$'), '');
      final fileName = '${safeName.isEmpty ? 'document' : safeName}.pdf';

      File dest;
      if (Platform.isAndroid) {
        final downloadsDir = Directory('/storage/emulated/0/Download');
        if (await downloadsDir.exists()) {
          try {
            dest = await source.copy('${downloadsDir.path}/$fileName');
          } on FileSystemException {
            final fallbackDir =
                await getExternalStorageDirectory() ??
                await getApplicationDocumentsDirectory();
            dest = await source.copy('${fallbackDir.path}/$fileName');
          }
        } else {
          final fallbackDir =
              await getExternalStorageDirectory() ??
              await getApplicationDocumentsDirectory();
          dest = await source.copy('${fallbackDir.path}/$fileName');
        }
      } else {
        final targetDir = await getApplicationDocumentsDirectory();
        dest = await source.copy('${targetDir.path}/$fileName');
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved to ${dest.path}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save PDF: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: context.themed(Colors.white, AppDarkColors.surface),
        actions: [
          IconButton(
            tooltip: 'Download PDF',
            onPressed: _isSaving ? null : _saveToDownloads,
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_rounded),
          ),
        ],
      ),
      body: _error == null
          ? PDFView(
              filePath: widget.filePath,
              enableSwipe: true,
              swipeHorizontal: false,
              autoSpacing: true,
              pageFling: true,
              onRender: (pages) => setState(() => _pages = pages ?? 0),
              onPageChanged: (page, total) => setState(() {
                _page = page ?? 0;
                _pages = total ?? _pages;
              }),
              onError: (error) => setState(() => _error = error.toString()),
              onPageError: (page, error) =>
                  setState(() => _error = 'Page $page: $error'),
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Unable to render this PDF: $_error'),
              ),
            ),
      bottomNavigationBar: _pages > 0
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  'Page ${_page + 1} of $_pages',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : null,
    );
  }
}

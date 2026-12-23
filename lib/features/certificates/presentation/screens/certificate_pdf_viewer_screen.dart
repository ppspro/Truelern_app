import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: context.themed(Colors.white, AppDarkColors.surface),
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

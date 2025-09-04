import 'package:flutter/material.dart';
import 'package:pixara/l10n/app_localizations.dart';
import 'package:pdfx/pdfx.dart';

class PdfViewPage extends StatefulWidget {
  final String path;
  final String title;
  final int initialPage;

  const PdfViewPage({
    super.key,
    required this.path,
    required this.title,
    this.initialPage = 1,
  });

  @override
  State<PdfViewPage> createState() => _PdfViewPageState();
}

class _PdfViewPageState extends State<PdfViewPage> {
  late final PdfController _controller;
  int _pagesCount = 0;

  @override
  void initState() {
    super.initState();
    _controller = PdfController(
      document: PdfDocument.openFile(widget.path),
      initialPage: widget.initialPage,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: PdfView(
        controller: _controller,
        onDocumentLoaded: (doc) => setState(() => _pagesCount = doc.pagesCount),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {
                  _controller.previousPage(
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.ease);
                },
                icon: const Icon(Icons.chevron_left),
              ),
              ValueListenableBuilder<int>(
                valueListenable: _controller.pageListenable,
                builder: (context, page, _) {
                  final total = _pagesCount == 0 ? 1 : _pagesCount;
                  return Text(l10n.pageOf(page, total));
                },
              ),
              IconButton(
                onPressed: () {
                  _controller.nextPage(
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.ease);
                },
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

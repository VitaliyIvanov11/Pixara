import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import 'package:pdfx/pdfx.dart';
import 'package:image/image.dart' as img;
import 'package:pixara/l10n/app_localizations.dart';

class SimilarPhotosPage extends StatefulWidget {
  const SimilarPhotosPage({super.key});

  @override
  State<SimilarPhotosPage> createState() => _SimilarPhotosPageState();
}

class _SimilarPhotosPageState extends State<SimilarPhotosPage> {
  List<img.Image> _images = [];
  List<List<int>> _similarPairs = [];
  bool _busy = false;
  String? _pdfName;

  Future<void> _pickPdf() async {
    setState(() => _busy = true);
    try {
      const typeGroup = XTypeGroup(label: 'pdf', extensions: ['pdf']);
      final file = await openFile(acceptedTypeGroups: [typeGroup]);
      if (file == null) return;
      _pdfName = file.name;
      final images = await _extractImagesFromPdf(file.path);
      final pairs = _findSimilarImages(images);
      setState(() {
        _images = images;
        _similarPairs = pairs;
      });
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<List<img.Image>> _extractImagesFromPdf(String pdfPath) async {
    final pdfDoc = await PdfDocument.openFile(pdfPath);
    List<img.Image> images = [];
    for (int i = 1; i <= pdfDoc.pagesCount; i++) {
      final page = await pdfDoc.getPage(i);
      final pageImage = await page.render(
        width: page.width,
        height: page.height,
        format: PdfPageImageFormat.png,
      );
      if (pageImage != null) {
        final decoded = img.decodeImage(pageImage.bytes);
        if (decoded != null) images.add(decoded);
      }
      await page.close();
    }
    await pdfDoc.close();
    return images;
  }

  List<int> _getImageHistogram(img.Image image) {
    final bytes = image.getBytes();
    final bins = List<int>.filled(16, 0);
    for (int i = 0; i < bytes.length; i += 4) {
      int r = bytes[i];
      int g = bytes[i + 1];
      int b = bytes[i + 2];
      int brightness = ((r * 30 + g * 59 + b * 11) ~/ 100);
      int bin = (brightness * bins.length ~/ 256).clamp(0, bins.length - 1);
      bins[bin]++;
    }
    return bins;
  }

  List<List<int>> _findSimilarImages(List<img.Image> images) {
    List<List<int>> histograms = images.map(_getImageHistogram).toList();
    List<List<int>> similarPairs = [];
    for (int i = 0; i < histograms.length; i++) {
      for (int j = i + 1; j < histograms.length; j++) {
        int diff = 0;
        for (int k = 0; k < histograms[i].length; k++) {
          diff += (histograms[i][k] - histograms[j][k]).abs();
        }
        if (diff < 500) {
          similarPairs.add([i, j]);
        }
      }
    }
    return similarPairs;
  }

  Uint8List _imageToBytes(img.Image image) {
    return Uint8List.fromList(img.encodePng(image));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).similarPhotos)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton.icon(
              onPressed: _busy ? null : _pickPdf,
              icon: const Icon(Icons.picture_as_pdf),
              label: Text(_pdfName ?? AppLocalizations.of(context).selectPdf),
            ),
          ),
          if (_busy) const LinearProgressIndicator(),
          if (_similarPairs.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: _similarPairs.length,
                itemBuilder: (context, index) {
                  final pair = _similarPairs[index];
                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        Image.memory(_imageToBytes(_images[pair[0]]),
                            width: 100, height: 100),
                        const SizedBox(width: 16),
                        Image.memory(_imageToBytes(_images[pair[1]]),
                            width: 100, height: 100),
                      ],
                    ),
                  );
                },
              ),
            ),
          if (!_busy && _similarPairs.isEmpty && _images.isNotEmpty)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('No similar photos found'),
            ),
        ],
      ),
    );
  }
}
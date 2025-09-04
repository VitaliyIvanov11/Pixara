import 'dart:typed_data';
import 'package:pdfx/pdfx.dart';
import 'package:path/path.dart' as p;
import 'library_dir.dart';

class PdfImageData {
  final String pdfPath;
  final int pageNumber;
  final Uint8List imageBytes;
  final int width;
  final int height;
  
  PdfImageData({
    required this.pdfPath,
    required this.pageNumber,
    required this.imageBytes,
    required this.width,
    required this.height,
  });
}

class PdfImageExtractor {
  static Future<List<PdfImageData>> extractImagesFromPdf(String pdfPath) async {
    final images = <PdfImageData>[];
    
    try {
      final document = await PdfDocument.openFile(pdfPath);
      
      for (int i = 1; i <= document.pagesCount; i++) {
        final page = await document.getPage(i);
        final pageImage = await page.render(
          width: 300, // Уменьшаем размер для быстрой обработки
          height: 300,
          format: PdfPageImageFormat.png,
        );
        
        if (pageImage != null) {
          images.add(PdfImageData(
            pdfPath: pdfPath,
            pageNumber: i,
            imageBytes: pageImage.bytes,
            width: pageImage.width ?? 300,
            height: pageImage.height ?? 300,
          ));
        }
        
        await page.close();
      }
      
      await document.close();
    } catch (e) {
      print('Error extracting images from $pdfPath: $e');
    }
    
    return images;
  }
  
  static Future<List<PdfImageData>> extractFromAllPdfs() async {
    final allImages = <PdfImageData>[];
    
    // Извлекаем из корневой папки
    final rootPdfs = await LibraryDir.listPdfsInRoot();
    for (final pdf in rootPdfs) {
      final images = await extractImagesFromPdf(pdf.path);
      allImages.addAll(images);
    }
    
    // Извлекаем из подпапок
    final folders = await LibraryDir.listFolders();
    for (final folder in folders) {
      final folderName = p.basename(folder.path);
      final pdfs = await LibraryDir.listPdfsIn(folderName);
      for (final pdf in pdfs) {
        final images = await extractImagesFromPdf(pdf.path);
        allImages.addAll(images);
      }
    }
    
    return allImages;
  }
}
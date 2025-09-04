import 'dart:typed_data';
import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfx/pdfx.dart';
import 'library_dir.dart';

class RealImageResult {
  final String pdfPath;
  final int page;
  final double similarity;
  final String reason;
  
  RealImageResult(this.pdfPath, this.page, this.similarity, this.reason);
}

class RealImageSearch {
  // Простое сравнение изображений по пикселям
  static double compareImages(Uint8List img1, Uint8List img2) {
    try {
      final image1 = img.decodeImage(img1);
      final image2 = img.decodeImage(img2);
      
      if (image1 == null || image2 == null) return 0.0;
      
      // Уменьшаем до 16x16 для быстрого сравнения
      final small1 = img.copyResize(image1, width: 16, height: 16);
      final small2 = img.copyResize(image2, width: 16, height: 16);
      
      int totalDiff = 0;
      int pixels = 0;
      
      for (int y = 0; y < 16; y++) {
        for (int x = 0; x < 16; x++) {
          final pixel1 = small1.getPixel(x, y);
          final pixel2 = small2.getPixel(x, y);
          
          final rDiff = (pixel1.r - pixel2.r).abs();
          final gDiff = (pixel1.g - pixel2.g).abs();
          final bDiff = (pixel1.b - pixel2.b).abs();
          
          totalDiff += (rDiff + gDiff + bDiff).toInt();
          pixels++;
        }
      }
      
      final avgDiff = totalDiff / pixels;
      const maxDiff = 255 * 3; // максимальная разница на пиксель
      
      return ((maxDiff - avgDiff) / maxDiff * 100).clamp(0, 100);
    } catch (e) {
      return 0.0;
    }
  }
  
  // Реальный поиск по содержимому PDF
  static Future<List<RealImageResult>> searchInPdfs(Uint8List queryBytes) async {
    final results = <RealImageResult>[];
    
    try {
      print('Starting real image search...');
      
      // Получаем все PDF файлы
      final allPdfs = <File>[];
      
      final rootPdfs = await LibraryDir.listPdfsInRoot();
      allPdfs.addAll(rootPdfs);
      
      final folders = await LibraryDir.listFolders();
      for (final folder in folders) {
        final folderName = p.basename(folder.path);
        final pdfs = await LibraryDir.listPdfsIn(folderName);
        allPdfs.addAll(pdfs);
      }
      
      print('Found ${allPdfs.length} PDF files to analyze');
      
      // Анализируем каждый PDF (ограничиваем до 5 файлов для скорости)
      for (int i = 0; i < allPdfs.length && i < 5; i++) {
        final pdf = allPdfs[i];
        print('Analyzing PDF: ${p.basename(pdf.path)}');
        
        try {
          final document = await PdfDocument.openFile(pdf.path);
          
          // Проверяем первые 3 страницы
          final maxPages = document.pagesCount > 3 ? 3 : document.pagesCount;
          
          for (int pageNum = 1; pageNum <= maxPages; pageNum++) {
            try {
              final page = await document.getPage(pageNum);
              final pageImage = await page.render(
                width: 200, // Маленький размер для скорости
                height: 200,
                format: PdfPageImageFormat.png,
              );
              
              if (pageImage != null) {
                final similarity = compareImages(queryBytes, pageImage.bytes);
                
                if (similarity > 30) { // Порог схожести
                  results.add(RealImageResult(
                    pdf.path,
                    pageNum,
                    similarity,
                    'Визуальное сходство',
                  ));
                }
              }
              
              await page.close();
            } catch (e) {
              print('Error processing page $pageNum: $e');
            }
          }
          
          await document.close();
        } catch (e) {
          print('Error processing PDF ${pdf.path}: $e');
        }
      }
      
      // Сортируем по схожести
      results.sort((a, b) => b.similarity.compareTo(a.similarity));
      
      print('Found ${results.length} similar images');
      
    } catch (e) {
      print('Error in real image search: $e');
    }
    
    return results.take(10).toList();
  }
}
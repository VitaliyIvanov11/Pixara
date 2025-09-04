import 'dart:typed_data';
import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfx/pdfx.dart';
import 'library_dir.dart';

class VisualSearchResult {
  final String pdfPath;
  final int page;
  final double similarity;
  final Uint8List thumbnail;
  
  VisualSearchResult(this.pdfPath, this.page, this.similarity, this.thumbnail);
}

class VisualSearch {
  // Простое сравнение изображений по пикселям
  static double compareImages(img.Image img1, img.Image img2) {
    // Уменьшаем оба изображения до 8x8
    final small1 = img.copyResize(img1, width: 8, height: 8);
    final small2 = img.copyResize(img2, width: 8, height: 8);
    
    double totalDiff = 0;
    int pixels = 0;
    
    for (int y = 0; y < 8; y++) {
      for (int x = 0; x < 8; x++) {
        final pixel1 = small1.getPixel(x, y);
        final pixel2 = small2.getPixel(x, y);
        
        // Сравниваем яркость пикселей
        final brightness1 = (pixel1.r + pixel1.g + pixel1.b) / 3;
        final brightness2 = (pixel2.r + pixel2.g + pixel2.b) / 3;
        
        totalDiff += (brightness1 - brightness2).abs();
        pixels++;
      }
    }
    
    final avgDiff = totalDiff / pixels;
    final similarity = (255 - avgDiff) / 255 * 100;
    return similarity.clamp(0, 100);
  }
  
  // Поиск похожих изображений в PDF
  static Future<List<VisualSearchResult>> findSimilar(Uint8List queryBytes) async {
    final results = <VisualSearchResult>[];
    
    try {
      // Декодируем запрос
      final queryImage = img.decodeImage(queryBytes);
      if (queryImage == null) return results;
      
      print('Starting visual search...');
      
      // Получаем все PDF файлы
      final allPdfs = <File>[];
      
      try {
        final rootPdfs = await LibraryDir.listPdfsInRoot();
        allPdfs.addAll(rootPdfs);
        print('Found ${rootPdfs.length} PDFs in root');
        
        final folders = await LibraryDir.listFolders();
        print('Found ${folders.length} folders');
        
        for (final folder in folders) {
          final folderName = p.basename(folder.path);
          final pdfs = await LibraryDir.listPdfsIn(folderName);
          allPdfs.addAll(pdfs);
          print('Found ${pdfs.length} PDFs in folder $folderName');
        }
      } catch (e) {
        print('Error getting PDF files: $e');
      }
      
      // Ограничиваем для скорости
      final pdfsToProcess = allPdfs.take(allPdfs.length).toList();
      print('Searching in ${pdfsToProcess.length} PDF files');
      
      for (final pdf in pdfsToProcess) {
        print('Processing: ${p.basename(pdf.path)}');
        
        try {
          final document = await PdfDocument.openFile(pdf.path);
          final maxPages = math.min(document.pagesCount, 10); // Первые 10 страниц
          
          for (int pageNum = 1; pageNum <= maxPages; pageNum++) {
            try {
              final page = await document.getPage(pageNum);
              final pageImage = await page.render(
                width: 100, // Маленький размер для скорости
                height: 100,
                format: PdfPageImageFormat.png,
              );
              
              if (pageImage != null) {
                final pdfImg = img.decodeImage(pageImage.bytes);
                if (pdfImg != null) {
                  final similarity = compareImages(queryImage, pdfImg);
                  
                  // Добавляем все результаты, даже с низкой схожестью
                  results.add(VisualSearchResult(
                    pdf.path,
                    pageNum,
                    similarity,
                    pageImage.bytes,
                  ));
                  
                  print('Page $pageNum similarity: ${similarity.toStringAsFixed(1)}%');
                }
              }
              
              await page.close();
            } catch (e) {
              print('Error processing page $pageNum: $e');
            }
          }
          
          await document.close();
        } catch (e) {
          print('Error processing PDF: $e');
        }
      }
      
      // Сортируем по схожести (самые похожие первыми)
      results.sort((a, b) => b.similarity.compareTo(a.similarity));
      
      print('Found ${results.length} results');
      
    } catch (e) {
      print('Error in visual search: $e');
    }
    
    return results.take(20).toList();
  }
}
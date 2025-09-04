import 'dart:typed_data';
import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfx/pdfx.dart';
import 'library_dir.dart';
import 'visual_search.dart';
import 'shape_detector.dart';

class EnhancedVisualSearch {
  // 1. Поиск по контурам и краям
  static double compareEdges(img.Image img1, img.Image img2) {
    final edges1 = _detectEdges(img1);
    final edges2 = _detectEdges(img2);
    return _compareImages(edges1, edges2);
  }
  
  static img.Image _detectEdges(img.Image image) {
    final gray = img.grayscale(image);
    final edges = img.Image(width: gray.width, height: gray.height);
    
    for (int y = 1; y < gray.height - 1; y++) {
      for (int x = 1; x < gray.width - 1; x++) {
        final gx = gray.getPixel(x + 1, y).r - gray.getPixel(x - 1, y).r;
        final gy = gray.getPixel(x, y + 1).r - gray.getPixel(x, y - 1).r;
        final magnitude = math.sqrt(gx * gx + gy * gy).toInt().clamp(0, 255);
        edges.setPixel(x, y, img.ColorRgb8(magnitude, magnitude, magnitude));
      }
    }
    return edges;
  }
  
  // 2. Поиск по цветовой гистограмме
  static double compareColorHistogram(img.Image img1, img.Image img2) {
    final hist1 = _buildColorHistogram(img1);
    final hist2 = _buildColorHistogram(img2);
    
    double similarity = 0;
    for (int i = 0; i < hist1.length; i++) {
      similarity += math.min(hist1[i], hist2[i]);
    }
    return similarity * 100;
  }
  
  static List<double> _buildColorHistogram(img.Image image) {
    final histogram = List.filled(64, 0.0); // 4x4x4 RGB bins
    
    for (final pixel in image) {
      final r = (pixel.r / 64).floor().clamp(0, 3);
      final g = (pixel.g / 64).floor().clamp(0, 3);
      final b = (pixel.b / 64).floor().clamp(0, 3);
      histogram[r * 16 + g * 4 + b]++;
    }
    
    final total = image.width * image.height;
    return histogram.map((count) => count / total).toList();
  }
  
  // 3. Поиск по текстуре (локальные бинарные паттерны)
  static double compareTexture(img.Image img1, img.Image img2) {
    final lbp1 = _calculateLBP(img1);
    final lbp2 = _calculateLBP(img2);
    return _compareHistograms(lbp1, lbp2);
  }
  
  static List<int> _calculateLBP(img.Image image) {
    final gray = img.grayscale(image);
    final histogram = List.filled(256, 0);
    
    for (int y = 1; y < gray.height - 1; y++) {
      for (int x = 1; x < gray.width - 1; x++) {
        final center = gray.getPixel(x, y).r;
        int lbp = 0;
        
        // 8 соседних пикселей
        final neighbors = [
          gray.getPixel(x - 1, y - 1).r,
          gray.getPixel(x, y - 1).r,
          gray.getPixel(x + 1, y - 1).r,
          gray.getPixel(x + 1, y).r,
          gray.getPixel(x + 1, y + 1).r,
          gray.getPixel(x, y + 1).r,
          gray.getPixel(x - 1, y + 1).r,
          gray.getPixel(x - 1, y).r,
        ];
        
        for (int i = 0; i < 8; i++) {
          if (neighbors[i] >= center) {
            lbp |= (1 << i);
          }
        }
        histogram[lbp]++;
      }
    }
    return histogram;
  }
  
  // 4. Комбинированный поиск
  static Future<List<VisualSearchResult>> findSimilarEnhanced(Uint8List queryBytes) async {
    final results = <VisualSearchResult>[];
    
    try {
      final queryImage = img.decodeImage(queryBytes);
      if (queryImage == null) return results;
      
      final allPdfs = await _getAllPdfs();
      final pdfsToProcess = allPdfs.take(allPdfs.length).toList();
      
      for (final pdf in pdfsToProcess) {
        try {
          final document = await PdfDocument.openFile(pdf.path);
          final maxPages = math.min(document.pagesCount, 15);
          
          for (int pageNum = 1; pageNum <= maxPages; pageNum++) {
            try {
              final page = await document.getPage(pageNum);
              final pageImage = await page.render(
                width: 200,
                height: 200,
                format: PdfPageImageFormat.png,
              );
              
              if (pageImage != null) {
                final pdfImg = img.decodeImage(pageImage.bytes);
                if (pdfImg != null) {
                  // Комбинируем разные методы
                  final pixelSim = _compareImages(queryImage, pdfImg);
                  final edgeSim = compareEdges(queryImage, pdfImg);
                  final colorSim = compareColorHistogram(queryImage, pdfImg);
                  final textureSim = compareTexture(queryImage, pdfImg);
                  
                  // Детекция форм и цветов
                  final queryCircles = ShapeDetector.detectCircles(queryImage);
                  final pageCircles = ShapeDetector.detectCircles(pdfImg);
                  final queryRects = ShapeDetector.detectRectangles(queryImage);
                  final pageRects = ShapeDetector.detectRectangles(pdfImg);
                  final queryGray = ShapeDetector.detectGrayObjects(queryImage);
                  final pageGray = ShapeDetector.detectGrayObjects(pdfImg);
                  
                  double shapeSim = 0;
                  // Круглые объекты
                  if (queryCircles > 30 && pageCircles > 30) shapeSim += 50;
                  // Квадратные/прямоугольные объекты
                  if (queryRects > 40 && pageRects > 40) shapeSim += 30;
                  // Серые объекты
                  if (queryGray > 50 && pageGray > 50) shapeSim += 20;
                  
                  // Взвешенная комбинация
                  final combinedSim = (pixelSim * 0.2 + 
                                     edgeSim * 0.2 + 
                                     colorSim * 0.2 + 
                                     textureSim * 0.2 +
                                     shapeSim * 0.2);
                  
                  results.add(VisualSearchResult(
                    pdf.path,
                    pageNum,
                    combinedSim,
                    pageImage.bytes,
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
          print('Error processing PDF: $e');
        }
      }
      
      results.sort((a, b) => b.similarity.compareTo(a.similarity));
    } catch (e) {
      print('Error in enhanced visual search: $e');
    }
    
    return results.take(20).toList();
  }
  
  static double _compareImages(img.Image img1, img.Image img2) {
    final small1 = img.copyResize(img1, width: 16, height: 16);
    final small2 = img.copyResize(img2, width: 16, height: 16);
    
    double totalDiff = 0;
    int pixels = 0;
    
    for (int y = 0; y < 16; y++) {
      for (int x = 0; x < 16; x++) {
        final pixel1 = small1.getPixel(x, y);
        final pixel2 = small2.getPixel(x, y);
        
        final diff = math.sqrt(
          math.pow(pixel1.r - pixel2.r, 2) +
          math.pow(pixel1.g - pixel2.g, 2) +
          math.pow(pixel1.b - pixel2.b, 2)
        );
        
        totalDiff += diff;
        pixels++;
      }
    }
    
    final avgDiff = totalDiff / pixels;
    return (441.67 - avgDiff) / 441.67 * 100; // 441.67 = sqrt(255^2 * 3)
  }
  
  static double _compareHistograms(List<int> hist1, List<int> hist2) {
    double intersection = 0;
    double union = 0;
    
    for (int i = 0; i < hist1.length; i++) {
      intersection += math.min(hist1[i], hist2[i]);
      union += math.max(hist1[i], hist2[i]);
    }
    
    return union > 0 ? (intersection / union) * 100 : 0;
  }
  
  static Future<List<File>> _getAllPdfs() async {
    final allPdfs = <File>[];
    try {
      final rootPdfs = await LibraryDir.listPdfsInRoot();
      allPdfs.addAll(rootPdfs);
      
      final folders = await LibraryDir.listFolders();
      for (final folder in folders) {
        final folderName = p.basename(folder.path);
        final pdfs = await LibraryDir.listPdfsIn(folderName);
        allPdfs.addAll(pdfs);
      }
    } catch (e) {
      print('Error getting PDF files: $e');
    }
    return allPdfs;
  }
}


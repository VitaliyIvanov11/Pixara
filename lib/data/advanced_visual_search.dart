import 'dart:typed_data';
import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfx/pdfx.dart';
import 'library_dir.dart';
import 'visual_search.dart';

class AdvancedVisualSearch {
  // 1. SIFT-подобный дескриптор ключевых точек
  static List<KeyPoint> extractKeyPoints(img.Image image) {
    final gray = img.grayscale(image);
    final keyPoints = <KeyPoint>[];
    
    // Простая детекция углов (Harris corner detector упрощенный)
    for (int y = 2; y < gray.height - 2; y += 4) {
      for (int x = 2; x < gray.width - 2; x += 4) {
        final response = _harrisResponse(gray, x, y);
        if (response > 1000) {
          final descriptor = _computeDescriptor(gray, x, y);
          keyPoints.add(KeyPoint(x, y, response, descriptor));
        }
      }
    }
    
    // Сортируем по силе отклика и берем топ-50
    keyPoints.sort((a, b) => b.response.compareTo(a.response));
    return keyPoints.take(50).toList();
  }
  
  static double _harrisResponse(img.Image gray, int x, int y) {
    double ixx = 0, iyy = 0, ixy = 0;
    
    for (int dy = -1; dy <= 1; dy++) {
      for (int dx = -1; dx <= 1; dx++) {
        final ix = gray.getPixel(x + dx + 1, y + dy).r - gray.getPixel(x + dx - 1, y + dy).r;
        final iy = gray.getPixel(x + dx, y + dy + 1).r - gray.getPixel(x + dx, y + dy - 1).r;
        
        ixx += ix * ix;
        iyy += iy * iy;
        ixy += ix * iy;
      }
    }
    
    final det = ixx * iyy - ixy * ixy;
    final trace = ixx + iyy;
    return det - 0.04 * trace * trace;
  }
  
  static List<double> _computeDescriptor(img.Image gray, int x, int y) {
    final descriptor = <double>[];
    
    // 8x8 патч вокруг ключевой точки
    for (int dy = -4; dy < 4; dy++) {
      for (int dx = -4; dx < 4; dx++) {
        final px = (x + dx).clamp(0, gray.width - 1);
        final py = (y + dy).clamp(0, gray.height - 1);
        descriptor.add(gray.getPixel(px, py).r.toDouble());
      }
    }
    
    // Нормализация
    final mean = descriptor.reduce((a, b) => a + b) / descriptor.length;
    final variance = descriptor.map((v) => (v - mean) * (v - mean)).reduce((a, b) => a + b) / descriptor.length;
    final std = math.sqrt(variance);
    
    if (std > 0) {
      for (int i = 0; i < descriptor.length; i++) {
        descriptor[i] = (descriptor[i] - mean) / std;
      }
    }
    
    return descriptor;
  }
  
  // 2. Сопоставление ключевых точек
  static double matchKeyPoints(List<KeyPoint> kp1, List<KeyPoint> kp2) {
    if (kp1.isEmpty || kp2.isEmpty) return 0;
    
    int matches = 0;
    const threshold = 0.8;
    
    for (final k1 in kp1) {
      double bestDist = double.infinity;
      double secondBest = double.infinity;
      
      for (final k2 in kp2) {
        final dist = _descriptorDistance(k1.descriptor, k2.descriptor);
        if (dist < bestDist) {
          secondBest = bestDist;
          bestDist = dist;
        } else if (dist < secondBest) {
          secondBest = dist;
        }
      }
      
      // Lowe's ratio test
      if (bestDist < threshold * secondBest) {
        matches++;
      }
    }
    
    return matches / math.max(kp1.length, kp2.length) * 100;
  }
  
  static double _descriptorDistance(List<double> d1, List<double> d2) {
    double sum = 0;
    for (int i = 0; i < math.min(d1.length, d2.length); i++) {
      sum += (d1[i] - d2[i]) * (d1[i] - d2[i]);
    }
    return math.sqrt(sum);
  }
  
  // 3. Анализ формы через моменты Ху
  static List<double> computeHuMoments(img.Image image) {
    final gray = img.grayscale(image);
    final binary = _threshold(gray, 128);
    
    // Вычисляем центральные моменты
    double m00 = 0, m10 = 0, m01 = 0;
    double m20 = 0, m11 = 0, m02 = 0;
    double m30 = 0, m21 = 0, m12 = 0, m03 = 0;
    
    for (int y = 0; y < binary.height; y++) {
      for (int x = 0; x < binary.width; x++) {
        if (binary.getPixel(x, y).r > 0) {
          m00 += 1;
          m10 += x;
          m01 += y;
          m20 += x * x;
          m11 += x * y;
          m02 += y * y;
          m30 += x * x * x;
          m21 += x * x * y;
          m12 += x * y * y;
          m03 += y * y * y;
        }
      }
    }
    
    if (m00 == 0) return List.filled(7, 0);
    
    final xc = m10 / m00;
    final yc = m01 / m00;
    
    // Центральные моменты
    double mu20 = 0, mu11 = 0, mu02 = 0;
    double mu30 = 0, mu21 = 0, mu12 = 0, mu03 = 0;
    
    for (int y = 0; y < binary.height; y++) {
      for (int x = 0; x < binary.width; x++) {
        if (binary.getPixel(x, y).r > 0) {
          final dx = x - xc;
          final dy = y - yc;
          mu20 += dx * dx;
          mu11 += dx * dy;
          mu02 += dy * dy;
          mu30 += dx * dx * dx;
          mu21 += dx * dx * dy;
          mu12 += dx * dy * dy;
          mu03 += dy * dy * dy;
        }
      }
    }
    
    // Нормализованные моменты
    final area = math.pow(m00, 2);
    final eta20 = mu20 / area;
    final eta11 = mu11 / area;
    final eta02 = mu02 / area;
    final eta30 = mu30 / math.pow(m00, 2.5);
    final eta21 = mu21 / math.pow(m00, 2.5);
    final eta12 = mu12 / math.pow(m00, 2.5);
    final eta03 = mu03 / math.pow(m00, 2.5);
    
    // 7 инвариантов Ху
    final hu1 = eta20 + eta02;
    final hu2 = (eta20 - eta02) * (eta20 - eta02) + 4 * eta11 * eta11;
    final hu3 = (eta30 - 3 * eta12) * (eta30 - 3 * eta12) + (3 * eta21 - eta03) * (3 * eta21 - eta03);
    final hu4 = (eta30 + eta12) * (eta30 + eta12) + (eta21 + eta03) * (eta21 + eta03);
    final hu5 = (eta30 - 3 * eta12) * (eta30 + eta12) * ((eta30 + eta12) * (eta30 + eta12) - 3 * (eta21 + eta03) * (eta21 + eta03)) +
               (3 * eta21 - eta03) * (eta21 + eta03) * (3 * (eta30 + eta12) * (eta30 + eta12) - (eta21 + eta03) * (eta21 + eta03));
    final hu6 = (eta20 - eta02) * ((eta30 + eta12) * (eta30 + eta12) - (eta21 + eta03) * (eta21 + eta03)) +
               4 * eta11 * (eta30 + eta12) * (eta21 + eta03);
    final hu7 = (3 * eta21 - eta03) * (eta30 + eta12) * ((eta30 + eta12) * (eta30 + eta12) - 3 * (eta21 + eta03) * (eta21 + eta03)) -
               (eta30 - 3 * eta12) * (eta21 + eta03) * (3 * (eta30 + eta12) * (eta30 + eta12) - (eta21 + eta03) * (eta21 + eta03));
    
    return [hu1, hu2, hu3, hu4, hu5, hu6, hu7];
  }
  
  static img.Image _threshold(img.Image gray, int threshold) {
    final binary = img.Image(width: gray.width, height: gray.height);
    for (int y = 0; y < gray.height; y++) {
      for (int x = 0; x < gray.width; x++) {
        final value = gray.getPixel(x, y).r > threshold ? 255 : 0;
        binary.setPixel(x, y, img.ColorRgb8(value, value, value));
      }
    }
    return binary;
  }
  
  static double compareHuMoments(List<double> hu1, List<double> hu2) {
    double sum = 0;
    for (int i = 0; i < 7; i++) {
      if (hu1[i] != 0 && hu2[i] != 0) {
        final diff = math.log(hu1[i].abs()) - math.log(hu2[i].abs());
        sum += diff * diff;
      }
    }
    return math.exp(-sum / 7) * 100;
  }
  
  // 4. Мульти-масштабный анализ
  static Future<List<VisualSearchResult>> findSimilarAdvanced(Uint8List queryBytes) async {
    final results = <VisualSearchResult>[];
    
    try {
      final queryImage = img.decodeImage(queryBytes);
      if (queryImage == null) return results;
      
      // Извлекаем признаки запроса
      final queryKeyPoints = extractKeyPoints(queryImage);
      final queryHuMoments = computeHuMoments(queryImage);
      
      final allPdfs = await _getAllPdfs();
      final pdfsToProcess = allPdfs.take(8).toList(); // Больше PDF для лучшего поиска
      
      for (final pdf in pdfsToProcess) {
        try {
          final document = await PdfDocument.openFile(pdf.path);
          final maxPages = math.min(document.pagesCount, 8); // Больше страниц
          
          for (int pageNum = 1; pageNum <= maxPages; pageNum++) {
            try {
              final page = await document.getPage(pageNum);
              final pageImage = await page.render(
                width: 300, // Выше разрешение
                height: 300,
                format: PdfPageImageFormat.png,
              );
              
              if (pageImage != null) {
                final pdfImg = img.decodeImage(pageImage.bytes);
                if (pdfImg != null) {
                  // Извлекаем признаки страницы
                  final pageKeyPoints = extractKeyPoints(pdfImg);
                  final pageHuMoments = computeHuMoments(pdfImg);
                  
                  // Комбинируем все методы
                  final keypointSim = matchKeyPoints(queryKeyPoints, pageKeyPoints);
                  final shapeSim = compareHuMoments(queryHuMoments, pageHuMoments);
                  
                  // Добавляем базовые методы
                  final pixelSim = _comparePixels(queryImage, pdfImg);
                  final edgeSim = _compareEdges(queryImage, pdfImg);
                  
                  // Взвешенная комбинация (больший вес на продвинутые методы)
                  final combinedSim = (keypointSim * 0.4 + 
                                     shapeSim * 0.3 + 
                                     pixelSim * 0.2 + 
                                     edgeSim * 0.1);
                  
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
      print('Error in advanced visual search: $e');
    }
    
    return results.take(30).toList(); // Больше результатов
  }
  
  static double _comparePixels(img.Image img1, img.Image img2) {
    final small1 = img.copyResize(img1, width: 32, height: 32);
    final small2 = img.copyResize(img2, width: 32, height: 32);
    
    double totalDiff = 0;
    for (int y = 0; y < 32; y++) {
      for (int x = 0; x < 32; x++) {
        final p1 = small1.getPixel(x, y);
        final p2 = small2.getPixel(x, y);
        final diff = math.sqrt((p1.r - p2.r) * (p1.r - p2.r) + 
                              (p1.g - p2.g) * (p1.g - p2.g) + 
                              (p1.b - p2.b) * (p1.b - p2.b));
        totalDiff += diff;
      }
    }
    return (441.67 * 1024 - totalDiff) / (441.67 * 1024) * 100;
  }
  
  static double _compareEdges(img.Image img1, img.Image img2) {
    final edges1 = _sobelEdges(img1);
    final edges2 = _sobelEdges(img2);
    return _comparePixels(edges1, edges2);
  }
  
  static img.Image _sobelEdges(img.Image image) {
    final gray = img.grayscale(image);
    final edges = img.Image(width: gray.width, height: gray.height);
    
    for (int y = 1; y < gray.height - 1; y++) {
      for (int x = 1; x < gray.width - 1; x++) {
        final gx = -gray.getPixel(x-1, y-1).r + gray.getPixel(x+1, y-1).r +
                   -2*gray.getPixel(x-1, y).r + 2*gray.getPixel(x+1, y).r +
                   -gray.getPixel(x-1, y+1).r + gray.getPixel(x+1, y+1).r;
        
        final gy = -gray.getPixel(x-1, y-1).r - 2*gray.getPixel(x, y-1).r - gray.getPixel(x+1, y-1).r +
                   gray.getPixel(x-1, y+1).r + 2*gray.getPixel(x, y+1).r + gray.getPixel(x+1, y+1).r;
        
        final magnitude = math.sqrt(gx * gx + gy * gy).toInt().clamp(0, 255);
        edges.setPixel(x, y, img.ColorRgb8(magnitude, magnitude, magnitude));
      }
    }
    return edges;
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

class KeyPoint {
  final int x, y;
  final double response;
  final List<double> descriptor;
  
  KeyPoint(this.x, this.y, this.response, this.descriptor);
}
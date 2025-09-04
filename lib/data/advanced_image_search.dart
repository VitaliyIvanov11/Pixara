import 'dart:typed_data';
import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfx/pdfx.dart';
import 'library_dir.dart';

class AdvancedImageResult {
  final String pdfPath;
  final int page;
  final double similarity;
  final String algorithm;
  final Map<String, dynamic> features;
  
  AdvancedImageResult(this.pdfPath, this.page, this.similarity, this.algorithm, this.features);
}

class AdvancedImageSearch {
  // Извлечение признаков изображения
  static Map<String, dynamic> extractFeatures(Uint8List imageBytes) {
    try {
      final image = img.decodeImage(imageBytes);
      if (image == null) return {};
      
      // Уменьшаем для анализа
      final small = img.copyResize(image, width: 32, height: 32);
      
      // 1. Цветовая гистограмма (RGB)
      final colorHist = List.generate(3, (_) => List<int>.filled(16, 0));
      
      // 2. Градиентная гистограмма (HOG-подобная)
      final gradientHist = List<int>.filled(8, 0);
      
      // 3. Текстурные признаки
      double contrast = 0, energy = 0, homogeneity = 0;
      
      // 4. Геометрические признаки
      final edgePixels = <List<int>>[];
      
      for (int y = 0; y < small.height; y++) {
        for (int x = 0; x < small.width; x++) {
          final pixel = small.getPixel(x, y);
          final r = pixel.r.toInt();
          final g = pixel.g.toInt();
          final b = pixel.b.toInt();
          
          // Цветовая гистограмма
          colorHist[0][(r * 16 / 256).floor().clamp(0, 15)]++;
          colorHist[1][(g * 16 / 256).floor().clamp(0, 15)]++;
          colorHist[2][(b * 16 / 256).floor().clamp(0, 15)]++;
          
          // Градиенты (если не на краю)
          if (x > 0 && x < small.width - 1 && y > 0 && y < small.height - 1) {
            final leftPixel = small.getPixel(x - 1, y);
            final rightPixel = small.getPixel(x + 1, y);
            final topPixel = small.getPixel(x, y - 1);
            final bottomPixel = small.getPixel(x, y + 1);
            
            final gx = (rightPixel.r - leftPixel.r).toDouble();
            final gy = (bottomPixel.r - topPixel.r).toDouble();
            
            if (gx != 0 || gy != 0) {
              final angle = math.atan2(gy, gx);
              final magnitude = math.sqrt(gx * gx + gy * gy);
              
              // Квантуем угол в 8 направлений
              final binIndex = ((angle + math.pi) * 8 / (2 * math.pi)).floor().clamp(0, 7);
              gradientHist[binIndex] += magnitude.round();
              
              // Детекция краев
              if (magnitude > 30) {
                edgePixels.add([x, y]);
              }
            }
          }
          
          // Текстурные признаки (упрощенные)
          final intensity = (r + g + b) / 3;
          energy += intensity * intensity;
        }
      }
      
      // Нормализация
      final totalPixels = small.width * small.height;
      energy /= totalPixels;
      contrast = _calculateContrast(small);
      homogeneity = _calculateHomogeneity(small);
      
      // Геометрические признаки
      final aspectRatio = image.width / image.height;
      final edgeDensity = edgePixels.length / totalPixels;
      
      // Детекция фигур по краям
      final shapeFeatures = _detectShapes(edgePixels, small.width, small.height);
      
      return {
        'color_histogram': colorHist,
        'gradient_histogram': gradientHist,
        'contrast': contrast,
        'energy': energy,
        'homogeneity': homogeneity,
        'aspect_ratio': aspectRatio,
        'edge_density': edgeDensity,
        'shape_features': shapeFeatures,
        'width': image.width,
        'height': image.height,
      };
    } catch (e) {
      return {};
    }
  }
  
  // Вычисление контраста
  static double _calculateContrast(img.Image image) {
    double sum = 0, sumSq = 0;
    int count = 0;
    
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final intensity = (pixel.r + pixel.g + pixel.b) / 3;
        sum += intensity;
        sumSq += intensity * intensity;
        count++;
      }
    }
    
    final mean = sum / count;
    final variance = (sumSq / count) - (mean * mean);
    return math.sqrt(variance);
  }
  
  // Вычисление однородности
  static double _calculateHomogeneity(img.Image image) {
    double homogeneity = 0;
    int count = 0;
    
    for (int y = 0; y < image.height - 1; y++) {
      for (int x = 0; x < image.width - 1; x++) {
        final pixel1 = image.getPixel(x, y);
        final pixel2 = image.getPixel(x + 1, y);
        final pixel3 = image.getPixel(x, y + 1);
        
        final intensity1 = (pixel1.r + pixel1.g + pixel1.b) / 3;
        final intensity2 = (pixel2.r + pixel2.g + pixel2.b) / 3;
        final intensity3 = (pixel3.r + pixel3.g + pixel3.b) / 3;
        
        homogeneity += 1 / (1 + (intensity1 - intensity2).abs());
        homogeneity += 1 / (1 + (intensity1 - intensity3).abs());
        count += 2;
      }
    }
    
    return homogeneity / count;
  }
  
  // Детекция геометрических фигур
  static Map<String, double> _detectShapes(List<List<int>> edgePixels, int width, int height) {
    if (edgePixels.length < 10) return {'circle': 0, 'square': 0, 'triangle': 0};
    
    // Анализ распределения краевых точек
    final centerX = width / 2;
    final centerY = height / 2;
    
    // Вычисляем расстояния от центра
    final distances = edgePixels.map((point) {
      final dx = point[0] - centerX;
      final dy = point[1] - centerY;
      return math.sqrt(dx * dx + dy * dy);
    }).toList();
    
    // Анализ углов
    final angles = edgePixels.map((point) {
      final dx = point[0] - centerX;
      final dy = point[1] - centerY;
      return math.atan2(dy, dx);
    }).toList();
    
    // Детекция круга (равномерные расстояния)
    final avgDistance = distances.reduce((a, b) => a + b) / distances.length;
    final distanceVariance = distances.map((d) => (d - avgDistance) * (d - avgDistance)).reduce((a, b) => a + b) / distances.length;
    final circleScore = 1.0 / (1.0 + distanceVariance / (avgDistance * avgDistance));
    
    // Детекция квадрата (4 угла)
    angles.sort();
    double squareScore = 0;
    if (angles.length > 4) {
      final angleGroups = _groupAngles(angles, 4);
      squareScore = angleGroups.length == 4 ? 0.8 : 0.2;
    }
    
    // Детекция треугольника (3 угла)
    double triangleScore = 0;
    if (angles.length > 3) {
      final angleGroups = _groupAngles(angles, 3);
      triangleScore = angleGroups.length == 3 ? 0.7 : 0.1;
    }
    
    return {
      'circle': circleScore,
      'square': squareScore,
      'triangle': triangleScore,
    };
  }
  
  // Группировка углов
  static List<List<double>> _groupAngles(List<double> angles, int expectedGroups) {
    final groups = <List<double>>[];
    final threshold = 2 * math.pi / expectedGroups * 0.3; // 30% tolerance
    
    for (final angle in angles) {
      bool added = false;
      for (final group in groups) {
        if (group.any((a) => (a - angle).abs() < threshold)) {
          group.add(angle);
          added = true;
          break;
        }
      }
      if (!added) {
        groups.add([angle]);
      }
    }
    
    return groups.where((g) => g.length > 2).toList();
  }
  
  // Сравнение признаков
  static double compareFeatures(Map<String, dynamic> features1, Map<String, dynamic> features2) {
    if (features1.isEmpty || features2.isEmpty) return 0.0;
    
    double totalSimilarity = 0;
    int comparisons = 0;
    
    // Сравнение цветовых гистограмм
    if (features1.containsKey('color_histogram') && features2.containsKey('color_histogram')) {
      final hist1 = features1['color_histogram'] as List<List<int>>;
      final hist2 = features2['color_histogram'] as List<List<int>>;
      
      for (int c = 0; c < 3; c++) {
        totalSimilarity += _compareHistograms(hist1[c], hist2[c]);
        comparisons++;
      }
    }
    
    // Сравнение градиентных гистограмм
    if (features1.containsKey('gradient_histogram') && features2.containsKey('gradient_histogram')) {
      final grad1 = features1['gradient_histogram'] as List<int>;
      final grad2 = features2['gradient_histogram'] as List<int>;
      totalSimilarity += _compareHistograms(grad1, grad2);
      comparisons++;
    }
    
    // Сравнение текстурных признаков
    final textureFeatures = ['contrast', 'energy', 'homogeneity'];
    for (final feature in textureFeatures) {
      if (features1.containsKey(feature) && features2.containsKey(feature)) {
        final val1 = features1[feature] as double;
        final val2 = features2[feature] as double;
        final maxVal = math.max(val1, val2);
        if (maxVal > 0) {
          totalSimilarity += 1.0 - (val1 - val2).abs() / maxVal;
          comparisons++;
        }
      }
    }
    
    // Сравнение геометрических признаков
    if (features1.containsKey('shape_features') && features2.containsKey('shape_features')) {
      final shapes1 = features1['shape_features'] as Map<String, double>;
      final shapes2 = features2['shape_features'] as Map<String, double>;
      
      for (final shape in ['circle', 'square', 'triangle']) {
        if (shapes1.containsKey(shape) && shapes2.containsKey(shape)) {
          final sim = 1.0 - (shapes1[shape]! - shapes2[shape]!).abs();
          totalSimilarity += sim;
          comparisons++;
        }
      }
    }
    
    return comparisons > 0 ? (totalSimilarity / comparisons * 100) : 0.0;
  }
  
  // Сравнение гистограмм
  static double _compareHistograms(List<int> hist1, List<int> hist2) {
    if (hist1.length != hist2.length) return 0.0;
    
    double intersection = 0;
    double union = 0;
    
    for (int i = 0; i < hist1.length; i++) {
      intersection += math.min(hist1[i], hist2[i]);
      union += math.max(hist1[i], hist2[i]);
    }
    
    return union > 0 ? intersection / union : 0.0;
  }
  
  // Продвинутый поиск
  static Future<List<AdvancedImageResult>> advancedSearch(Uint8List queryBytes) async {
    final results = <AdvancedImageResult>[];
    
    try {
      print('Starting advanced image search...');
      final queryFeatures = extractFeatures(queryBytes);
      print('Extracted query features: ${queryFeatures.keys}');
      
      // Получаем все PDF файлы (ограничиваем до 3 для скорости)
      final allPdfs = <File>[];
      final rootPdfs = await LibraryDir.listPdfsInRoot();
      allPdfs.addAll(rootPdfs.take(3));
      
      print('Analyzing ${allPdfs.length} PDF files');
      
      for (final pdf in allPdfs) {
        print('Processing: ${p.basename(pdf.path)}');
        
        try {
          final document = await PdfDocument.openFile(pdf.path);
          final maxPages = math.min(document.pagesCount, 2);
          
          for (int pageNum = 1; pageNum <= maxPages; pageNum++) {
            try {
              final page = await document.getPage(pageNum);
              final pageImage = await page.render(
                width: 150,
                height: 150,
                format: PdfPageImageFormat.png,
              );
              
              if (pageImage != null) {
                final pageFeatures = extractFeatures(pageImage.bytes);
                final similarity = compareFeatures(queryFeatures, pageFeatures);
                
                if (similarity > 20) {
                  results.add(AdvancedImageResult(
                    pdf.path,
                    pageNum,
                    similarity,
                    'Multi-feature analysis',
                    pageFeatures,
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
      print('Found ${results.length} matches');
      
    } catch (e) {
      print('Error in advanced search: $e');
    }
    
    return results.take(10).toList();
  }
}
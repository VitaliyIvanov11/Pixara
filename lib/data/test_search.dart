import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'image_similarity.dart';

class TestSearch {
  static Future<void> testImageSearch(Uint8List queryBytes) async {
    print('=== Тест поиска изображений ===');
    
    // Создаем тестовые изображения разных цветов
    final testImages = <String, Uint8List>{};
    
    // Красное изображение
    final redImage = img.Image(width: 100, height: 100);
    img.fill(redImage, color: img.ColorRgb8(255, 0, 0));
    testImages['red'] = Uint8List.fromList(img.encodePng(redImage));
    
    // Синее изображение
    final blueImage = img.Image(width: 100, height: 100);
    img.fill(blueImage, color: img.ColorRgb8(0, 0, 255));
    testImages['blue'] = Uint8List.fromList(img.encodePng(blueImage));
    
    // Белое изображение
    final whiteImage = img.Image(width: 100, height: 100);
    img.fill(whiteImage, color: img.ColorRgb8(255, 255, 255));
    testImages['white'] = Uint8List.fromList(img.encodePng(whiteImage));
    
    // Черное изображение
    final blackImage = img.Image(width: 100, height: 100);
    img.fill(blackImage, color: img.ColorRgb8(0, 0, 0));
    testImages['black'] = Uint8List.fromList(img.encodePng(blackImage));
    
    // Получаем гистограмму запроса
    final queryHist = ImageSimilarity.getBrightnessHistogram(queryBytes);
    print('Query histogram: $queryHist');
    
    // Сравниваем с тестовыми изображениями
    for (final entry in testImages.entries) {
      final testHist = ImageSimilarity.getBrightnessHistogram(entry.value);
      final similarity = ImageSimilarity.calculateSimilarity(queryHist, testHist);
      print('${entry.key}: similarity = ${similarity.toStringAsFixed(1)}%');
    }
    
    print('=== Конец теста ===');
  }
}
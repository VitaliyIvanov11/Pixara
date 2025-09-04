import 'dart:typed_data';
import 'package:image/image.dart' as img;

class ImageSimilarity {
  // Простой алгоритм сравнения по яркости
  static List<int> getBrightnessHistogram(Uint8List imageBytes) {
    final image = img.decodeImage(imageBytes);
    if (image == null) return List.filled(16, 0);
    
    // Уменьшаем изображение до 8x8 для быстрого сравнения
    final resized = img.copyResize(image, width: 8, height: 8);
    final histogram = List<int>.filled(16, 0);
    
    for (int y = 0; y < 8; y++) {
      for (int x = 0; x < 8; x++) {
        final pixel = resized.getPixel(x, y);
        final brightness = ((pixel.r + pixel.g + pixel.b) / 3).round();
        final bin = (brightness * 16 / 256).floor().clamp(0, 15);
        histogram[bin]++;
      }
    }
    
    return histogram;
  }
  
  // Вычисляем схожесть между двумя гистограммами (0-100%)
  static double calculateSimilarity(List<int> hist1, List<int> hist2) {
    if (hist1.length != hist2.length) return 0.0;
    
    double sum1 = hist1.fold(0, (a, b) => a + b).toDouble();
    double sum2 = hist2.fold(0, (a, b) => a + b).toDouble();
    
    if (sum1 == 0 || sum2 == 0) return 0.0;
    
    double similarity = 0.0;
    for (int i = 0; i < hist1.length; i++) {
      double p1 = hist1[i] / sum1;
      double p2 = hist2[i] / sum2;
      similarity += (p1 < p2 ? p1 : p2);
    }
    
    return similarity * 100;
  }
  
  // Простое сравнение размеров изображения
  static double compareDimensions(int w1, int h1, int w2, int h2) {
    final ratio1 = w1 / h1;
    final ratio2 = w2 / h2;
    final ratioDiff = (ratio1 - ratio2).abs();
    return (1.0 - (ratioDiff / 2.0)).clamp(0.0, 1.0) * 100;
  }
}
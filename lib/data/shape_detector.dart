import 'dart:math' as math;
import 'package:image/image.dart' as img;

class ShapeDetector {
  // Детекция круглых объектов (мячи, монеты и т.д.)
  static double detectCircles(img.Image image) {
    final gray = img.grayscale(image);
    final edges = _cannyEdges(gray);
    
    int circleScore = 0;
    final width = edges.width;
    final height = edges.height;
    
    // Упрощенный Hough Transform для кругов
    for (int r = 10; r < math.min(width, height) ~/ 4; r += 5) {
      for (int cy = r; cy < height - r; cy += 8) {
        for (int cx = r; cx < width - r; cx += 8) {
          int votes = 0;
          
          // Проверяем окружность
          for (double angle = 0; angle < 2 * math.pi; angle += 0.3) {
            final x = (cx + r * math.cos(angle)).round();
            final y = (cy + r * math.sin(angle)).round();
            
            if (x >= 0 && x < width && y >= 0 && y < height) {
              if (edges.getPixel(x, y).r > 128) votes++;
            }
          }
          
          // Если достаточно точек на окружности
          if (votes > 15) {
            circleScore += votes;
          }
        }
      }
    }
    
    return (circleScore / 1000).clamp(0, 100);
  }
  
  // Детекция прямоугольных/квадратных объектов
  static double detectRectangles(img.Image image) {
    final gray = img.grayscale(image);
    final edges = _cannyEdges(gray);
    
    int rectScore = 0;
    
    // Поиск прямоугольных контуров
    final corners = _detectCorners(edges);
    final hLines = _detectHorizontalLines(edges);
    final vLines = _detectVerticalLines(edges);
    
    rectScore = corners + hLines + vLines;
    
    return (rectScore / 150).clamp(0, 100);
  }
  
  // Детекция серых объектов
  static double detectGrayObjects(img.Image image) {
    final gray = img.grayscale(image);
    int grayPixels = 0;
    int totalPixels = 0;
    
    for (int y = 0; y < gray.height; y++) {
      for (int x = 0; x < gray.width; x++) {
        final pixel = gray.getPixel(x, y);
        final brightness = pixel.r;
        
        // Серые тона (не слишком темные и не слишком светлые)
        if (brightness > 60 && brightness < 200) {
          grayPixels++;
        }
        totalPixels++;
      }
    }
    
    return (grayPixels / totalPixels * 100).clamp(0, 100);
  }
  
  static img.Image _cannyEdges(img.Image gray) {
    final edges = img.Image(width: gray.width, height: gray.height);
    
    for (int y = 1; y < gray.height - 1; y++) {
      for (int x = 1; x < gray.width - 1; x++) {
        final gx = -gray.getPixel(x-1, y-1).r + gray.getPixel(x+1, y-1).r +
                   -2*gray.getPixel(x-1, y).r + 2*gray.getPixel(x+1, y).r +
                   -gray.getPixel(x-1, y+1).r + gray.getPixel(x+1, y+1).r;
        
        final gy = -gray.getPixel(x-1, y-1).r - 2*gray.getPixel(x, y-1).r - gray.getPixel(x+1, y-1).r +
                   gray.getPixel(x-1, y+1).r + 2*gray.getPixel(x, y+1).r + gray.getPixel(x+1, y+1).r;
        
        final magnitude = math.sqrt(gx * gx + gy * gy).toInt();
        final threshold = magnitude > 50 ? 255 : 0;
        edges.setPixel(x, y, img.ColorRgb8(threshold, threshold, threshold));
      }
    }
    return edges;
  }
  
  static int _detectHorizontalLines(img.Image edges) {
    int lines = 0;
    for (int y = 0; y < edges.height; y += 4) {
      int consecutive = 0;
      for (int x = 0; x < edges.width; x++) {
        if (edges.getPixel(x, y).r > 128) {
          consecutive++;
        } else {
          if (consecutive > 20) lines++;
          consecutive = 0;
        }
      }
      if (consecutive > 20) lines++;
    }
    return lines;
  }
  
  static int _detectVerticalLines(img.Image edges) {
    int lines = 0;
    for (int x = 0; x < edges.width; x += 4) {
      int consecutive = 0;
      for (int y = 0; y < edges.height; y++) {
        if (edges.getPixel(x, y).r > 128) {
          consecutive++;
        } else {
          if (consecutive > 20) lines++;
          consecutive = 0;
        }
      }
      if (consecutive > 20) lines++;
    }
    return lines;
  }
  
  // Детекция углов для прямоугольников
  static int _detectCorners(img.Image edges) {
    int corners = 0;
    
    for (int y = 2; y < edges.height - 2; y += 4) {
      for (int x = 2; x < edges.width - 2; x += 4) {
        // Проверяем L-образные паттерны (углы)
        final center = edges.getPixel(x, y).r;
        if (center > 128) {
          final top = edges.getPixel(x, y - 1).r;
          final bottom = edges.getPixel(x, y + 1).r;
          final left = edges.getPixel(x - 1, y).r;
          final right = edges.getPixel(x + 1, y).r;
          
          // Угловые паттерны
          if ((top > 128 && right > 128) || 
              (top > 128 && left > 128) ||
              (bottom > 128 && right > 128) ||
              (bottom > 128 && left > 128)) {
            corners++;
          }
        }
      }
    }
    
    return corners;
  }
}
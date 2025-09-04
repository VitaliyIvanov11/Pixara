import 'dart:typed_data';

/// Simple average hash (aHash) over a downscaled 8x8 grayscale image.
/// Expects RGBA bytes.
String aHashFromRgba(Uint8List rgba, int width, int height) {
  print('aHashFromRgba: Processing ${width}x$height image, ${rgba.length} bytes');
  // Downscale to 8x8 by nearest-neighbor sampling
  const w = 8, h = 8;
  final gray = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    final sy = ((y + 0.5) * height / h).floor().clamp(0, height - 1);
    for (var x = 0; x < w; x++) {
      final sx = ((x + 0.5) * width / w).floor().clamp(0, width - 1);
      final idx = (sy * width + sx) * 4;
      final r = rgba[idx];
      final g = rgba[idx + 1];
      final b = rgba[idx + 2];
      gray[y * w + x] = ((r * 30 + g * 59 + b * 11) ~/ 100);
    }
  }
  // Average brightness
  var sum = 0;
  for (final v in gray) {
    sum += v;
  }
  final avg = sum / gray.length;
  print('aHashFromRgba: Average brightness: $avg');
  // Build 64-bit bitset, 1 if pixel >= avg
  BigInt bits = BigInt.zero;
  for (var i = 0; i < 64; i++) {
    if (gray[i] >= avg) {
      bits |= (BigInt.one << i);
    }
  }
  // Return hex string
  final hex = bits.toUnsigned(64).toRadixString(16).padLeft(16, '0');
  print('aHashFromRgba: Generated hash: $hex');
  return hex;
}

/// Hamming distance between two 64-bit hex hashes
int hammingDistance(String a, String b) {
  final x = BigInt.parse(a, radix: 16) ^ BigInt.parse(b, radix: 16);
  var v = x.toUnsigned(64);
  var count = 0;
  while (v != BigInt.zero) {
    v &= (v - BigInt.one);
    count++;
  }
  return count;
}

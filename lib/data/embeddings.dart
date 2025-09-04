import 'dart:typed_data';

/// Placeholder for future TFLite embeddings.
/// Returns null to signal that ML model is not available yet.
Future<List<double>?> tryComputeEmbeddingFromRgba(
  Uint8List rgba,
  int width,
  int height,
) async {
  // TODO: Integrate tflite_flutter and load model from
  // LibraryDir/.pixara/model.tflite; then resize to 224x224 and run.
  return null;
}


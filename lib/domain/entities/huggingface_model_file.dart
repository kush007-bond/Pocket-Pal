import 'package:equatable/equatable.dart';

/// Domain entity representing a GGUF file from HuggingFace.
class HuggingFaceModelFile extends Equatable {
  const HuggingFaceModelFile({
    required this.filename,
    required this.sizeBytes,
    required this.downloadUrl,
    this.quantization,
  });

  /// Filename (e.g., "llama-2-7b.Q4_K_M.gguf").
  final String filename;

  /// File size in bytes.
  final int sizeBytes;

  /// Direct download URL.
  final String downloadUrl;

  /// Quantization level (e.g., "Q4_K_M").
  final String? quantization;

  /// Get formatted file size.
  String get sizeFormatted {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    if (sizeBytes < 1024 * 1024 * 1024) {
      return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(sizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  /// Estimate parameters in billions from file size.
  double get estimatedParams {
    // Rough estimate based on quantization
    final bytesPerParam = switch (quantization?.toUpperCase()) {
      String q when q.startsWith('Q2') => 0.25,
      String q when q.startsWith('Q3') => 0.375,
      String q when q.startsWith('Q4') => 0.5,
      String q when q.startsWith('Q5') => 0.625,
      String q when q.startsWith('Q6') => 0.75,
      String q when q.startsWith('Q8') => 1.0,
      String q when q.startsWith('F16') => 2.0,
      _ => 0.5, // Default to Q4 estimate
    };
    return sizeBytes / (1e9 * bytesPerParam);
  }

  /// Estimate required RAM in MB (approx 1.2x file size).
  int get estimatedRamMb => (sizeBytes * 1.2 / (1024 * 1024)).ceil();

  /// Get formatted RAM requirement.
  String get ramFormatted {
    final ramMb = estimatedRamMb;
    if (ramMb >= 1024) {
      return '${(ramMb / 1024).toStringAsFixed(1)} GB';
    }
    return '$ramMb MB';
  }

  /// Get formatted parameter count.
  String get paramsFormatted {
    final params = estimatedParams;
    if (params >= 1) {
      return '${params.toStringAsFixed(1)}B';
    }
    return '${(params * 1000).toStringAsFixed(0)}M';
  }

  /// Get quantization display name.
  String get quantizationDisplay => quantization ?? 'Unknown';

  @override
  List<Object?> get props => [filename, sizeBytes, downloadUrl, quantization];
}

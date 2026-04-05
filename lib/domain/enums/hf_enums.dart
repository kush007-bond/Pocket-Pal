import 'package:flutter/material.dart';

/// Task/pipeline types for HuggingFace models.
enum HFModelTask {
  textGeneration('text-generation', 'Text Generation', Icons.text_fields),
  imageToText('image-to-text', 'Vision', Icons.visibility),
  textToImage('text-to-image', 'Image Gen', Icons.image),
  questionAnswering('question-answering', 'Q&A', Icons.help_outline),
  translation('translation', 'Translation', Icons.translate),
  summarization('summarization', 'Summary', Icons.summarize),
  conversational('conversational', 'Chat', Icons.chat_bubble_outline);

  const HFModelTask(this.apiValue, this.displayName, this.icon);

  /// Value used in HuggingFace API.
  final String apiValue;

  /// Human-readable display name.
  final String displayName;

  /// Icon for UI display.
  final IconData icon;

  /// Get task from API value.
  static HFModelTask? fromApiValue(String? value) {
    if (value == null) return null;
    return HFModelTask.values.cast<HFModelTask?>().firstWhere(
      (t) => t?.apiValue == value,
      orElse: () => null,
    );
  }
}

/// Sort order for HuggingFace model search.
enum HFSortOrder {
  trending('trendingScore', 'Trending'),
  downloads('downloads', 'Most Downloads'),
  likes('likes', 'Most Liked'),
  recent('lastModified', 'Recently Updated');

  const HFSortOrder(this.apiValue, this.displayName);

  /// Value used in HuggingFace API.
  final String apiValue;

  /// Human-readable display name.
  final String displayName;
}

/// Quantization levels for GGUF models.
enum GGUFQuantization {
  q2('Q2', 2, 'Smallest, lowest quality'),
  q3('Q3', 3, 'Very small, reduced quality'),
  q4('Q4', 4, 'Balanced size and quality'),
  q5('Q5', 5, 'Good quality, moderate size'),
  q6('Q6', 6, 'High quality, larger size'),
  q8('Q8', 8, 'Near full quality'),
  f16('F16', 16, 'Full precision');

  const GGUFQuantization(this.prefix, this.bits, this.description);

  /// Prefix in filename (e.g., "Q4").
  final String prefix;

  /// Bits per weight.
  final int bits;

  /// Description for UI.
  final String description;

  /// Get quantization from filename.
  static GGUFQuantization? fromFilename(String filename) {
    final upper = filename.toUpperCase();
    for (final q in GGUFQuantization.values) {
      if (upper.contains('.${q.prefix}_') || upper.contains('-${q.prefix}_')) {
        return q;
      }
    }
    return null;
  }

  /// Estimate bytes per parameter.
  double get bytesPerParam => bits / 8;
}

/// Model type enumeration.
///
/// Categorizes AI models by their primary function.
enum ModelType {
  /// Large Language Model for text generation
  llm,

  /// Vision model for image understanding
  vision,

  /// Multimodal model supporting both text and vision
  multimodal,

  /// Embedding model for vector representations
  embedding,
}

/// Extension methods for [ModelType].
extension ModelTypeExtension on ModelType {
  /// Display name for the model type.
  String get displayName {
    switch (this) {
      case ModelType.llm:
        return 'Language Model';
      case ModelType.vision:
        return 'Vision Model';
      case ModelType.multimodal:
        return 'Multimodal';
      case ModelType.embedding:
        return 'Embedding';
    }
  }

  /// Icon name for the model type.
  String get iconName {
    switch (this) {
      case ModelType.llm:
        return 'text_fields';
      case ModelType.vision:
        return 'visibility';
      case ModelType.multimodal:
        return 'auto_awesome';
      case ModelType.embedding:
        return 'hub';
    }
  }
}

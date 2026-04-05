/// Curated list of recommended GGUF models from HuggingFace.
///
/// These are hand-picked models that work well on mobile devices.
/// Each entry includes the HuggingFace model ID and recommended file.
class CuratedModel {
  const CuratedModel({
    required this.modelId,
    required this.name,
    required this.description,
    required this.parameterCount,
    required this.recommendedFile,
    required this.category,
  });

  /// HuggingFace model ID (e.g., "Qwen/Qwen2.5-0.5B-Instruct-GGUF")
  final String modelId;

  /// Display name
  final String name;

  /// Short description
  final String description;

  /// Parameter count for display (e.g., "0.5B", "1B", "3B")
  final String parameterCount;

  /// Recommended GGUF filename to download
  final String recommendedFile;

  /// Model category
  final CuratedModelCategory category;
}

/// Categories for curated models.
enum CuratedModelCategory {
  tiny('Tiny', 'Under 1GB, fast inference'),
  small('Small', '1-3GB, good balance'),
  medium('Medium', '3-5GB, higher quality'),
  vision('Vision', 'Image understanding');

  const CuratedModelCategory(this.displayName, this.description);

  final String displayName;
  final String description;
}

/// Hand-picked models optimized for mobile/on-device use.
const List<CuratedModel> curatedModels = [
  // Tiny models (< 1GB)
  CuratedModel(
    modelId: 'Qwen/Qwen2.5-0.5B-Instruct-GGUF',
    name: 'Qwen2.5 0.5B',
    description: 'Tiny but capable multilingual chat model',
    parameterCount: '0.5B',
    recommendedFile: 'qwen2.5-0.5b-instruct-q4_k_m.gguf',
    category: CuratedModelCategory.tiny,
  ),
  CuratedModel(
    modelId: 'HuggingFaceTB/SmolLM2-360M-Instruct-GGUF',
    name: 'SmolLM2 360M',
    description: 'Ultra-compact model for basic tasks',
    parameterCount: '360M',
    recommendedFile: 'smollm2-360m-instruct-q8_0.gguf',
    category: CuratedModelCategory.tiny,
  ),

  // Small models (1-3GB)
  CuratedModel(
    modelId: 'Qwen/Qwen2.5-1.5B-Instruct-GGUF',
    name: 'Qwen2.5 1.5B',
    description: 'Great balance of speed and capability',
    parameterCount: '1.5B',
    recommendedFile: 'qwen2.5-1.5b-instruct-q4_k_m.gguf',
    category: CuratedModelCategory.small,
  ),
  CuratedModel(
    modelId: 'microsoft/Phi-3-mini-4k-instruct-gguf',
    name: 'Phi-3 Mini 4K',
    description: 'Microsoft reasoning model, great for coding',
    parameterCount: '3.8B',
    recommendedFile: 'Phi-3-mini-4k-instruct-q4.gguf',
    category: CuratedModelCategory.small,
  ),
  CuratedModel(
    modelId: 'google/gemma-2-2b-it-GGUF',
    name: 'Gemma 2 2B',
    description: 'Google lightweight model, good all-rounder',
    parameterCount: '2B',
    recommendedFile: 'gemma-2-2b-it-Q4_K_M.gguf',
    category: CuratedModelCategory.small,
  ),
  CuratedModel(
    modelId: 'HuggingFaceTB/SmolLM2-1.7B-Instruct-GGUF',
    name: 'SmolLM2 1.7B',
    description: 'Optimized for on-device inference',
    parameterCount: '1.7B',
    recommendedFile: 'smollm2-1.7b-instruct-q4_k_m.gguf',
    category: CuratedModelCategory.small,
  ),

  // Medium models (3-5GB)
  CuratedModel(
    modelId: 'Qwen/Qwen2.5-3B-Instruct-GGUF',
    name: 'Qwen2.5 3B',
    description: 'Powerful multilingual with strong coding',
    parameterCount: '3B',
    recommendedFile: 'qwen2.5-3b-instruct-q4_k_m.gguf',
    category: CuratedModelCategory.medium,
  ),
  CuratedModel(
    modelId: 'meta-llama/Llama-3.2-3B-Instruct-GGUF',
    name: 'Llama 3.2 3B',
    description: 'Meta latest, excellent instruction following',
    parameterCount: '3B',
    recommendedFile: 'Llama-3.2-3B-Instruct-Q4_K_M.gguf',
    category: CuratedModelCategory.medium,
  ),

  // Vision models
  CuratedModel(
    modelId: 'xtuner/llava-phi-3-mini-gguf',
    name: 'LLaVA Phi-3 Mini',
    description: 'Vision + language, understands images',
    parameterCount: '3.8B',
    recommendedFile: 'llava-phi-3-mini-Q4_K_M.gguf',
    category: CuratedModelCategory.vision,
  ),
];

/// Get curated models by category.
List<CuratedModel> getCuratedByCategory(CuratedModelCategory category) {
  return curatedModels.where((m) => m.category == category).toList();
}

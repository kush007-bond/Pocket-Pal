# Hugging Face Integration Plan for Pocket Pal

## Overview

Integrate Hugging Face model discovery and downloading into Pocket Pal with a custom UI interface that matches the app's design system while leveraging HF's extensive model catalog.

## Confirmed Design Decisions

| Decision | Choice |
|----------|--------|
| **Navigation** | Tab in Model Hub - Add "Browse HF" tab alongside "Downloaded" and "Available" |
| **Model Filter** | GGUF Only - Only show models with downloadable .gguf files |
| **Safety Level** | Warn but Allow - Show warning dialog but let user proceed |

## Architecture Approach

```
┌─────────────────────────────────────────────────────────────┐
│                    Presentation Layer                        │
│  HuggingFaceBrowserPage → HFModelCard → HFModelDetailSheet  │
├─────────────────────────────────────────────────────────────┤
│                    Application Layer                         │
│  huggingFaceProvider → HuggingFaceNotifier → HFBrowseState  │
├─────────────────────────────────────────────────────────────┤
│                      Domain Layer                            │
│  HuggingFaceModel entity → HuggingFaceRepository interface  │
├─────────────────────────────────────────────────────────────┤
│                   Infrastructure Layer                       │
│  HuggingFaceRemoteDataSource (HF API) → HuggingFaceRepoImpl │
└─────────────────────────────────────────────────────────────┘
```

---

## Phase 1: Data Layer (Infrastructure)

### 1.1 Create HuggingFace DTOs

**File:** `lib/infrastructure/dtos/huggingface/hf_model_dto.dart`

```dart
class HFModelDto {
  final String modelId;        // e.g., "TheBloke/Llama-2-7B-GGUF"
  final String author;         // e.g., "TheBloke"
  final String? description;
  final int downloads;
  final int likes;
  final List<String> tags;     // ["gguf", "llama", "text-generation"]
  final String? pipeline_tag;  // "text-generation"
  final DateTime lastModified;
  final List<HFSiblingDto> siblings;  // Files in repo

  // Convert to domain entity
  AIModel? toAIModel(HFModelFileDto selectedFile);
}
```

**File:** `lib/infrastructure/dtos/huggingface/hf_model_file_dto.dart`

```dart
class HFModelFileDto {
  final String filename;       // "llama-2-7b.Q4_K_M.gguf"
  final int? size;            // File size in bytes
  final String? quantization; // Extracted: "Q4_K_M"

  String get downloadUrl =>
    'https://huggingface.co/$modelId/resolve/main/$filename';
}
```

### 1.2 Create HuggingFace Remote Data Source

**File:** `lib/infrastructure/data_sources/remote/huggingface_remote_data_source.dart`

```dart
abstract class HuggingFaceRemoteDataSource {
  /// Search models with filters
  Future<List<HFModelDto>> searchModels({
    String? query,
    String? author,
    String? task,        // text-generation, image-to-text
    String? sort,        // downloads, likes, trendingScore
    int limit = 20,
  });

  /// Get detailed model info including files
  Future<HFModelDto> getModelDetails(String modelId);

  /// Get list of GGUF files for a model
  Future<List<HFModelFileDto>> getModelFiles(String modelId);

  /// Stream download a specific file
  Stream<double> downloadFile({
    required String modelId,
    required String filename,
    required String savePath,
    CancelToken? cancelToken,
  });
}
```

**Implementation:** `lib/infrastructure/data_sources/remote/huggingface_remote_data_source_impl.dart`

- Uses Dio for HTTP requests
- Base URL: `https://huggingface.co/api`
- Endpoints:
  - Search: `GET /models?search={query}&filter={task}&sort={sort}&limit={limit}`
  - Details: `GET /models/{modelId}`
  - Files: `GET /models/{modelId}/tree/main` (filter for .gguf)
  - Download: `GET /{modelId}/resolve/main/{filename}`

### 1.3 Create HuggingFace Repository

**File:** `lib/domain/repositories/huggingface_repository.dart` (interface)

```dart
abstract class HuggingFaceRepository {
  Future<List<HuggingFaceModel>> searchModels({
    String? query,
    HFModelTask? task,
    HFSortOrder? sort,
    int limit = 20,
  });

  Future<HuggingFaceModel> getModelDetails(String modelId);

  Future<List<HuggingFaceModelFile>> getGGUFFiles(String modelId);

  Stream<double> downloadModel({
    required String modelId,
    required String filename,
    required String savePath,
  });
}
```

**File:** `lib/infrastructure/repositories/huggingface_repository_impl.dart`

---

## Phase 2: Domain Layer

### 2.1 Create HuggingFace Entities

**File:** `lib/domain/entities/huggingface_model.dart`

```dart
class HuggingFaceModel extends Equatable {
  final String modelId;
  final String author;
  final String name;
  final String? description;
  final int downloads;
  final int likes;
  final List<String> tags;
  final HFModelTask? task;
  final DateTime lastModified;
  final List<HuggingFaceModelFile> ggufFiles;

  // Computed properties
  bool get hasGGUF => ggufFiles.isNotEmpty;
  HuggingFaceModelFile? get recommendedFile; // Smallest Q4 variant
  String get authorDisplay => author;
  String get downloadsFormatted; // "1.2M"
  String get likesFormatted;     // "5.4K"
}
```

**File:** `lib/domain/entities/huggingface_model_file.dart`

```dart
class HuggingFaceModelFile extends Equatable {
  final String filename;
  final int sizeBytes;
  final String? quantization;  // Q4_K_M, Q5_K_S, etc.
  final String downloadUrl;

  // Computed
  String get sizeFormatted;    // "4.2 GB"
  double get estimatedParams;  // Estimate from file size
  int get estimatedRamMb;      // sizeBytes * 1.2
}
```

### 2.2 Create Enums

**File:** `lib/domain/enums/hf_enums.dart`

```dart
enum HFModelTask {
  textGeneration('text-generation', 'Text Generation', Icons.text_fields),
  imageToText('image-to-text', 'Vision', Icons.visibility),
  textToImage('text-to-image', 'Image Gen', Icons.image),
  questionAnswering('question-answering', 'Q&A', Icons.help),
  translation('translation', 'Translation', Icons.translate),
  summarization('summarization', 'Summary', Icons.summarize);

  final String apiValue;
  final String displayName;
  final IconData icon;
}

enum HFSortOrder {
  trending('trendingScore', 'Trending'),
  downloads('downloads', 'Most Downloads'),
  likes('likes', 'Most Liked'),
  recent('lastModified', 'Recently Updated');

  final String apiValue;
  final String displayName;
}
```

### 2.3 Create Use Cases

**File:** `lib/domain/use_cases/huggingface/search_hf_models.dart`

```dart
class SearchHFModelsUseCase {
  Future<List<HuggingFaceModel>> call({
    String? query,
    HFModelTask? task,
    HFSortOrder sort = HFSortOrder.trending,
    int limit = 20,
  });
}
```

**File:** `lib/domain/use_cases/huggingface/get_hf_model_files.dart`

```dart
class GetHFModelFilesUseCase {
  Future<List<HuggingFaceModelFile>> call(String modelId);
}
```

**File:** `lib/domain/use_cases/huggingface/download_hf_model.dart`

```dart
class DownloadHFModelUseCase {
  /// Downloads HF model, converts to AIModel, saves locally
  Stream<double> call({
    required HuggingFaceModel model,
    required HuggingFaceModelFile file,
  });
}
```

**File:** `lib/domain/use_cases/huggingface/check_hf_model_compatibility.dart`

```dart
class CheckHFModelCompatibilityUseCase {
  /// Check if HF model file is compatible with device
  Future<CompatibilityResult> call({
    required HuggingFaceModelFile file,
    required DeviceProfile device,
  });
}
```

---

## Phase 3: Application Layer (Riverpod)

### 3.1 Create State Classes

**File:** `lib/application/state/huggingface_state.dart`

```dart
class HuggingFaceState {
  final List<HuggingFaceModel> models;
  final bool isLoading;
  final String? error;
  final String? searchQuery;
  final HFModelTask? selectedTask;
  final HFSortOrder sortOrder;
  final HuggingFaceModel? selectedModel;
  final List<HuggingFaceModelFile>? selectedModelFiles;
  final Map<String, double> downloadProgress;

  HuggingFaceState copyWith({...});

  static HuggingFaceState get initial => HuggingFaceState(
    models: [],
    isLoading: false,
    sortOrder: HFSortOrder.trending,
    downloadProgress: {},
  );
}
```

### 3.2 Create Providers

**File:** `lib/application/providers/huggingface_providers.dart`

```dart
// Data source provider
final huggingFaceRemoteDataSourceProvider = Provider<HuggingFaceRemoteDataSource>((ref) {
  return HuggingFaceRemoteDataSourceImpl();
});

// Repository provider
final huggingFaceRepositoryProvider = Provider<HuggingFaceRepository>((ref) {
  return HuggingFaceRepositoryImpl(
    remoteDataSource: ref.watch(huggingFaceRemoteDataSourceProvider),
  );
});

// Main state provider
final huggingFaceStateProvider = StateNotifierProvider<HuggingFaceNotifier, HuggingFaceState>((ref) {
  return HuggingFaceNotifier(
    repository: ref.watch(huggingFaceRepositoryProvider),
    modelRepository: ref.watch(modelRepositoryProvider),
    deviceRepository: ref.watch(deviceRepositoryProvider),
  );
});

// Trending models (initial load)
final trendingHFModelsProvider = FutureProvider<List<HuggingFaceModel>>((ref) async {
  final repository = ref.watch(huggingFaceRepositoryProvider);
  return repository.searchModels(
    sort: HFSortOrder.trending,
    limit: 20,
  );
});
```

### 3.3 Create State Notifier

**File:** `lib/application/notifiers/huggingface_notifier.dart`

```dart
class HuggingFaceNotifier extends StateNotifier<HuggingFaceState> {
  HuggingFaceNotifier({...}) : super(HuggingFaceState.initial);

  Future<void> searchModels({String? query, HFModelTask? task});
  Future<void> loadTrending();
  void setFilter(HFModelTask? task);
  void setSortOrder(HFSortOrder order);
  Future<void> selectModel(HuggingFaceModel model);
  Future<void> loadModelFiles(String modelId);
  Future<CompatibilityResult> checkCompatibility(HuggingFaceModelFile file);
  Future<void> downloadModel(HuggingFaceModel model, HuggingFaceModelFile file);
  void clearSelection();
  void clearError();
}
```

---

## Phase 4: Presentation Layer (UI)

### 4.1 Main Browser Page

**File:** `lib/presentation/pages/huggingface/huggingface_browser_page.dart`

```dart
class HuggingFaceBrowserPage extends ConsumerWidget {
  // AppBar with search icon and title "Model Hub"
  // Search bar (expandable)
  // Filter chips row: [All] [Text Gen] [Vision] [Q&A] ...
  // Sort dropdown: Trending | Downloads | Likes | Recent
  // Model list with HFModelCard widgets
  // Pull-to-refresh
  // Loading/error states
}
```

### 4.2 Model Card Widget

**File:** `lib/presentation/widgets/huggingface/hf_model_card.dart`

```dart
class HFModelCard extends StatelessWidget {
  final HuggingFaceModel model;
  final VoidCallback onTap;

  // Layout:
  // ┌─────────────────────────────────────┐
  // │ [Icon] Model Name           [Task]  │
  // │        by AuthorName                │
  // │                                     │
  // │ Description text (2 lines max)...   │
  // │                                     │
  // │ ↓ 1.2M  ♥ 5.4K    [GGUF] [Q4]      │
  // └─────────────────────────────────────┘
}
```

### 4.3 Model Detail Sheet

**File:** `lib/presentation/widgets/huggingface/hf_model_detail_sheet.dart`

```dart
class HFModelDetailSheet extends ConsumerWidget {
  final HuggingFaceModel model;

  // Sections:
  // 1. Header: Name, author, stats
  // 2. Description (expandable)
  // 3. Tags list
  // 4. GGUF Files list with:
  //    - File name
  //    - Size
  //    - Quantization
  //    - Compatibility indicator (green/yellow/red)
  //    - Download button
  // 5. Device compatibility warning (if needed)
}
```

### 4.4 File Selection Widget

**File:** `lib/presentation/widgets/huggingface/hf_file_list_item.dart`

```dart
class HFFileListItem extends ConsumerWidget {
  final HuggingFaceModelFile file;
  final CompatibilityResult compatibility;
  final VoidCallback onDownload;

  // Layout:
  // ┌─────────────────────────────────────┐
  // │ filename.Q4_K_M.gguf               │
  // │ 4.2 GB • ~8GB RAM needed           │
  // │ [Compatible ✓]      [Download ↓]   │
  // └─────────────────────────────────────┘
}
```

### 4.5 Compatibility Warning Dialog

**File:** `lib/presentation/widgets/huggingface/hf_compatibility_dialog.dart`

```dart
class HFCompatibilityDialog extends StatelessWidget {
  final CompatibilityResult result;
  final VoidCallback onProceed;
  final VoidCallback onCancel;

  // Shows warnings about:
  // - RAM requirements vs available
  // - Storage requirements
  // - Device tier recommendations
  // - Performance expectations
}
```

### 4.6 Integration with Existing Model Hub

**File:** `lib/presentation/pages/model_hub/model_hub_page.dart` (modify)

Add "Browse HF" tab alongside existing "Downloaded" and "Available" tabs.

---

## Phase 5: Safety & Validation

### 5.1 GGUF File Detection

Filter HF model files to only show `.gguf` extensions:

```dart
List<HFModelFileDto> getGGUFFiles(List<HFSiblingDto> siblings) {
  return siblings
    .where((s) => s.filename.endsWith('.gguf'))
    .map((s) => HFModelFileDto.fromSibling(s))
    .toList();
}
```

### 5.2 Quantization Parsing

Extract quantization from filename:

```dart
String? parseQuantization(String filename) {
  // Pattern: model-name.Q4_K_M.gguf
  final regex = RegExp(r'\.(Q\d+_[KS]_?[MLSK]?)\.gguf', caseSensitive: false);
  final match = regex.firstMatch(filename);
  return match?.group(1)?.toUpperCase();
}
```

### 5.3 Parameter Estimation

Estimate parameters from file size:

```dart
double estimateParams(int fileSizeBytes, String? quantization) {
  // Rough estimates based on quantization
  final bytesPerParam = switch (quantization) {
    'Q4_K_M' => 0.5,
    'Q5_K_S' => 0.625,
    'Q8_0' => 1.0,
    _ => 0.5, // Default to Q4
  };
  return (fileSizeBytes / 1e9) / bytesPerParam; // Billions
}
```

### 5.4 Compatibility Check Flow

```
User selects file
       ↓
Check file size vs available storage
       ↓
Estimate RAM requirement (size * 1.2)
       ↓
Compare to device tier limits
       ↓
┌─────────────────────────────────────┐
│ Compatible     → Show green badge   │
│ Warning        → Show yellow + tips │
│ Incompatible   → Show red + warning │
└─────────────────────────────────────┘
       ↓
If Warning/Incompatible → Show dialog
       ↓
User can proceed anyway (Warn but Allow)
```

---

## File Structure Summary

### New Files to Create

```
lib/
├── domain/
│   ├── entities/
│   │   ├── huggingface_model.dart
│   │   └── huggingface_model_file.dart
│   ├── enums/
│   │   └── hf_enums.dart  (HFModelTask, HFSortOrder)
│   ├── repositories/
│   │   └── huggingface_repository.dart
│   └── use_cases/
│       └── huggingface/
│           ├── search_hf_models.dart
│           ├── get_hf_model_files.dart
│           ├── download_hf_model.dart
│           └── check_hf_model_compatibility.dart
├── infrastructure/
│   ├── dtos/
│   │   └── huggingface/
│   │       ├── hf_model_dto.dart
│   │       └── hf_model_file_dto.dart
│   ├── data_sources/
│   │   └── remote/
│   │       ├── huggingface_remote_data_source.dart
│   │       └── huggingface_remote_data_source_impl.dart
│   └── repositories/
│       └── huggingface_repository_impl.dart
├── application/
│   ├── state/
│   │   └── huggingface_state.dart
│   ├── notifiers/
│   │   └── huggingface_notifier.dart
│   └── providers/
│       └── huggingface_providers.dart
└── presentation/
    ├── pages/
    │   └── huggingface/
    │       └── huggingface_browser_page.dart
    └── widgets/
        └── huggingface/
            ├── hf_model_card.dart
            ├── hf_model_detail_sheet.dart
            ├── hf_file_list_item.dart
            ├── hf_search_bar.dart
            ├── hf_filter_chips.dart
            └── hf_compatibility_dialog.dart
```

### Files to Modify

```
lib/
├── presentation/
│   └── pages/
│       └── model_hub/
│           └── model_hub_page.dart  (Add HF browser tab)
├── presentation/
│   └── router/
│       └── routes.dart  (Add HF browser route if needed)
└── core/
    └── constants/
        └── api_endpoints.dart  (Add HF endpoints)
```

---

## Implementation Order

### Phase 1: DTOs & Data Source (Infrastructure)
1. Create `hf_model_dto.dart`
2. Create `hf_model_file_dto.dart`
3. Create `huggingface_remote_data_source.dart` (interface)
4. Create `huggingface_remote_data_source_impl.dart`
5. Test API calls manually

### Phase 2: Domain Entities & Repository
1. Create `huggingface_model.dart`
2. Create `huggingface_model_file.dart`
3. Create `hf_enums.dart`
4. Create `huggingface_repository.dart` (interface)
5. Create `huggingface_repository_impl.dart`

### Phase 3: Use Cases
1. Create `search_hf_models.dart`
2. Create `get_hf_model_files.dart`
3. Create `download_hf_model.dart`
4. Create `check_hf_model_compatibility.dart`

### Phase 4: State Management
1. Create `huggingface_state.dart`
2. Create `huggingface_notifier.dart`
3. Create `huggingface_providers.dart`

### Phase 5: UI Components
1. Create `hf_model_card.dart`
2. Create `hf_filter_chips.dart`
3. Create `hf_search_bar.dart`
4. Create `hf_file_list_item.dart`
5. Create `hf_model_detail_sheet.dart`
6. Create `hf_compatibility_dialog.dart`
7. Create `huggingface_browser_page.dart`

### Phase 6: Integration
1. Modify `model_hub_page.dart` to add HF tab
2. Update routes if needed
3. Test full flow

---

## Verification Plan

### Manual Testing Checklist
- [ ] Launch app and navigate to Model Hub
- [ ] Verify "Browse HF" tab is visible
- [ ] Verify trending models load on tab selection
- [ ] Search for "llama gguf" - verify results appear
- [ ] Filter by "text-generation" task
- [ ] Sort by "downloads" - verify order changes
- [ ] Tap model card - verify detail sheet opens
- [ ] Verify GGUF files are listed with sizes
- [ ] Check compatibility indicators match device tier
- [ ] Select incompatible file - verify warning dialog
- [ ] Proceed past warning - verify download starts
- [ ] Verify download progress shows
- [ ] Verify downloaded model appears in "Downloaded" tab

### Unit Tests
- `huggingface_remote_data_source_test.dart`
- `huggingface_repository_test.dart`
- `search_hf_models_usecase_test.dart`
- `check_hf_model_compatibility_test.dart`

### Widget Tests
- `hf_model_card_test.dart`
- `hf_model_detail_sheet_test.dart`
- `huggingface_browser_page_test.dart`

---

## API Endpoints Reference

### Hugging Face API

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `https://huggingface.co/api/models` | GET | Search models |
| `https://huggingface.co/api/models/{id}` | GET | Model details |
| `https://huggingface.co/api/models/{id}/tree/main` | GET | List files |
| `https://huggingface.co/{id}/resolve/main/{file}` | GET | Download file |

### Query Parameters for Search

| Parameter | Type | Description |
|-----------|------|-------------|
| `search` | string | Search query |
| `filter` | string | Task filter (text-generation, image-to-text, etc.) |
| `sort` | string | Sort order (downloads, likes, trendingScore, lastModified) |
| `limit` | int | Max results (default 20, max 100) |
| `author` | string | Filter by author/organization |

### Response Format (Search)

```json
[
  {
    "modelId": "TheBloke/Llama-2-7B-GGUF",
    "author": "TheBloke",
    "downloads": 1234567,
    "likes": 5432,
    "tags": ["gguf", "llama", "text-generation"],
    "pipeline_tag": "text-generation",
    "lastModified": "2024-01-15T10:30:00Z",
    "siblings": [
      {"rfilename": "llama-2-7b.Q4_K_M.gguf"},
      {"rfilename": "llama-2-7b.Q5_K_S.gguf"}
    ]
  }
]
```

---

## Notes

- Only GGUF files are shown to ensure compatibility with local inference
- File sizes are fetched from the tree API to show before download
- Quantization is parsed from filename patterns
- RAM requirements are estimated as 1.2x file size
- Warning dialogs inform users but don't block downloads
- Downloaded models are converted to AIModel entities for consistency

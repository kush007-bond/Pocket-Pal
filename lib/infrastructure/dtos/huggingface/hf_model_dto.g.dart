// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hf_model_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HFModelDto _$HFModelDtoFromJson(Map<String, dynamic> json) => HFModelDto(
  modelId: json['modelId'] as String,
  author: json['author'] as String?,
  description: json['description'] as String?,
  downloads: (json['downloads'] as num?)?.toInt() ?? 0,
  likes: (json['likes'] as num?)?.toInt() ?? 0,
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  pipelineTag: json['pipeline_tag'] as String?,
  lastModified: json['lastModified'] == null
      ? null
      : DateTime.parse(json['lastModified'] as String),
  siblings:
      (json['siblings'] as List<dynamic>?)
          ?.map((e) => HFSiblingDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  cardData: json['cardData'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$HFModelDtoToJson(HFModelDto instance) =>
    <String, dynamic>{
      'modelId': instance.modelId,
      'author': instance.author,
      'description': instance.description,
      'downloads': instance.downloads,
      'likes': instance.likes,
      'tags': instance.tags,
      'pipeline_tag': instance.pipelineTag,
      'lastModified': instance.lastModified?.toIso8601String(),
      'siblings': instance.siblings,
      'cardData': instance.cardData,
    };

HFSiblingDto _$HFSiblingDtoFromJson(Map<String, dynamic> json) => HFSiblingDto(
  rfilename: json['rfilename'] as String,
  size: (json['size'] as num?)?.toInt(),
  blobId: json['blobId'] as String?,
  lfs: json['lfs'] == null
      ? null
      : HFLfsDto.fromJson(json['lfs'] as Map<String, dynamic>),
);

Map<String, dynamic> _$HFSiblingDtoToJson(HFSiblingDto instance) =>
    <String, dynamic>{
      'rfilename': instance.rfilename,
      'size': instance.size,
      'blobId': instance.blobId,
      'lfs': instance.lfs,
    };

HFLfsDto _$HFLfsDtoFromJson(Map<String, dynamic> json) => HFLfsDto(
  size: (json['size'] as num?)?.toInt(),
  sha256: json['sha256'] as String?,
  pointerSize: (json['pointerSize'] as num?)?.toInt(),
);

Map<String, dynamic> _$HFLfsDtoToJson(HFLfsDto instance) => <String, dynamic>{
  'size': instance.size,
  'sha256': instance.sha256,
  'pointerSize': instance.pointerSize,
};

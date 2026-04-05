// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hf_model_file_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HFModelFileDto _$HFModelFileDtoFromJson(Map<String, dynamic> json) =>
    HFModelFileDto(
      path: json['path'] as String,
      type: json['type'] as String,
      size: (json['size'] as num?)?.toInt(),
      oid: json['oid'] as String?,
      lfs: json['lfs'] == null
          ? null
          : HFFileLfsDto.fromJson(json['lfs'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$HFModelFileDtoToJson(HFModelFileDto instance) =>
    <String, dynamic>{
      'path': instance.path,
      'type': instance.type,
      'size': instance.size,
      'oid': instance.oid,
      'lfs': instance.lfs,
    };

HFFileLfsDto _$HFFileLfsDtoFromJson(Map<String, dynamic> json) => HFFileLfsDto(
  size: (json['size'] as num?)?.toInt(),
  sha256: json['sha256'] as String?,
  pointerSize: (json['pointerSize'] as num?)?.toInt(),
);

Map<String, dynamic> _$HFFileLfsDtoToJson(HFFileLfsDto instance) =>
    <String, dynamic>{
      'size': instance.size,
      'sha256': instance.sha256,
      'pointerSize': instance.pointerSize,
    };

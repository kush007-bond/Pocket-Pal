import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Screen capture entity representing a captured screen for vision analysis.
class ScreenCapture extends Equatable {
  const ScreenCapture({
    required this.id,
    required this.capturedAt,
    this.extractedText,
    this.sceneDescription,
    this.activeApp,
    this.thumbnail,
    this.width,
    this.height,
  });

  /// Unique identifier for the capture.
  final String id;

  /// When the screen was captured.
  final DateTime capturedAt;

  /// Text extracted from the screen via OCR.
  final String? extractedText;

  /// AI-generated description of the screen content.
  final String? sceneDescription;

  /// Name of the active app when captured.
  final String? activeApp;

  /// Thumbnail image data.
  final Uint8List? thumbnail;

  /// Original width of the capture.
  final int? width;

  /// Original height of the capture.
  final int? height;

  /// Whether OCR text has been extracted.
  bool get hasExtractedText =>
      extractedText != null && extractedText!.isNotEmpty;

  /// Whether a scene description exists.
  bool get hasSceneDescription =>
      sceneDescription != null && sceneDescription!.isNotEmpty;

  /// Whether a thumbnail exists.
  bool get hasThumbnail => thumbnail != null && thumbnail!.isNotEmpty;

  /// Create a copy with updated fields.
  ScreenCapture copyWith({
    String? id,
    DateTime? capturedAt,
    String? extractedText,
    String? sceneDescription,
    String? activeApp,
    Uint8List? thumbnail,
    int? width,
    int? height,
  }) {
    return ScreenCapture(
      id: id ?? this.id,
      capturedAt: capturedAt ?? this.capturedAt,
      extractedText: extractedText ?? this.extractedText,
      sceneDescription: sceneDescription ?? this.sceneDescription,
      activeApp: activeApp ?? this.activeApp,
      thumbnail: thumbnail ?? this.thumbnail,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }

  @override
  List<Object?> get props => [
    id,
    capturedAt,
    extractedText,
    sceneDescription,
    activeApp,
    thumbnail,
    width,
    height,
  ];
}

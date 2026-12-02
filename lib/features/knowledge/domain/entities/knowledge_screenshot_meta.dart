import 'package:equatable/equatable.dart';

/// Metadata describing a genuine local PlaySpot screenshot associated with a topic.
class KnowledgeScreenshotMeta extends Equatable {
  const KnowledgeScreenshotMeta({
    required this.id,
    required this.topicId,
    required this.sourceScreen,
    required this.language,
    required this.role,
    required this.captureDate,
    required this.applicableVersion,
    required this.requiresRecaptureAfterRedesign,
    required this.captureFilename,
    required this.captionKey,
  });

  final String id;
  final String topicId;
  final String sourceScreen;
  final String language;
  final String role;
  final String captureDate;
  final String applicableVersion;
  final bool requiresRecaptureAfterRedesign;
  final String captureFilename;
  final String captionKey;

  @override
  List<Object?> get props => [
    id,
    topicId,
    sourceScreen,
    language,
    role,
    captureDate,
    applicableVersion,
    requiresRecaptureAfterRedesign,
    captureFilename,
    captionKey,
  ];
}

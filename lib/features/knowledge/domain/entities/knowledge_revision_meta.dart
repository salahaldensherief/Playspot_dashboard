import 'package:equatable/equatable.dart';

/// Revision metadata for a structured knowledge topic.
class KnowledgeRevisionMeta extends Equatable {
  const KnowledgeRevisionMeta({
    required this.version,
    required this.updatedDate,
    required this.baselineCommit,
  });

  final String version;
  final String updatedDate;
  final String baselineCommit;

  @override
  List<Object?> get props => [version, updatedDate, baselineCommit];
}

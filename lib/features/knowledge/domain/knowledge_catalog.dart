import '../../auth/domain/entities/user_entity.dart';

/// Local teaching content. Reading it never grants permission to an operation.
class KnowledgeArticle {
  const KnowledgeArticle(this.id, this.topic, {this.ownerOnly = false});
  final String id;
  final String topic;
  final bool ownerOnly;
  String get titleKey => 'knowledge_${id}_title';
  String get bodyKey => 'knowledge_${id}_body';
  bool relevantTo(UserRole role) =>
      !ownerOnly || role == UserRole.owner || role == UserRole.manager;
}

const knowledgeTopics = [
  'rooms',
  'pricing',
  'bookings',
  'sessions',
  'payments',
  'shifts',
  'permissions',
  'recovery',
];
const knowledgeArticles = [
  KnowledgeArticle('rooms', 'rooms', ownerOnly: true),
  KnowledgeArticle('branches', 'rooms'),
  KnowledgeArticle('pricing', 'pricing', ownerOnly: true),
  KnowledgeArticle('bookings', 'bookings'),
  KnowledgeArticle('manual', 'bookings'),
  KnowledgeArticle('sessions', 'sessions'),
  KnowledgeArticle('collection', 'payments'),
  KnowledgeArticle('proof', 'payments'),
  KnowledgeArticle('refunds', 'payments'),
  KnowledgeArticle('shifts', 'shifts'),
  KnowledgeArticle('permissions', 'permissions', ownerOnly: true),
  KnowledgeArticle('recovery', 'recovery'),
];

List<KnowledgeArticle> searchKnowledge({
  required UserRole role,
  required String query,
  String? topic,
  required String Function(String) translate,
}) {
  final words = query
      .trim()
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty);
  return knowledgeArticles
      .where((article) {
        if (!article.relevantTo(role) ||
            (topic != null && article.topic != topic)) {
          return false;
        }
        final text =
            '${translate(article.titleKey)} ${translate(article.bodyKey)}'
                .toLowerCase();
        return words.every(text.contains);
      })
      .toList(growable: false);
}

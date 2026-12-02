import '../../auth/domain/entities/user_entity.dart';
import 'knowledge_catalog.dart';

/// Pure domain search and synonym-expansion service for the PlaySpot Knowledge System.
class KnowledgeSearchService {
  const KnowledgeSearchService._();

  /// Normalizes Arabic and Latin text for resilient local search.
  static String normalize(String input) {
    if (input.isEmpty) return '';
    return input
        .toLowerCase()
        .trim()
        // Remove Arabic diacritics (tashkeel) and tatweel
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        // Normalize Alef variants
        .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
        // Normalize Teh Marbuta to Heh
        .replaceAll('ة', 'ه')
        // Normalize Alef Maksura to Yeh
        .replaceAll('ى', 'ي')
        // Normalize Waw/Yeh with Hamza
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي');
  }

  /// Bidirectional Egyptian Arabic and English operational synonyms.
  static const Map<String, List<String>> _synonymGroups = {
    'اوضه': ['غرفه', 'غرف', 'room', 'station', 'محطه'],
    'اوض': ['غرفه', 'غرف', 'rooms'],
    'غرفه': ['اوضه', 'room', 'station'],
    'حجز': ['booking', 'reservation', 'حجوزات'],
    'يدوي': ['manual', 'walk-in', 'walkin', 'كاشير', 'فوري'],
    'جلسه': ['session', 'play', 'لعب', 'تشغيل', 'وقت'],
    'تشغيل': ['بدء', 'اشغل', 'start', 'session', 'جلسه'],
    'انهاء': ['قفل', 'ايقاف', 'ختم', 'end', 'complete', 'خلص'],
    'ورديه': ['شيفت', 'شفت', 'shift', 'عهدة', 'عهده', 'درج'],
    'شيفت': ['ورديه', 'شفت', 'shift', 'عهده'],
    'شفت': ['ورديه', 'شيفت', 'shift'],
    'تحصيل': ['قبض', 'كاش', 'دفع', 'فلوس', 'collect', 'collection', 'cash'],
    'قبض': ['تحصيل', 'كاش', 'دفع', 'استلام', 'collect', 'cash'],
    'دفع': ['تحصيل', 'قبض', 'كاش', 'تحويل', 'payment', 'pay'],
    'ايصال': ['فاتوره', 'ريسيت', 'واصل', 'receipt', 'invoice'],
    'فاتوره': ['ايصال', 'حساب', 'ريسيت', 'receipt', 'invoice', 'bill'],
    'صلاحيات': [
      'صلاحيه',
      'اذونات',
      'وصول',
      'دور',
      'permissions',
      'access',
      'role',
    ],
    'موظف': ['موظفين', 'فريق', 'كاشير', 'مدير', 'staff', 'employee', 'cashier'],
    'نشاط': ['انشطه', 'لعبه', 'العاب', 'activity', 'activities', 'game'],
    'لعبه': [
      'العاب',
      'نشاط',
      'انشطه',
      'بلايستيشن',
      'كوتشينه',
      'game',
      'activity',
    ],
    'سعر': ['اسعار', 'تسعير', 'تعريفه', 'price', 'pricing', 'rate'],
    'تامين': ['عربون', 'مقدم', 'ديبوزيت', 'deposit', 'downpayment'],
    'عربون': ['تامين', 'مقدم', 'deposit'],
    'استرداد': ['مرتجع', 'رد', 'استرجاع', 'الغاء', 'refund', 'return'],
    'مرتجع': ['استرداد', 'رد', 'refund'],
    'انستاباي': [
      'تحويل',
      'محفظه',
      'اثبات',
      'سكرين',
      'instapay',
      'transfer',
      'proof',
    ],
  };

  /// Expands a single normalized query token into candidate tokens.
  static Set<String> expandToken(String rawToken) {
    final norm = normalize(rawToken);
    if (norm.isEmpty) return const {};
    final expanded = <String>{norm};
    final direct = _synonymGroups[norm];
    if (direct != null) {
      for (final item in direct) {
        expanded.add(normalize(item));
      }
    }
    // Also check if token without "ال" (Arabic definite article) has synonyms
    if (norm.startsWith('ال') && norm.length > 3) {
      final stripped = norm.substring(2);
      expanded.add(stripped);
      final strippedSyns = _synonymGroups[stripped];
      if (strippedSyns != null) {
        for (final item in strippedSyns) {
          expanded.add(normalize(item));
        }
      }
    }
    return expanded;
  }

  /// Searches the knowledge catalog with role, optional permission callback,
  /// optional category topic, and multi-word Arabic/English synonym support.
  static List<KnowledgeArticle> search({
    required UserRole role,
    required String query,
    String? topic,
    required String Function(String) translate,
    bool Function(String permissionKey)? hasPermission,
  }) {
    final rawWords = query
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList(growable: false);

    return knowledgeArticles
        .where((article) {
          if (!article.relevantTo(role, hasPermission: hasPermission) ||
              (topic != null && article.topic != topic)) {
            return false;
          }
          if (rawWords.isEmpty) return true;

          final corpus = _buildSearchableCorpus(article, translate);
          return rawWords.every((word) {
            final candidates = expandToken(word);
            return candidates.any(corpus.contains);
          });
        })
        .toList(growable: false);
  }

  static String _buildSearchableCorpus(
    KnowledgeArticle article,
    String Function(String) translate,
  ) {
    final buffer = StringBuffer()
      ..write(translate(article.titleKey))
      ..write(' ')
      ..write(translate(article.bodyKey))
      ..write(' ')
      ..write(_safeTranslate(translate, article.whatCanIDoKey))
      ..write(' ')
      ..write(_safeTranslate(translate, article.prerequisitesKey))
      ..write(' ')
      ..write(_safeTranslate(translate, article.stepsKey))
      ..write(' ')
      ..write(_safeTranslate(translate, article.expectedResultKey))
      ..write(' ')
      ..write(_safeTranslate(translate, article.warningsKey))
      ..write(' ')
      ..write(_safeTranslate(translate, article.commonErrorsKey))
      ..write(' ')
      ..write(_safeTranslate(translate, article.troubleshootingKey))
      ..write(' ')
      ..write(_safeTranslate(translate, 'knowledge_topic_${article.topic}'))
      ..write(' ')
      ..write(article.keywordsAr.join(' '))
      ..write(' ')
      ..write(article.keywordsEn.join(' '));
    return normalize(buffer.toString());
  }

  static String _safeTranslate(String Function(String) translate, String key) {
    try {
      final value = translate(key);
      return value == key ? '' : value;
    } catch (_) {
      return '';
    }
  }
}

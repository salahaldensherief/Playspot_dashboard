import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../art_core/app_strings.dart';
import '../../auth/domain/entities/user_entity.dart';
import '../../permissions/presentation/cubit/permissions_cubit.dart';
import '../domain/knowledge_catalog.dart';
import 'knowledge_tour_controller.dart';
import 'widgets/knowledge_article_detail_view.dart';
import 'widgets/knowledge_guided_tour_banner.dart';
import 'widgets/knowledge_tour_anchor.dart';

class KnowledgeCatalogPage extends StatefulWidget {
  const KnowledgeCatalogPage({
    super.key,
    required this.role,
    this.initialTopic,
    this.initialArticleId,
    this.hasPermission,
    this.tourController,
  });

  final UserRole role;
  final String? initialTopic;
  final String? initialArticleId;
  final bool Function(String permissionKey)? hasPermission;
  final KnowledgeTourController? tourController;

  @override
  State<KnowledgeCatalogPage> createState() => _KnowledgeCatalogPageState();
}

class _KnowledgeCatalogPageState extends State<KnowledgeCatalogPage> {
  final _search = TextEditingController();
  String? _topic;
  String? _focusedArticleId;
  KnowledgeTourController? _internalTourController;

  KnowledgeTourController get _effectiveTourController =>
      widget.tourController ??
      (_internalTourController ??= KnowledgeTourController()..initialize());

  @override
  void initState() {
    super.initState();
    _syncInitialSelection();
    if (widget.tourController == null) {
      _internalTourController = KnowledgeTourController()..initialize();
    }
  }

  @override
  void didUpdateWidget(covariant KnowledgeCatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTopic != oldWidget.initialTopic ||
        widget.initialArticleId != oldWidget.initialArticleId) {
      _syncInitialSelection();
    }
  }

  void _syncInitialSelection() {
    final targetArticle = findKnowledgeArticleById(widget.initialArticleId);
    if (targetArticle != null && targetArticle.relevantTo(widget.role)) {
      _focusedArticleId = targetArticle.id;
      _topic = targetArticle.topic;
      return;
    }
    _focusedArticleId = null;
    _topic = knowledgeTopics.contains(widget.initialTopic)
        ? widget.initialTopic
        : null;
  }

  bool Function(String permissionKey)? _resolvePermissionChecker(
    BuildContext context,
  ) {
    if (widget.hasPermission != null) return widget.hasPermission;
    try {
      final cubit = context.read<PermissionsCubit>();
      return (key) => cubit.hasPermission(
        key,
        userRole: cubit.state.userRole,
        userId: cubit.state.userId,
      );
    } catch (_) {
      return null;
    }
  }

  void _openArticle(String articleId) {
    final article = findKnowledgeArticleById(articleId);
    if (article == null || !article.relevantTo(widget.role)) return;
    setState(() {
      _search.clear();
      _topic = article.topic;
      _focusedArticleId = article.id;
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _internalTourController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final permissionChecker = _resolvePermissionChecker(context);

    final results = searchKnowledge(
      role: widget.role,
      query: _search.text,
      topic: _topic,
      translate: AppStrings.knowledgeText,
      hasPermission: permissionChecker,
    );

    final suggestionKeys = <String>[
      'knowledge_suggest_manual',
      'knowledge_suggest_collection',
      'knowledge_suggest_shift',
      'knowledge_suggest_proof',
      if (widget.role == UserRole.owner ||
          widget.role == UserRole.manager ||
          widget.role == UserRole.superAdmin)
        'knowledge_suggest_rooms',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppStrings.knowledgeCatalog,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.knowledgeText('knowledge_intro'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              KnowledgeTourAnchor(
                anchorId: 'tour_anchor_knowledge_search',
                activeAnchorId:
                    _effectiveTourController.value.currentStep?.anchorId,
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: AppStrings.knowledgeText('knowledge_search'),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: AppStrings.knowledgeText(
                              'knowledge_clear',
                            ),
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _search.clear();
                              setState(() {});
                            },
                          ),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(AppStrings.knowledgeText('knowledge_all')),
                    selected: _topic == null,
                    onSelected: (_) => setState(() {
                      _topic = null;
                      _focusedArticleId = null;
                    }),
                  ),
                  for (final topic in knowledgeTopics.where(
                    (topic) => knowledgeArticles.any(
                      (article) =>
                          article.topic == topic &&
                          article.relevantTo(
                            widget.role,
                            hasPermission: permissionChecker,
                          ),
                    ),
                  ))
                    ChoiceChip(
                      label: Text(
                        AppStrings.knowledgeText('knowledge_topic_$topic'),
                      ),
                      selected: _topic == topic,
                      onSelected: (_) => setState(() {
                        _topic = _topic == topic ? null : topic;
                        _focusedArticleId = null;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              KnowledgeGuidedTourBanner(
                role: widget.role,
                controller: _effectiveTourController,
                onOpenRelatedArticle: _openArticle,
              ),
              const SizedBox(height: 16),
              if (results.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.knowledgeText('knowledge_empty'),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppStrings.knowledgeText(
                          'knowledge_empty_suggestions_title',
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final sKey in suggestionKeys)
                            ActionChip(
                              key: ValueKey('knowledge_empty_suggest_$sKey'),
                              avatar: const Icon(Icons.search, size: 16),
                              label: Text(AppStrings.knowledgeText(sKey)),
                              onPressed: () {
                                setState(() {
                                  _topic = null;
                                  _search.text = AppStrings.knowledgeText(sKey);
                                });
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              for (final topic in knowledgeTopics)
                if (results.any((article) => article.topic == topic))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            AppStrings.knowledgeText('knowledge_topic_$topic'),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Divider(height: 1),
                        for (final article in results.where(
                          (a) => a.topic == topic,
                        ))
                          ExpansionTile(
                            key: ValueKey(
                              '${context.locale}/${article.id}/${_search.text}/${_focusedArticleId == article.id}',
                            ),
                            initiallyExpanded:
                                _search.text.isNotEmpty ||
                                _topic != null ||
                                _focusedArticleId == article.id,
                            tilePadding: const EdgeInsetsDirectional.only(
                              start: 4,
                              end: 8,
                            ),
                            title: Text(
                              AppStrings.knowledgeText(article.titleKey),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            childrenPadding:
                                const EdgeInsetsDirectional.fromSTEB(
                                  8,
                                  0,
                                  8,
                                  16,
                                ),
                            expandedAlignment: AlignmentDirectional.centerStart,
                            children: [
                              KnowledgeArticleDetailView(
                                article: article,
                                role: widget.role,
                                hasPermission: permissionChecker,
                                onSelectRelatedArticle: (related) =>
                                    _openArticle(related.id),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

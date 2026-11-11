import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../art_core/app_strings.dart';
import '../../../art_core/widgets/app_text.dart';
import '../../auth/domain/entities/user_entity.dart';
import '../domain/knowledge_catalog.dart';

class KnowledgeCatalogPage extends StatefulWidget {
  const KnowledgeCatalogPage({
    super.key,
    required this.role,
    this.initialTopic,
  });
  final UserRole role;
  final String? initialTopic;
  @override
  State<KnowledgeCatalogPage> createState() => _KnowledgeCatalogPageState();
}

class _KnowledgeCatalogPageState extends State<KnowledgeCatalogPage> {
  final _search = TextEditingController();
  String? _topic;
  @override
  void initState() {
    super.initState();
    _topic = knowledgeTopics.contains(widget.initialTopic)
        ? widget.initialTopic
        : null;
  }

  @override
  void didUpdateWidget(covariant KnowledgeCatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTopic != oldWidget.initialTopic) {
      _topic = knowledgeTopics.contains(widget.initialTopic)
          ? widget.initialTopic
          : null;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final results = searchKnowledge(
      role: widget.role,
      query: _search.text,
      topic: _topic,
      translate: AppStrings.knowledgeText,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.heading(AppStrings.knowledgeCatalog, fontSize: 24),
              const SizedBox(height: 8),
              AppText.body(AppStrings.knowledgeText('knowledge_intro')),
              const SizedBox(height: 16),
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  labelText: AppStrings.knowledgeText('knowledge_search'),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: AppStrings.knowledgeText('knowledge_clear'),
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                          },
                        ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: AppText(AppStrings.knowledgeText('knowledge_all')),
                    selected: _topic == null,
                    onSelected: (_) => setState(() => _topic = null),
                  ),
                  for (final topic in knowledgeTopics.where(
                    (topic) => knowledgeArticles.any(
                      (article) =>
                          article.topic == topic &&
                          article.relevantTo(widget.role),
                    ),
                  ))
                    ChoiceChip(
                      label: AppText(
                        AppStrings.knowledgeText('knowledge_topic_$topic'),
                      ),
                      selected: _topic == topic,
                      onSelected: (_) => setState(
                        () => _topic = _topic == topic ? null : topic,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (results.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: AppText.body(
                    AppStrings.knowledgeText('knowledge_empty'),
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
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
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
                              '${context.locale}/${article.id}/${_search.text}',
                            ),
                            initiallyExpanded:
                                _search.text.isNotEmpty || _topic != null,
                            tilePadding: const EdgeInsetsDirectional.only(
                              start: 4,
                              end: 8,
                            ),
                            title: Text(
                              AppStrings.knowledgeText(article.titleKey),
                            ),
                            childrenPadding:
                                const EdgeInsetsDirectional.fromSTEB(
                                  4,
                                  0,
                                  24,
                                  16,
                                ),
                            expandedAlignment: AlignmentDirectional.centerStart,
                            children: [
                              Text(AppStrings.knowledgeText(article.bodyKey)),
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

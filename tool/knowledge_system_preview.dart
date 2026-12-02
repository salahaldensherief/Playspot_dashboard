import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_colors.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/knowledge/domain/entities/knowledge_workflow_context.dart';
import 'package:play_spot_dashboard/features/knowledge/presentation/contextual_knowledge_button.dart';
import 'package:play_spot_dashboard/features/knowledge/presentation/knowledge_catalog_page.dart';
import 'package:play_spot_dashboard/features/knowledge/presentation/knowledge_tour_controller.dart';
import 'package:play_spot_dashboard/features/knowledge/presentation/widgets/contextual_knowledge_sheet.dart';

/// Standalone, offline, zero-mutation preview harness for the PlaySpot Knowledge System.
/// Supports query parameters: ?lang=ar|en&role=owner|cashier&theme=dark|light&scale=1.0|1.6&tour=true&form=true&sheet=true&topic=payments
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final langParam = Uri.base.queryParameters['lang'];
  final startLang = langParam == 'en' ? 'en' : 'ar';

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      startLocale: Locale(startLang),
      fallbackLocale: const Locale('ar'),
      saveLocale: false,
      path: 'assets/translations',
      child: const KnowledgeSystemPreviewApp(),
    ),
  );
}

class KnowledgeSystemPreviewApp extends StatefulWidget {
  const KnowledgeSystemPreviewApp({super.key});

  @override
  State<KnowledgeSystemPreviewApp> createState() =>
      _KnowledgeSystemPreviewAppState();
}

class _KnowledgeSystemPreviewAppState extends State<KnowledgeSystemPreviewApp> {
  late UserRole _role;
  late ThemeMode _themeMode;
  late double _textScale;
  late final KnowledgeTourController _tourController;
  final TextEditingController _simulatedFormController = TextEditingController(
    text: 'أحمد محمد · غرفة VIP 1 · 120 دقيقة',
  );
  bool _showSimulatedFormBar = false;
  bool _didOpenInitialSheet = false;

  @override
  void initState() {
    super.initState();
    final qp = Uri.base.queryParameters;
    _role = qp['role'] == 'cashier' ? UserRole.cashier : UserRole.owner;
    _themeMode = qp['theme'] == 'light' ? ThemeMode.light : ThemeMode.dark;
    _textScale = double.tryParse(qp['scale'] ?? '1.0') ?? 1.0;
    _showSimulatedFormBar = qp['form'] == 'true' || qp['sheet'] == 'true';
    _tourController = KnowledgeTourController()..initialize();
    if (qp['tour'] == 'true') {
      _tourController.startForRole(_role);
    }
  }

  @override
  void dispose() {
    _tourController.dispose();
    _simulatedFormController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initialTopic = Uri.base.queryParameters['topic'];
    final initialArticle = Uri.base.queryParameters['article'];
    final openSheetOnStart = Uri.base.queryParameters['sheet'] == 'true';

    final darkTheme = ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: AppColors.scaffoldBackground,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        secondary: AppColors.secondary,
        surface: AppColors.cardBackground,
      ),
    );

    final lightTheme = ThemeData.light(useMaterial3: true).copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1D4ED8),
        brightness: Brightness.light,
      ),
    );

    return ScreenUtilInit(
      designSize: const Size(1440, 900),
      builder: (_, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        themeMode: _themeMode,
        theme: lightTheme,
        darkTheme: darkTheme,
        builder: (ctx, child) => MediaQuery(
          data: MediaQuery.of(
            ctx,
          ).copyWith(textScaler: TextScaler.linear(_textScale)),
          child: child ?? const SizedBox.shrink(),
        ),
        home: Builder(
          builder: (homeContext) {
            if (openSheetOnStart && !_didOpenInitialSheet) {
              _didOpenInitialSheet = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!homeContext.mounted) return;
                final article = knowledgeArticleForWorkflow(
                  KnowledgeWorkflowContext.manualBooking,
                  role: _role,
                );
                ContextualKnowledgeSheet.show(
                  homeContext,
                  article: article,
                  role: _role,
                );
              });
            }
            final fgColor = Theme.of(homeContext).colorScheme.onSurface;
            return Scaffold(
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Material(
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              AppStrings.knowledgeCatalog,
                              style: Theme.of(homeContext).textTheme.titleMedium
                                  ?.copyWith(
                                    color: fgColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                AppButton(
                                  key: const ValueKey(
                                    'preview_toggle_role_btn',
                                  ),
                                  text: _role == UserRole.owner
                                      ? 'Owner'
                                      : 'Cashier',
                                  icon: Icons.badge_outlined,
                                  variant: AppButtonVariant.outlined,
                                  foregroundColor: fgColor,
                                  onPressed: () {
                                    setState(() {
                                      _role = _role == UserRole.owner
                                          ? UserRole.cashier
                                          : UserRole.owner;
                                    });
                                  },
                                ),
                                AppButton(
                                  key: const ValueKey(
                                    'preview_toggle_lang_btn',
                                  ),
                                  text: context.locale.languageCode == 'ar'
                                      ? 'EN'
                                      : 'AR',
                                  icon: Icons.language,
                                  variant: AppButtonVariant.outlined,
                                  foregroundColor: fgColor,
                                  onPressed: () {
                                    final nextLocale =
                                        context.locale.languageCode == 'ar'
                                        ? const Locale('en')
                                        : const Locale('ar');
                                    context.setLocale(nextLocale);
                                  },
                                ),
                                AppButton(
                                  key: const ValueKey(
                                    'preview_toggle_theme_btn',
                                  ),
                                  text: _themeMode == ThemeMode.dark
                                      ? 'Light'
                                      : 'Dark',
                                  icon: _themeMode == ThemeMode.dark
                                      ? Icons.light_mode_outlined
                                      : Icons.dark_mode_outlined,
                                  variant: AppButtonVariant.outlined,
                                  foregroundColor: fgColor,
                                  onPressed: () {
                                    setState(() {
                                      _themeMode = _themeMode == ThemeMode.dark
                                          ? ThemeMode.light
                                          : ThemeMode.dark;
                                    });
                                  },
                                ),
                                AppButton(
                                  key: const ValueKey(
                                    'preview_toggle_form_btn',
                                  ),
                                  text: 'Form Help',
                                  icon: Icons.fact_check_outlined,
                                  variant: AppButtonVariant.outlined,
                                  foregroundColor: fgColor,
                                  onPressed: () {
                                    setState(() {
                                      _showSimulatedFormBar =
                                          !_showSimulatedFormBar;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_showSimulatedFormBar)
                      Material(
                        elevation: 1,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  key: const ValueKey(
                                    'preview_simulated_form_input',
                                  ),
                                  controller: _simulatedFormController,
                                  decoration: InputDecoration(
                                    labelText: AppStrings.knowledgeText(
                                      'knowledge_manual_title',
                                    ),
                                    border: const OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ContextualKnowledgeButton(
                                key: const ValueKey(
                                  'preview_contextual_help_btn',
                                ),
                                workflow:
                                    KnowledgeWorkflowContext.manualBooking,
                                role: _role,
                              ),
                            ],
                          ),
                        ),
                      ),
                    Expanded(
                      child: KnowledgeCatalogPage(
                        role: _role,
                        initialTopic: initialTopic,
                        initialArticleId: initialArticle,
                        tourController: _tourController,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'dart:convert';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:play_spot_dashboard/core/router/router_keys.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/knowledge/domain/entities/knowledge_tour_step.dart';
import 'package:play_spot_dashboard/features/knowledge/domain/entities/knowledge_verification_status.dart';
import 'package:play_spot_dashboard/features/knowledge/domain/entities/knowledge_workflow_context.dart';
import 'package:play_spot_dashboard/features/knowledge/domain/knowledge_catalog.dart';
import 'package:play_spot_dashboard/features/knowledge/domain/knowledge_search_service.dart';
import 'package:play_spot_dashboard/features/knowledge/domain/knowledge_tours_catalog.dart';
import 'package:play_spot_dashboard/features/knowledge/presentation/contextual_knowledge_button.dart';
import 'package:play_spot_dashboard/features/knowledge/presentation/knowledge_catalog_page.dart';
import 'package:play_spot_dashboard/features/knowledge/presentation/knowledge_tour_controller.dart';
import '../support/local_translations_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Map<String, dynamic> loadStrings(String language) =>
      jsonDecode(File('assets/translations/$language.json').readAsStringSync())
          as Map<String, dynamic>;

  Widget buildTestHost({
    required String lang,
    required Widget child,
    ThemeMode themeMode = ThemeMode.dark,
    double textScale = 1.0,
  }) {
    return EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      startLocale: Locale(lang),
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      path: 'assets/translations',
      assetLoader: const LocalTranslationsLoader(),
      child: Builder(
        builder: (context) => ScreenUtilInit(
          designSize: const Size(1440, 900),
          builder: (_, _) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            themeMode: themeMode,
            theme: ThemeData.light(useMaterial3: true),
            darkTheme: ThemeData.dark(useMaterial3: true),
            builder: (_, appChild) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: appChild ?? const SizedBox.shrink(),
            ),
            home: Scaffold(body: child),
          ),
        ),
      ),
    );
  }

  test(
    'all 12 topics have complete structured bilingual fields and revision metadata',
    () {
      for (final lang in ['ar', 'en']) {
        final data = loadStrings(lang);
        for (final article in knowledgeArticles) {
          for (final key in [
            article.titleKey,
            article.bodyKey,
            article.whatCanIDoKey,
            article.prerequisitesKey,
            article.stepsKey,
            article.expectedResultKey,
            article.warningsKey,
            article.commonErrorsKey,
            article.troubleshootingKey,
          ]) {
            final value = data[key];
            expect(
              value,
              isA<String>(),
              reason: 'Missing $key in $lang.json for article ${article.id}',
            );
            expect(
              (value as String).trim(),
              isNotEmpty,
              reason: 'Empty $key in $lang.json for article ${article.id}',
            );
          }
          expect(article.maintainerReferences, isNotEmpty);
          expect(article.revision.version, isNotEmpty);
          expect(article.relatedRoutes, isNotEmpty);
          for (final shot in article.screenshots) {
            expect(
              data[shot.captionKey],
              isA<String>(),
              reason: 'Missing screenshot caption ${shot.captionKey} in $lang',
            );
          }
        }
      }
      final refunds = findKnowledgeArticleById('refunds');
      expect(
        refunds?.verificationStatus,
        KnowledgeVerificationStatus.incompleteFeature,
      );
    },
  );

  test(
    'all 20 Egyptian Arabic operational terms and English synonyms return relevant topics',
    () {
      final ar = loadStrings('ar');
      final en = loadStrings('en');
      String trAr(String k) => (ar[k] as String?) ?? k;
      String trEn(String k) => (en[k] as String?) ?? k;

      const requiredArabicTerms = <String, List<String>>{
        'حجز': ['bookings', 'manual'],
        'حجز يدوي': ['manual'],
        'غرفة': ['rooms', 'bookings', 'manual', 'sessions'],
        'أوضة': ['rooms', 'bookings', 'manual', 'sessions'],
        'جلسة': ['sessions', 'manual', 'collection'],
        'تشغيل': ['sessions', 'manual'],
        'إنهاء': ['sessions', 'collection'],
        'وردية': ['shifts', 'collection'],
        'شيفت': ['shifts', 'collection'],
        'تحصيل': ['collection', 'shifts'],
        'قبض': ['collection', 'shifts'],
        'دفع': ['collection', 'proof', 'manual'],
        'إيصال': ['collection', 'proof'],
        'فاتورة': ['collection', 'proof'],
        'صلاحيات': ['permissions', 'manual', 'recovery'],
        'موظف': ['permissions', 'shifts'],
        'نشاط': ['pricing', 'bookings'],
        'لعبة': ['pricing', 'bookings'],
        'سعر': ['pricing', 'bookings', 'manual'],
        'تأمين': ['pricing', 'bookings', 'proof'],
      };

      for (final entry in requiredArabicTerms.entries) {
        final results = searchKnowledge(
          role: UserRole.owner,
          query: entry.key,
          translate: trAr,
        );
        expect(
          results,
          isNotEmpty,
          reason: 'Arabic search term "${entry.key}" returned no results',
        );
        final matchedIds = results.map((a) => a.id).toSet();
        for (final expectedId in entry.value) {
          expect(
            matchedIds,
            contains(expectedId),
            reason:
                'Arabic term "${entry.key}" should match article "$expectedId"',
          );
        }
      }

      // Verify Arabic normalization (Alef/Teh Marbuta variations)
      expect(
        KnowledgeSearchService.normalize('أوضة الإيصال'),
        equals(KnowledgeSearchService.normalize('اوضه الايصال')),
      );

      // Verify English synonym expansion
      final walkInResults = searchKnowledge(
        role: UserRole.cashier,
        query: 'walk-in',
        translate: trEn,
      );
      expect(walkInResults.map((a) => a.id), contains('manual'));
    },
  );

  test(
    'role and permission filtering respects ownerOnly and custom branch permissions',
    () {
      final en = loadStrings('en');
      String trEn(String k) => (en[k] as String?) ?? k;

      final customerResults = searchKnowledge(
        role: UserRole.user,
        query: '',
        translate: trEn,
      );
      expect(customerResults, isEmpty);

      final cashierDefault = searchKnowledge(
        role: UserRole.cashier,
        query: '',
        translate: trEn,
      );
      expect(cashierDefault.length, 9);
      expect(cashierDefault.any((a) => a.id == 'rooms'), isFalse);

      // If an owner explicitly grants rooms_manage to a staff/cashier in a branch:
      final cashierWithRoomsPermission = searchKnowledge(
        role: UserRole.cashier,
        query: '',
        translate: trEn,
        hasPermission: (perm) => perm == 'rooms_manage',
      );
      expect(
        cashierWithRoomsPermission.map((a) => a.id),
        containsAll(['rooms', 'sessions', 'collection']),
      );
    },
  );

  test(
    'contextual workflow and route mappings resolve safe articles for owner and cashier',
    () {
      for (final workflow in KnowledgeWorkflowContext.values) {
        final ownerArticle = knowledgeArticleForWorkflow(
          workflow,
          role: UserRole.owner,
        );
        final cashierArticle = knowledgeArticleForWorkflow(
          workflow,
          role: UserRole.cashier,
        );
        expect(ownerArticle.relevantTo(UserRole.owner), isTrue);
        expect(cashierArticle.relevantTo(UserRole.cashier), isTrue);
      }

      expect(
        knowledgeArticleForPath(
          RouterKeys.loungeAdminPayouts,
          role: UserRole.owner,
        ).id,
        'collection',
      );
      expect(
        knowledgeArticleForPath(
          RouterKeys.loungeAdminOffline,
          role: UserRole.cashier,
        ).id,
        'recovery',
      );
    },
  );

  testWidgets(
    'contextual knowledge sheet opens over a form without losing user input and hides maintainer code references',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ar = loadStrings('ar');
      final formController = TextEditingController(
        text: 'عميل تجريبي · أوضة VIP · ساعتين',
      );
      addTearDown(formController.dispose);

      await tester.pumpWidget(
        buildTestHost(
          lang: 'ar',
          child: Column(
            children: [
              TextField(
                key: const ValueKey('active_booking_form_field'),
                controller: formController,
              ),
              const ContextualKnowledgeButton(
                key: ValueKey('in_form_help_button'),
                workflow: KnowledgeWorkflowContext.manualBooking,
                role: UserRole.cashier,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open contextual help sheet
      await tester.tap(find.byKey(const ValueKey('in_form_help_button')));
      await tester.pumpAndSettle();

      // Verify manual booking article is shown in the sheet
      expect(find.text(ar['knowledge_manual_title'] as String), findsOneWidget);
      expect(
        find.text(ar['knowledge_section_steps'] as String),
        findsOneWidget,
      );

      // Verify internal maintainer code paths are NEVER exposed in the UI
      expect(find.textContaining('lib/features/'), findsNothing);

      // Navigate to a related article inside the sheet
      final relatedSessionsChip = find.byKey(
        const ValueKey('knowledge_related_manual_sessions'),
      );
      expect(relatedSessionsChip, findsOneWidget);
      await tester.ensureVisible(relatedSessionsChip);
      await tester.tap(relatedSessionsChip);
      await tester.pumpAndSettle();

      expect(
        find.text(ar['knowledge_sessions_title'] as String),
        findsOneWidget,
      );

      // Close contextual help sheet
      await tester.tap(
        find.byKey(const ValueKey('contextual_sheet_close_button')),
      );
      await tester.pumpAndSettle();

      // Verify the underlying form input was 100% preserved
      expect(formController.text, equals('عميل تجريبي · أوضة VIP · ساعتين'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'guided tours support start, next, previous, escape exit, completion persistence, and replay',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = KnowledgeTourController(preferences: prefs);
      await controller.initialize();
      addTearDown(controller.dispose);

      // Verify both tour catalogs have 8 steps and valid translations
      expect(KnowledgeToursCatalog.ownerTourSteps.length, 8);
      expect(KnowledgeToursCatalog.cashierTourSteps.length, 8);
      for (final lang in ['ar', 'en']) {
        final data = loadStrings(lang);
        for (final step in [
          ...KnowledgeToursCatalog.ownerTourSteps,
          ...KnowledgeToursCatalog.cashierTourSteps,
        ]) {
          expect(data[step.titleKey], isA<String>());
          expect(data[step.descriptionKey], isA<String>());
        }
      }

      final en = loadStrings('en');
      await tester.pumpWidget(
        buildTestHost(
          lang: 'en',
          child: KnowledgeCatalogPage(
            role: UserRole.owner,
            tourController: controller,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Start the Owner Tour
      await tester.tap(
        find.byKey(const ValueKey('knowledge_tour_start_button')),
      );
      await tester.pumpAndSettle();

      expect(controller.value.isActive, isTrue);
      expect(controller.value.currentStepIndex, 0);
      expect(
        find.text(en['knowledge_tour_owner_1_title'] as String),
        findsOneWidget,
      );

      // Advance to Step 2
      await tester.tap(
        find.byKey(const ValueKey('knowledge_tour_next_button')),
      );
      await tester.pumpAndSettle();
      expect(controller.value.currentStepIndex, 1);
      expect(
        find.text(en['knowledge_tour_owner_2_title'] as String),
        findsOneWidget,
      );

      // Go back to Step 1
      await tester.tap(
        find.byKey(const ValueKey('knowledge_tour_prev_button')),
      );
      await tester.pumpAndSettle();
      expect(controller.value.currentStepIndex, 0);

      // Exit via Escape key
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(controller.value.isActive, isFalse);

      // Restart and skip to mark completed
      await tester.tap(
        find.byKey(const ValueKey('knowledge_tour_start_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('knowledge_tour_skip_button')),
      );
      await tester.pumpAndSettle();

      expect(controller.value.isCompleted(KnowledgeTourId.ownerTour), isTrue);
      expect(
        prefs.getBool(
          KnowledgeTourController.storageKeyForTour(KnowledgeTourId.ownerTour),
        ),
        isTrue,
      );
      expect(
        find.text(en['knowledge_tour_completed_badge'] as String),
        findsOneWidget,
      );
      expect(find.text(en['knowledge_tour_replay'] as String), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final themeMode in [ThemeMode.dark, ThemeMode.light]) {
    for (final lang in ['ar', 'en']) {
      testWidgets(
        'renders cleanly in ${themeMode.name} mode ($lang) at 360px narrow width with 1.6x text scale',
        (tester) async {
          tester.view.physicalSize = const Size(360, 900);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            buildTestHost(
              lang: lang,
              themeMode: themeMode,
              textScale: 1.6,
              child: const KnowledgeCatalogPage(
                role: UserRole.cashier,
                initialTopic: 'payments',
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

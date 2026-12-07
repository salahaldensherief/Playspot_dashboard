import 'dart:convert';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/knowledge/domain/knowledge_catalog.dart';
import 'package:play_spot_dashboard/features/knowledge/presentation/knowledge_catalog_page.dart';
import 'package:play_spot_dashboard/features/knowledge/presentation/contextual_knowledge_button.dart';
import 'package:play_spot_dashboard/core/router/router_keys.dart';
import '../support/local_translations_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  Map<String, dynamic> strings(String language) =>
      jsonDecode(File('assets/translations/$language.json').readAsStringSync())
          as Map<String, dynamic>;
  test('role filtering and all content keys are present in both languages', () {
    for (final lang in ['ar', 'en']) {
      final data = strings(lang);
      for (final article in knowledgeArticles) {
        expect(data[article.titleKey], isA<String>());
        expect(data[article.bodyKey], isA<String>());
      }
      final owner = searchKnowledge(
        role: UserRole.owner,
        query: '',
        translate: (key) => data[key] as String,
      );
      final cashier = searchKnowledge(
        role: UserRole.cashier,
        query: '',
        translate: (key) => data[key] as String,
      );
      expect(owner.length, 12);
      expect(cashier.length, 9);
      expect(cashier.any((a) => a.ownerOnly), isFalse);
    }
  });
  test('search matches all query words and selected topic', () {
    final en = strings('en');
    final results = searchKnowledge(
      role: UserRole.owner,
      query: 'SERVER RECEIPT',
      topic: 'payments',
      translate: (key) => en[key] as String,
    );
    expect(results.map((a) => a.id), ['collection']);
    expect(
      searchKnowledge(
        role: UserRole.owner,
        query: 'zzzz',
        translate: (key) => en[key] as String,
      ),
      isEmpty,
    );
  });
  test('context routes map to existing workflow topics', () {
    expect(knowledgeTopicForPath(RouterKeys.loungeAdminRooms), 'rooms');
    expect(knowledgeTopicForPath(RouterKeys.loungeAdminLiveOps), 'sessions');
    expect(knowledgeTopicForPath(RouterKeys.loungeAdminStaff), 'permissions');
    expect(knowledgeTopicForPath(RouterKeys.loungeAdminShifts), 'shifts');
    expect(knowledgeTopicForPath(RouterKeys.loungeAdminPricing), 'pricing');
  });
  for (final lang in ['en', 'ar']) {
    testWidgets(
      '$lang narrow scaled search, empty and clear preserve role context',
      (tester) async {
        tester.view.physicalSize = const Size(420, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final data = strings(lang);
        await tester.pumpWidget(
          EasyLocalization(
            supportedLocales: const [Locale('en'), Locale('ar')],
            startLocale: Locale(lang),
            fallbackLocale: const Locale('en'),
            saveLocale: false,
            path: 'assets/translations',
            assetLoader: const LocalTranslationsLoader(),
            child: Builder(
              builder: (context) => ScreenUtilInit(
                designSize: const Size(1440, 900),
                builder: (_, child) => MaterialApp(
                  locale: context.locale,
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: context.localizationDelegates,
                  builder: (_, child) => MediaQuery(
                    data: const MediaQueryData(
                      textScaler: TextScaler.linear(1.6),
                    ),
                    child: child!,
                  ),
                  home: const Scaffold(
                    body: KnowledgeCatalogPage(role: UserRole.cashier),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          Directionality.of(tester.element(find.byType(TextField))),
          lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
        await tester.enterText(
          find.byType(TextField),
          lang == 'ar' ? 'إيصال' : 'receipt',
        );
        await tester.pumpAndSettle();
        expect(
          find.text(data['knowledge_collection_title'] as String),
          findsOneWidget,
        );
        expect(
          find.text(data['knowledge_rooms_title'] as String),
          findsNothing,
        );
        await tester.enterText(find.byType(TextField), 'zzzz');
        await tester.pumpAndSettle();
        expect(find.text(data['knowledge_empty'] as String), findsOneWidget);
        await tester.tap(find.byTooltip(data['knowledge_clear'] as String));
        await tester.pumpAndSettle();
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}

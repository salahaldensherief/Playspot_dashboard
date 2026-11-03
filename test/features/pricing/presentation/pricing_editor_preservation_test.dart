import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/features/pricing/domain/entities/pricing_rule_entity.dart';
import 'package:play_spot_dashboard/features/pricing/presentation/pricing_cubit.dart';
import 'package:play_spot_dashboard/features/pricing/presentation/pricing_state.dart';
import 'package:play_spot_dashboard/features/pricing/presentation/widgets/pricing_rule_editor_drawer.dart';
import 'package:play_spot_dashboard/features/pricing/presentation/widgets/pricing_confirmation_modal.dart';
import '../../../support/local_translations_loader.dart';

class _Pricing extends Mock implements PricingCubit {}

void main() {
  final rule = PricingRuleEntity(
    id: 'rule',
    loungeId: 'B',
    roomId: 'room-B',
    spaceTypeId: 'space',
    nameAr: 'قاعدة غرفة',
    nameEn: 'Room rule',
    startTime: '12:00:00',
    endTime: '13:00:00',
    isActive: false,
    priority: 77,
    adjustmentValue: 1.2,
    createdAt: DateTime(2026),
  );
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    registerFallbackValue(rule);
  });
  for (final lang in ['ar', 'en']) {
    for (final stale in [false, true]) {
      testWidgets(
        'pricing edit retains hidden scope/state $lang stale=$stale',
        (tester) async {
          tester.view.physicalSize = const Size(1440, 1100);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final cubit = _Pricing();
          when(() => cubit.state).thenReturn(const PricingState());
          when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
          PricingRuleEntity? saved;
          bool allowed = true;
          when(() => cubit.saveRule(any(), loungeId: 'B')).thenAnswer((
            call,
          ) async {
            saved = call.positionalArguments.single as PricingRuleEntity;
            return false;
          });
          await tester.pumpWidget(
            EasyLocalization(
              supportedLocales: const [Locale('ar'), Locale('en')],
              startLocale: Locale(lang),
              saveLocale: false,
              path: 'assets/translations',
              assetLoader: const LocalTranslationsLoader(),
              child: ScreenUtilInit(
                designSize: const Size(1440, 900),
                builder: (context, _) => MaterialApp(
                  locale: context.locale,
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: context.localizationDelegates,
                  home: BlocProvider<PricingCubit>.value(
                    value: cubit,
                    child: Scaffold(
                      body: PricingRuleEditorDrawer(
                        loungeId: 'B',
                        existingRule: rule,
                        canSubmit: () => allowed,
                        onClose: () {},
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text(AppStrings.save));
          await tester.pumpAndSettle();
          expect(find.byType(PricingConfirmationModal), findsOneWidget);
          if (stale) allowed = false;
          await tester.tap(find.text(AppStrings.confirm));
          await tester.pumpAndSettle();
          if (stale) {
            expect(saved, isNull);
          } else {
            expect(saved!.roomId, rule.roomId);
            expect(saved!.spaceTypeId, rule.spaceTypeId);
            expect(saved!.priority, 77);
            expect(saved!.isActive, isFalse);
            expect(saved!.loungeId, 'B');
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

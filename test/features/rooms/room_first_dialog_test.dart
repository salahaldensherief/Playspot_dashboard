import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_multi_image_picker.dart';
import 'package:play_spot_dashboard/core/di/di.dart';
import 'package:play_spot_dashboard/core/services/storage_service.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/categories/presentation/categories/category_cubit.dart';
import 'package:play_spot_dashboard/features/categories/presentation/categories/category_state.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_space_type.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_state.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/widgets/room_dialog.dart';
import '../../support/local_translations_loader.dart';
import 'package:play_spot_dashboard/features/audit/domain/usecases/get_timeline_logs_usecase.dart';

class _Rooms extends Mock implements RoomCubit {}

class _Categories extends Mock implements CategoryCubit {}

class _Login extends Mock implements LoginCubit {}

class _Storage extends Mock implements StorageService {}

class _Timeline extends Mock implements GetTimelineLogsUsecase {}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    registerFallbackValue(
      const GetTimelineLogsParams(
        loungeId: "A",
        entityType: "room",
        entityId: "existing",
      ),
    );
  });
  for (final language in ['ar', 'en']) {
    for (final scenario in ['new', 'legacy', 'empty-catalog']) {
      final legacy = scenario == 'legacy';
      final empty = scenario == 'empty-catalog';
      testWidgets('optional room save $language scenario=$scenario', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(1440, 1100);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final rooms = _Rooms(), categories = _Categories(), login = _Login();
        when(() => rooms.state).thenReturn(
          RoomState(
            spaceTypes: empty
                ? const []
                : const [
                    RoomSpaceType(id: 'open', name: 'open_area', label: 'Open'),
                    RoomSpaceType(id: 'space', name: 'private', label: 'Room'),
                  ],
          ),
        );
        when(() => rooms.stream).thenAnswer((_) => const Stream.empty());
        when(() => categories.state).thenReturn(CategoryState.init());
        when(() => categories.stream).thenAnswer((_) => const Stream.empty());
        when(() => login.state).thenReturn(const LoginState());
        when(() => login.stream).thenAnswer((_) => const Stream.empty());
        final timeline = _Timeline();
        when(() => timeline(any())).thenAnswer((_) async => const Right([]));
        sl.registerSingleton<GetTimelineLogsUsecase>(timeline);
        addTearDown(() => sl.unregister<GetTimelineLogsUsecase>());
        final storage = _Storage();
        when(
          () => storage.uploadRoomImages(any(), any(), 'A'),
        ).thenAnswer((_) async => ['local-synthetic-image']);
        sl.registerSingleton<StorageService>(storage);
        addTearDown(() => sl.unregister<StorageService>());
        RoomEntity? saved;
        await tester.pumpWidget(
          EasyLocalization(
            supportedLocales: const [Locale('ar'), Locale('en')],
            startLocale: Locale(language),
            saveLocale: false,
            path: 'assets/translations',
            assetLoader: const LocalTranslationsLoader(),
            child: ScreenUtilInit(
              designSize: const Size(1440, 900),
              builder: (context, _) => MaterialApp(
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<RoomCubit>.value(value: rooms),
                    BlocProvider<CategoryCubit>.value(value: categories),
                    BlocProvider<LoginCubit>.value(value: login),
                  ],
                  child: Scaffold(
                    body: RoomDialog(
                      loungeId: 'A',
                      room: legacy
                          ? const RoomEntity(
                              id: 'existing',
                              loungeId: 'A',
                              nameAr: 'غرفة',
                              nameEn: 'Room',
                              spaceType: 'private',
                              resourceType: 'other',
                              requiresScreen: false,
                              requiresControllers: false,
                              pricingModel: 'per_room_hour',
                              images: [],
                              featuresAr: [],
                              featuresEn: [],
                              isAvailable: true,
                            )
                          : null,
                      categoryCubit: categories,
                      onSave: (room) async {
                        saved = room;
                        return false;
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.roomActivitiesOptional), findsWidgets);
        final fields = tester
            .widgetList<TextFormField>(find.byType(TextFormField))
            .toList();
        // Names are the first two controller-backed form fields in this dialog.
        fields.first.controller!.text = 'غرفة بدون نشاط';
        fields[1].controller!.text = 'Room without activity';
        tester
            .widget<AppMultiImagePicker>(find.byType(AppMultiImagePicker))
            .onImagesSelected([
              SelectedImage(
                bytes: Uint8List.fromList([1]),
                name: 'synthetic.png',
              ),
            ]);
        await tester.ensureVisible(
          find.text(
            legacy ? AppStrings.updateStation : AppStrings.createStation,
          ),
        );
        await tester.tap(
          find.text(
            legacy ? AppStrings.updateStation : AppStrings.createStation,
          ),
        );
        await tester.pumpAndSettle();
        if (empty) {
          expect(saved, isNull);
          expect(find.text(AppStrings.roomSpaceTypesUnavailable), findsWidgets);
          expect(find.byType(LinearProgressIndicator), findsNothing);
          verifyNever(() => storage.uploadRoomImages(any(), any(), 'A'));
        } else {
          expect(saved, isNotNull);
          expect(saved!.activityIds, isEmpty);
          expect(saved!.pricingModel, 'per_room_hour');
          expect(saved!.requiresControllers, isFalse);
          expect(saved!.requiresScreen, isFalse);
          expect(saved!.loungeId, 'A');
          expect(saved!.spaceTypeId, legacy ? 'space' : 'open');
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'art_core/theme/play_spot_theme.dart';
import 'art_core/theme/theme_mode_controller.dart';
import 'core/router/app_router.dart';
import 'features/auth/presentation/login/login_cubit.dart';
import 'core/di/di.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    ThemeModeController.instance.load();
    final loginCubit = sl<LoginCubit>();
    loginCubit.checkInitialAuth();
    _appRouter = AppRouter(loginCubit);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final Size designSize;
        if (width < 600) {
          designSize = const Size(390, 844); // Mobile standard
        } else if (width < 1024) {
          designSize = const Size(768, 1024); // Tablet standard
        } else {
          designSize = const Size(1440, 1024); // Desktop standard
        }

        return ScreenUtilInit(
          designSize: designSize,
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return AnimatedBuilder(
              animation: ThemeModeController.instance,
              builder: (context, _) => MaterialApp.router(
                title: 'PlaySpot Dashboard',
                debugShowCheckedModeBanner: false,
                scrollBehavior: const AppScrollBehavior(),
                localizationsDelegates: context.localizationDelegates,
                supportedLocales: context.supportedLocales,
                locale: context.locale,
                theme: PlaySpotTheme.light,
                darkTheme: PlaySpotTheme.dark,
                themeMode: ThemeModeController.instance.mode,
                routerConfig: _appRouter.router,
                builder: (context, child) => DefaultTextHeightBehavior(
                  textHeightBehavior: const TextHeightBehavior(
                    applyHeightToFirstAscent: true,
                    applyHeightToLastDescent: false,
                    leadingDistribution: TextLeadingDistribution.even,
                  ),
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

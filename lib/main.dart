import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import 'core/di/locator.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Locator.init();
  runApp(const AutoPassportApp());
}

class AutoPassportApp extends StatefulWidget {
  const AutoPassportApp({super.key});

  @override
  State<AutoPassportApp> createState() => _AutoPassportAppState();
}

class _AutoPassportAppState extends State<AutoPassportApp>
    with WidgetsBindingObserver {
  late final AppRouter _appRouter;
  late final RouterConfig<Object> _routerConfig;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appRouter = AppRouter();
    _routerConfig = _appRouter.config();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Locator.billingController.syncSubscriptionStatus();
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    Locator.settingsController.syncSystemLanguageIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Locator.themeController;

    return Observer(
      builder: (_) {
        return MaterialApp.router(
          title: 'AutoPassport: Car Service Log',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeController.themeMode,
          locale: themeController.currentLocale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: _routerConfig,
          builder: (context, child) {
            return ColoredBox(
              color: AppColors.darkBackground,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                },
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
        );
      },
    );
  }
}

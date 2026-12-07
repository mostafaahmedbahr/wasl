import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:wasl/core/config/app_config.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/lang_store.dart';
import 'package:wasl/core/responsive/app_screen_util.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/core/theme/app_theme.dart';
import 'package:wasl/features/splash/presentation/views/app_launch.dart';

/// App shell. Screens are added as their features come online.
///
/// Repositories are resolved through `sl` (see `core/di/service_locator.dart`),
/// which `main` configures before `runApp`.
class WaslApp extends StatelessWidget {
  const WaslApp({this.initialLocale, this.langStore, super.key});

  /// The language saved on the device; Arabic when none was chosen.
  final Locale? initialLocale;
  final LangStore? langStore;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LangCubit>(
          create: (_) => LangCubit(
            initial: initialLocale ?? const Locale('ar'),
            store: langStore,
          ),
        ),
      ],
      child: const _WaslAppView(),
    );
  }
}

class _WaslAppView extends StatelessWidget {
  const _WaslAppView();

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LangCubit>().state;

    return AppScreenUtil.init(
      child: MaterialApp(
        // A new key per language throws the whole tree away, so the app
        // starts again from the splash and every screen reloads its data
        // in the new language.
        key: ValueKey(lang.locale.languageCode),
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        locale: lang.locale,
        supportedLocales: AppStrings.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light,
        themeMode: ThemeMode.light,
        builder: (context, child) => Directionality(
          textDirection: lang.direction,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const AppLaunch(),
      ),
    );
  }
}

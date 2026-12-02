import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_config.dart';
import 'core/lang/app_strings.dart';
import 'core/lang/cubit/lang_cubit.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/cubit/theme_cubit.dart';
import 'features/onboarding/presentation/views/onboarding_view.dart';
import 'features/splash/presentation/views/splash_view.dart';

/// App shell. Screens are added as their features come online.
class WaslApp extends StatelessWidget {
  const WaslApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LangCubit>(create: (_) => LangCubit()),
        BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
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
    final theme = context.watch<ThemeCubit>().state;

    return MaterialApp(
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
      darkTheme: AppTheme.dark,
      themeMode: theme.mode,
      builder: (context, child) => Directionality(
        textDirection: lang.direction,
        child: child ?? const SizedBox.shrink(),
      ),
      home: SplashView(nextBuilder: (_) => const OnboardingView()),
    );
  }
}

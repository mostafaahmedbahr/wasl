import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_config.dart';
import 'core/extensions/context_extensions.dart';
import 'core/lang/cubit/lang_cubit.dart';
import 'core/theme/cubit/theme_cubit.dart';
import 'core/theme/wasl_colors.dart';
import 'core/theme/wasl_theme.dart';
import 'core/widgets/wasl_background.dart';
import 'core/widgets/wasl_logo.dart';
import 'features/splash/presentation/views/splash_view.dart';

/// Minimal shell used to preview the splash screen in isolation.
///
/// The full feature tree was removed from this snapshot; this app keeps only
/// the shared language/theme cubits and shows the splash followed by a small
/// preview surface so the transition can be checked on device.
class WaslApp extends StatelessWidget {
  const WaslApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LangCubit>(create: (_) => LangCubit()),
        BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
      ],
      child: const WaslAppView(),
    );
  }
}

class WaslAppView extends StatelessWidget {
  const WaslAppView({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LangCubit>().state;
    final themeMode = context.watch<ThemeCubit>().state.mode;

    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      locale: lang.locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildWaslTheme(),
      darkTheme: buildWaslTheme(brightness: Brightness.dark),
      themeMode: themeMode,
      builder: (context, child) =>
          Directionality(textDirection: lang.direction, child: child!),
      home: const SplashView(nextBuilder: _previewHomeBuilder),
    );
  }
}

Widget _previewHomeBuilder(BuildContext _) => const SplashPreviewHome();

/// Tiny landing surface that proves the hand-off from the splash works.
class SplashPreviewHome extends StatelessWidget {
  const SplashPreviewHome({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      body: WaslBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const WaslLogo(size: 72),
                    const SizedBox(height: 20),
                    Text(
                      strings.coreReady,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: WaslColors.primary,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      strings.splashPreviewHint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: WaslColors.muted),
                    ),
                    const SizedBox(height: 28),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const SplashView(
                            nextBuilder: _previewHomeBuilder,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(strings.splashReplay),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => context.read<LangCubit>().toggle(),
                      child: Text(strings.switchLanguage),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

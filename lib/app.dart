import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/backend/backend_actions.dart';
import 'core/config/app_config.dart';
import 'core/di/dependencies.dart';
import 'core/lang/app_strings.dart';
import 'core/lang/cubit/lang_cubit.dart';
import 'core/theme/cubit/theme_cubit.dart';
import 'core/theme/wasl_colors.dart';
import 'core/theme/wasl_theme.dart';
import 'core/widgets/brand_header.dart';

class WaslApp extends StatelessWidget {
  const WaslApp({required this.dependencies, super.key});

  final Dependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<FirebaseFirestore>.value(value: dependencies.firestore),
        RepositoryProvider<FirebaseAuth>.value(value: dependencies.auth),
        RepositoryProvider<FirebaseFunctions>.value(value: dependencies.functions),
        RepositoryProvider<BackendActions>.value(value: dependencies.backendActions),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LangCubit>(create: (_) => LangCubit()),
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
        ],
        child: const WaslAppView(),
      ),
    );
  }
}

class WaslAppView extends StatelessWidget {
  const WaslAppView({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LangCubit>().state;
    final themeMode = context.watch<ThemeCubit>().state.mode;
    final strings = AppStrings(lang.locale);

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
      builder: (context, child) => Directionality(
        textDirection: lang.direction,
        child: child!,
      ),
      home: FoundationView(strings: strings),
    );
  }
}

class FoundationView extends StatelessWidget {
  const FoundationView({required this.strings, super.key});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.appName),
        actions: [
          IconButton(
            tooltip: strings.switchTheme,
            icon: const Icon(Icons.brightness_6_outlined),
            onPressed: () => context.read<ThemeCubit>().toggle(),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BrandHeader(strings: strings),
                const SizedBox(height: 32),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.cloud_done_outlined,
                                color: WaslColors.primary),
                            const SizedBox(width: 8),
                            Text(strings.firebaseReady),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          strings.coreHint,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: WaslColors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.tonal(
                  onPressed: () => context.read<LangCubit>().toggle(),
                  child: Text(strings.switchLanguage),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

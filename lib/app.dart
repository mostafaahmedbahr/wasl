import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_config.dart';
import 'core/di/dependencies.dart';
import 'core/extensions/context_extensions.dart';
import 'core/lang/cubit/lang_cubit.dart';
import 'core/theme/cubit/theme_cubit.dart';
import 'core/theme/wasl_colors.dart';
import 'core/theme/wasl_theme.dart';
import 'core/widgets/auth_backdrop.dart';
import 'core/widgets/auth_card.dart';
import 'core/widgets/wasl_logo.dart';
import 'features/login/data/models/app_user.dart';
import 'features/login/data/repos/auth_repository.dart';
import 'features/login/presentation/cubit/login_cubit.dart';
import 'features/login/presentation/views/login_view.dart';
import 'features/onboarding/presentation/views/onboarding_view.dart';
import 'features/splash/presentation/views/splash_view.dart';

/// App shell: splash → onboarding → auth gate (login or signed-in home).
class WaslApp extends StatelessWidget {
  const WaslApp({required this.dependencies, super.key});

  final Dependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<AuthMode>.value(
      value: AuthMode(useFirebase: dependencies.useFirebase),
      child: RepositoryProvider<AuthRepository>.value(
        value: dependencies.authRepository,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<LangCubit>(create: (_) => LangCubit()),
            BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
            BlocProvider<LoginCubit>(
              create: (_) => LoginCubit(dependencies.authRepository),
            ),
          ],
          child: WaslAppView(useFirebase: dependencies.useFirebase),
        ),
      ),
    );
  }
}

class WaslAppView extends StatelessWidget {
  const WaslAppView({required this.useFirebase, super.key});

  final bool useFirebase;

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
      home: SplashView(
        nextBuilder: (_) {
          // A restored session goes straight to the app; only first-time
          // visitors need the onboarding carousel.
          if (context.read<LoginCubit>().state.isAuthenticated) {
            return AuthGate(useFirebase: useFirebase);
          }
          return OnboardingView(
            nextBuilder: (_) => AuthGate(useFirebase: useFirebase),
          );
        },
      ),
    );
  }
}

/// Switches between the login surface and the minimal signed-in home.
class AuthGate extends StatelessWidget {
  const AuthGate({required this.useFirebase, super.key});

  final bool useFirebase;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LoginCubit>().state;
    if (state.isAuthenticated) {
      return AuthenticatedHome(user: state.user!, useFirebase: useFirebase);
    }
    return const LoginView();
  }
}

/// Placeholder landing surface until the post-login features are restored.
class AuthenticatedHome extends StatelessWidget {
  const AuthenticatedHome({
    required this.user,
    required this.useFirebase,
    super.key,
  });

  final AppUser user;
  final bool useFirebase;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      backgroundColor: const Color(0xFF04100B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF06130D),
        iconTheme: const IconThemeData(color: WaslColors.accent),
        leading: const Padding(
          padding: EdgeInsetsDirectional.only(start: 12),
          child: WaslLogo(size: 32),
        ),
        title: Text(
          strings.appName,
          style: const TextStyle(color: Color(0xFFFFF7E4)),
        ),
        actions: [
          IconButton(
            tooltip: strings.signOut,
            icon: const Icon(Icons.logout_outlined),
            onPressed: () => context.read<LoginCubit>().signOut(),
          ),
        ],
      ),
      body: AuthBackdrop(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: WaslLogo(size: 72)),
                  const SizedBox(height: 28),
                  AuthCard(
                    child: Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cloud_done_outlined,
                              color: WaslColors.secondary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              useFirebase
                                  ? strings.firebaseReady
                                  : strings.demoReady,
                              style: const TextStyle(
                                color: Color(0xB8D7E3D6),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          strings.welcome,
                          style: const TextStyle(
                            color: Color(0xFFFFF7E4),
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user.displayName ?? user.email,
                          style: const TextStyle(
                            color: Color(0xFFFFF7E4),
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${strings.signedInAs} ${strings.roleLabel(user.roleBackendValue)}',
                          style: const TextStyle(
                            color: Color(0xB8D7E3D6),
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          strings.coreHint,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xAFD7E3D6),
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/config/app_config.dart';
import 'core/di/dependencies.dart';
import 'core/lang/cubit/lang_cubit.dart';
import 'core/theme/cubit/theme_cubit.dart';
import 'core/theme/wasl_theme.dart';
import 'core/theme/wasl_colors.dart';
import 'features/login/data/repos/auth_repository.dart';
import 'features/login/presentation/cubit/login_cubit.dart';
import 'features/login/presentation/views/login_view.dart';
import 'features/onboarding/presentation/views/onboarding_view.dart';
 import 'features/splash/presentation/views/splash_view.dart';

/// App shell: splash → onboarding → auth gate → donor or organization layout.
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
              // Restore the persisted session before the splash hands off.
              lazy: false,
            ),
          ],
          child: const WaslAppView(),
        ),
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
            return const AuthGate();
          }
          return const OnboardingView(nextBuilder: _authGate);
        },
      ),
    );
  }

  static Widget _authGate(_) => const AuthGate();
}

/// Switches between the login surface and the role-specific workspace.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LoginCubit>().state;
    if (!state.isAuthenticated) {
      return const LoginView();
    }

    // The donor/org workspace shells land in their own feature slices.
    // Until they mount, keep an authenticated user on the dark auth canvas
    // instead of rendering an empty/black surface.
    return Scaffold(
      backgroundColor: WaslColors.authBackground,
      body: const SizedBox.shrink(),
    );
  }
}

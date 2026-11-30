import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
import 'core/widgets/brand_header.dart';
import 'core/widgets/wasl_background.dart';
import 'features/login/data/models/app_user.dart';
import 'features/login/data/repos/auth_repository.dart';
import 'features/login/presentation/cubit/login_cubit.dart';
import 'features/login/presentation/states/login_state.dart';
import 'features/login/presentation/views/login_view.dart';
import 'features/organizations/data/repos/membership_repository.dart';
import 'features/splash/presentation/views/splash_view.dart';
import 'features/onboarding/data/repos/onboarding_repository.dart';
import 'features/onboarding/presentation/views/onboarding_gate.dart';
import 'features/onboarding/presentation/views/onboarding_view.dart';
import 'features/organizations/data/repos/organization_repository.dart';
import 'features/organizations/presentation/cubit/organizations_cubit.dart';
import 'features/organizations/presentation/views/organizations_view.dart';

class WaslApp extends StatelessWidget {
  const WaslApp({required this.dependencies, super.key});

  final Dependencies dependencies;

  @override
  Widget build(BuildContext context) {
    final repositoryProviders = <RepositoryProvider>[
      RepositoryProvider<AuthRepository>.value(
        value: dependencies.authRepository,
      ),
      RepositoryProvider<OrganizationRepository>.value(
        value: dependencies.organizationRepository,
      ),
      RepositoryProvider<MembershipRepository>.value(
        value: dependencies.membershipRepository,
      ),
      RepositoryProvider<OnboardingRepository>.value(
        value: dependencies.onboardingRepository,
      ),
    ];

    if (dependencies.useFirebase) {
      repositoryProviders.addAll([
        RepositoryProvider<FirebaseFirestore>.value(
          value: dependencies.firestore!,
        ),
        RepositoryProvider<FirebaseAuth>.value(value: dependencies.auth!),
      ]);
    }

    return MultiRepositoryProvider(
      providers: repositoryProviders,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LangCubit>(create: (_) => LangCubit()),
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
          BlocProvider<LoginCubit>(
            create: (_) => LoginCubit(dependencies.authRepository),
          ),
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
        nextBuilder: (_) => OnboardingGate(
          onboardingBuilder: (_) =>
              OnboardingView(nextBuilder: (_) => const AuthGate()),
          homeBuilder: (_) => const AuthGate(),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LoginCubit>().state;
    if (state.status == LoginStatus.authenticated && state.user != null) {
      return AuthenticatedHome(user: state.user!);
    }
    return const LoginView();
  }
}

class AuthenticatedHome extends StatelessWidget {
  const AuthenticatedHome({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(strings.appName),
        actions: [
          IconButton(
            tooltip: strings.signOut,
            icon: const Icon(Icons.logout_outlined),
            onPressed: () => context.read<LoginCubit>().signOut(),
          ),
        ],
      ),
      body: WaslBackground(
        child: Center(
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
                              const Icon(
                                Icons.cloud_done_outlined,
                                color: WaslColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                AppConfig.useFirebase
                                    ? strings.firebaseReady
                                    : strings.demoReady,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            strings.welcome,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(user.displayName ?? user.email),
                          const SizedBox(height: 4),
                          Text(
                            '${strings.signedInAs} ${strings.roleLabel(user.roleBackendValue)}',
                            style: TextStyle(color: WaslColors.muted),
                          ),
                          const SizedBox(height: 12),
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
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (routeContext) =>
                            BlocProvider<OrganizationsCubit>(
                              create: (_) => OrganizationsCubit(
                                organizations: routeContext
                                    .read<OrganizationRepository>(),
                                memberships: routeContext
                                    .read<MembershipRepository>(),
                                auth: routeContext.read<AuthRepository>(),
                              ),
                              child: const OrganizationsView(),
                            ),
                      ),
                    ),
                    icon: const Icon(Icons.apartment_outlined),
                    label: Text(strings.openOrganizations),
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

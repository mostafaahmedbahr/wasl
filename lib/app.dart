import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/app_config.dart';
import 'core/di/dependencies.dart';
import 'core/theme/wasl_theme.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/sign_in.dart';
import 'features/auth/domain/usecases/sign_out.dart';
import 'features/auth/domain/usecases/watch_auth.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/organizations/domain/repositories/membership_repository.dart';
import 'features/organizations/domain/repositories/organization_repository.dart';
import 'features/audit/domain/repositories/audit_repository.dart';
import 'features/organizations/presentation/cubit/organizations_cubit.dart';
import 'features/organizations/presentation/pages/workspace_page.dart';

class WaslApp extends StatelessWidget {
  const WaslApp({required this.dependencies, super.key});

  final Dependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: dependencies.authRepository),
        RepositoryProvider<OrganizationRepository>.value(
          value: dependencies.organizationRepository,
        ),
        RepositoryProvider<MembershipRepository>.value(
          value: dependencies.membershipRepository,
        ),
        RepositoryProvider<AuditRepository>.value(value: dependencies.auditRepository),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: buildWaslTheme(),
        home: BlocProvider<AuthCubit>(
          create: (context) {
            final repository = context.read<AuthRepository>();
            final cubit = AuthCubit(
              signIn: SignIn(repository),
              watchAuth: WatchAuth(repository),
              signOut: SignOut(repository),
            );
            cubit.start();
            return cubit;
          },
          child: const AuthGate(),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          return BlocProvider<OrganizationsCubit>(
            create: (_) {
              final cubit = OrganizationsCubit(
                organizations: context.read<OrganizationRepository>(),
                memberships: context.read<MembershipRepository>(),
                audit: context.read<AuditRepository>(),
                auth: context.read<AuthRepository>(),
              );
              cubit.watchWorkspace(state.user.orgId ?? 'o-1');
              return cubit;
            },
            child: WorkspacePage(user: state.user),
          );
        }
        return const LoginPage();
      },
    );
  }
}

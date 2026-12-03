import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/core/theme/cubit/theme_cubit.dart';
import 'package:wasl/features/forgot_password/data/models/password_reset_request.dart';
import 'package:wasl/features/forgot_password/data/repos/reset_password_repository.dart';
import 'package:wasl/features/login/data/models/login_credentials.dart';
import 'package:wasl/features/login/data/repos/login_repository.dart';
import 'package:wasl/features/register/data/models/registration_draft.dart';
import 'package:wasl/features/register/data/repos/register_repository.dart';

/// In-memory fakes for every auth feature, backed by one shared session.
class FakeAuthRepository
    implements LoginRepository, RegisterRepository, ResetPasswordRepository {
  FakeAuthRepository({this.session, this.errorCode});

  AppUser? session;
  String? errorCode;

  int signInCalls = 0;
  int registerCalls = 0;
  int resetCalls = 0;
  bool signedOut = false;
  String? resetEmail;
  RegistrationDraft? lastDraft;

  @override
  Future<AppUser?> currentUser() async => session;

  @override
  Future<AppUser> signIn(LoginCredentials credentials) async {
    signInCalls++;
    final failure = errorCode;
    if (failure != null) throw AuthFailure(failure);

    session = AppUser(
      uid: 'uid-1',
      email: credentials.normalizedEmail,
      displayName: 'سارة أحمد',
      accountType: AccountType.donor,
      governorate: 'cairo',
    );
    return session!;
  }

  @override
  Future<AppUser> register(RegistrationDraft draft) async {
    registerCalls++;
    lastDraft = draft;
    final failure = errorCode;
    if (failure != null) throw AuthFailure(failure);

    session = AppUser(
      uid: 'uid-1',
      email: draft.normalizedEmail,
      displayName: draft.displayName,
      accountType: draft.accountType,
      governorate: draft.governorate,
      organizationStatus: draft.isCharity ? 'pending' : null,
    );
    return session!;
  }

  @override
  Future<void> sendPasswordReset(PasswordResetRequest request) async {
    resetCalls++;
    resetEmail = request.normalizedEmail;
    final failure = errorCode;
    if (failure != null) throw AuthFailure(failure);
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
    session = null;
  }
}

/// Bilingual, Arabic-first test shell matching the real app shell.
///
/// [repositories] supplies the shared fake to the provider tree so screens can
/// navigate to each other (for example login → forgot password).
Widget authTestApp(Widget child, {FakeAuthRepository? repositories}) {
  final fake = repositories ?? FakeAuthRepository();

  return MultiRepositoryProvider(
    providers: [
      RepositoryProvider<LoginRepository>.value(value: fake),
      RepositoryProvider<RegisterRepository>.value(value: fake),
      RepositoryProvider<ResetPasswordRepository>.value(value: fake),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider<LangCubit>(create: (_) => LangCubit()),
        BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
      ],
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppStrings.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: child,
      ),
    ),
  );
}

Future<void> pumpAuthApp(
  WidgetTester tester,
  Widget child, {
  FakeAuthRepository? repositories,
}) async {
  await tester.pumpWidget(authTestApp(child, repositories: repositories));
  await tester.pumpAndSettle();
}

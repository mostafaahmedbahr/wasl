import 'package:flutter/material.dart';
import 'package:wasl/features/activity_log/data/repos_impl/unavailable_activity_log_repository.dart';
import 'package:wasl/features/activity_log/data/repos/activity_log_repository.dart';
import 'package:wasl/features/staff/data/repos_impl/unavailable_staff_repository.dart';
import 'package:wasl/features/staff/data/repos/staff_repository.dart';
import 'package:wasl/features/staff/data/repos/staff_password_repository.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/location/data/models/device_location.dart';
import 'package:wasl/core/location/data/repos/location_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/responsive/app_screen_util.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/core/services/onboarding_store.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/notifications/data/services/case_completion_push.dart';
import 'package:wasl/core/notifications/data/services/push_tokens.dart';
import 'package:wasl/core/services/link_opener.dart';
import 'package:wasl/core/services/phone_dialer.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/core/theme/app_theme.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';
import 'package:wasl/features/admin/data/repos_impl/unavailable_admin_repository.dart';
import 'package:wasl/features/add_new_case/data/repos_impl/unavailable_add_new_case_repository.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';
import 'package:wasl/features/case_details/data/repos_impl/unavailable_case_details_repository.dart';
import 'package:wasl/features/cases/data/repos/cases_repository.dart';
import 'package:wasl/features/cases/data/repos_impl/unavailable_cases_repository.dart';
import 'package:wasl/core/cases/data/repos/org_cases_repository.dart';
import 'package:wasl/core/cases/data/repos_impl/unavailable_org_cases_repository.dart';
import 'package:wasl/core/cases/data/services/org_cases_store.dart';
import 'package:wasl/core/notifications/data/repos/activity_repository.dart';
import 'package:wasl/core/notifications/data/repos_impl/unavailable_activity_repository.dart';
import 'package:wasl/core/notifications/data/services/notification_store.dart';
import 'package:wasl/core/notifications/data/services/system_notifier.dart';
import 'package:wasl/core/cases/data/services/live_public_cases.dart';
import 'package:wasl/features/home/data/repos/home_repository.dart';
import 'package:wasl/features/home/data/repos_impl/unavailable_home_repository.dart';
import 'package:wasl/features/aid_records/data/repos/aid_records_repository.dart';
import 'package:wasl/features/aid_records/data/repos_impl/unavailable_aid_records_repository.dart';
import 'package:wasl/features/donate/data/repos/donate_repository.dart';
import 'package:wasl/features/donate/data/repos_impl/unavailable_donate_repository.dart';
import 'package:wasl/features/donations/data/repos/donations_repository.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';
import 'package:wasl/features/public_cases/data/repos_impl/unavailable_public_cases_repository.dart';
import 'package:wasl/features/publish_case/data/repos/publish_case_repository.dart';
import 'package:wasl/features/publish_case/data/repos_impl/unavailable_publish_case_repository.dart';
import 'package:wasl/features/donations/data/repos_impl/unavailable_donations_repository.dart';
import 'package:wasl/features/forgot_password/data/models/password_reset_request.dart';
import 'package:wasl/features/forgot_password/data/repos/reset_password_repository.dart';
import 'package:wasl/core/edit_requests/data/repos/edit_requests_repository.dart';
import 'package:wasl/core/edit_requests/data/repos_impl/unavailable_edit_requests_repository.dart';
import 'package:wasl/core/edit_requests/data/services/identity_lookup_backfill.dart';
import 'package:wasl/features/dashboard/data/repos/dashboard_funding_repository.dart';
import 'package:wasl/features/dashboard/data/repos_impl/unavailable_dashboard_funding_repository.dart';
import 'package:wasl/features/reports/data/models/report_workbook.dart';
import 'package:wasl/features/reports/data/repos/report_export_repository.dart';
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

/// Replaces every auth repository in the service locator with [fake], so
/// screens that resolve their dependencies through `sl` (for example login →
/// forgot password navigation) share one in-memory session.
void registerAuthFakes(FakeAuthRepository fake) {
  sl.allowReassignment = true;
  sl
    ..registerSingleton<LoginRepository>(fake)
    ..registerSingleton<RegisterRepository>(fake)
    ..registerSingleton<ResetPasswordRepository>(fake)
    ..registerSingleton<AddNewCaseRepository>(
      const UnavailableAddNewCaseRepository(),
    )
    ..registerSingleton<ImageUploader>(const CloudinaryService())
    ..registerSingleton<OrganizationImageUploader>(const CloudinaryService())
    ..registerSingleton<LocationRepository>(FakeLocationRepository())
    ..registerSingleton<AdminRepository>(const UnavailableAdminRepository())
    ..registerSingleton<PhoneDialer>(FakePhoneDialer())
    ..registerSingleton<LinkOpener>(FakeLinkOpener())
    ..registerSingleton<PushTokenRegistry>(const NoopPushTokenRegistry())
    ..registerSingleton<CaseCompletionPush>(FakeCaseCompletionPush())
    ..registerSingleton<OnboardingStore>(MemoryOnboardingStore())
    ..registerSingleton<CasesRepository>(const UnavailableCasesRepository())
    ..registerSingleton<OrgCasesRepository>(
      const UnavailableOrgCasesRepository(),
    )
    ..registerSingleton<OrgCasesStore>(
      OrgCasesStore(const UnavailableOrgCasesRepository()),
    )
    ..registerSingleton<ActivityRepository>(
      const UnavailableActivityRepository(),
    )
    ..registerSingleton<NotificationStore>(MemoryNotificationStore())
    ..registerSingleton<SystemNotifier>(const NoopSystemNotifier())
    ..registerSingleton<DonationsRepository>(
      const UnavailableDonationsRepository(),
    )
    ..registerSingleton<PublishCaseRepository>(
      const UnavailablePublishCaseRepository(),
    )
    ..registerSingleton<PublicCasesRepository>(
      const UnavailablePublicCasesRepository(),
    )
    ..registerSingleton<DonateRepository>(const UnavailableDonateRepository())
    ..registerSingleton<LivePublicCases>(const UnavailableLivePublicCases())
    ..registerSingleton<HomeRepository>(const UnavailableHomeRepository())
    ..registerSingleton<AidRecordsRepository>(
      const UnavailableAidRecordsRepository(),
    )
    ..registerSingleton<CaseDetailsRepository>(
      const UnavailableCaseDetailsRepository(),
    )
    ..registerSingleton<ReportExportRepository>(NoopReportExporter())
    ..registerSingleton<DashboardFundingRepository>(
      const UnavailableDashboardFundingRepository(),
    )
    ..registerSingleton<EditRequestsRepository>(
      const UnavailableEditRequestsRepository(),
    )
    ..registerSingleton<IdentityLookupBackfill>(
      const NoopIdentityLookupBackfill(),
    )
    ..registerSingleton<StaffRepository>(const UnavailableStaffRepository())
    ..registerSingleton<ActivityLogRepository>(
      const UnavailableActivityLogRepository(),
    )
    ..registerSingleton<StaffPasswordRepository>(
      const UnavailableStaffRepository(),
    );
}

/// Records exported workbooks instead of opening the share sheet.
class NoopReportExporter implements ReportExportRepository {
  final List<ReportWorkbook> exported = [];

  @override
  Future<void> exportAndShare(ReportWorkbook workbook) async {
    exported.add(workbook);
  }
}

/// Records dialled numbers; [opens] decides what [dial] reports.
class FakeCaseCompletionPush implements CaseCompletionPush {
  final List<String> notified = [];

  @override
  Future<int> notifyDonors(HouseholdCase item, {String caseTitle = ''}) async {
    notified.add(item.id);
    return 1;
  }
}

class FakeLinkOpener implements LinkOpener {
  FakeLinkOpener({this.opens = true});

  bool opens;
  final List<Uri> opened = [];

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return opens;
  }
}

class FakePhoneDialer implements PhoneDialer {
  FakePhoneDialer({this.opens = true});

  bool opens;
  final List<String> dialled = [];

  @override
  Future<bool> dial(String phone) async {
    dialled.add(phone);
    return opens;
  }
}

/// Scriptable location source: returns [location] or throws [error].
class FakeLocationRepository implements LocationRepository {
  FakeLocationRepository({this.location, this.error});

  DeviceLocation? location;
  LocationFailure? error;
  int appSettingsOpened = 0;
  int locationSettingsOpened = 0;

  @override
  Future<DeviceLocation> currentLocation({required bool isArabic}) async {
    final failure = error;
    if (failure != null) throw failure;
    return location ??
        const DeviceLocation(latitude: 30.0444, longitude: 31.2357);
  }

  @override
  Future<bool> openAppSettings() async {
    appSettingsOpened++;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    locationSettingsOpened++;
    return true;
  }
}

/// Bilingual, Arabic-first test shell matching the real app shell.
///
/// [repositories] is registered in the service locator so screens can
/// navigate to each other (for example login → forgot password).
Widget authTestApp(Widget child, {FakeAuthRepository? repositories}) {
  registerAuthFakes(repositories ?? FakeAuthRepository());

  return MultiBlocProvider(
    providers: [BlocProvider<LangCubit>(create: (_) => LangCubit())],
    child: AppScreenUtil.init(
      child: MaterialApp(
        theme: AppTheme.light,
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

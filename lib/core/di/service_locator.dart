import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_it/get_it.dart';

import 'package:wasl/features/abuse_reports/data/repos/abuse_reports_repository.dart';
import 'package:wasl/features/abuse_reports/data/repos_impl/firebase_abuse_reports_repository.dart';
import 'package:wasl/features/abuse_reports/data/repos_impl/unavailable_abuse_reports_repository.dart';
import 'package:wasl/features/activity_log/data/repos_impl/unavailable_activity_log_repository.dart';
import 'package:wasl/features/activity_log/data/repos_impl/firebase_activity_log_repository.dart';
import 'package:wasl/features/activity_log/data/repos/activity_log_repository.dart';
import 'package:wasl/features/staff/data/repos_impl/unavailable_staff_repository.dart';
import 'package:wasl/features/staff/data/repos_impl/firebase_staff_repository.dart';
import 'package:wasl/features/staff/data/repos_impl/firebase_staff_password_repository.dart';
import 'package:wasl/features/staff/data/repos/staff_repository.dart';
import 'package:wasl/features/staff/data/repos/staff_password_repository.dart';
import 'package:wasl/core/cases/data/services/case_change_notifier.dart';
import 'package:wasl/core/cases/data/services/live_public_cases.dart';
import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/cases/data/repos/org_cases_repository.dart';
import 'package:wasl/core/cases/data/repos_impl/firebase_org_cases_repository.dart';
import 'package:wasl/core/cases/data/repos_impl/unavailable_org_cases_repository.dart';
import 'package:wasl/core/cases/data/services/org_cases_store.dart';
import 'package:wasl/core/notifications/data/repos/activity_repository.dart';
import 'package:wasl/core/notifications/data/repos_impl/firebase_activity_repository.dart';
import 'package:wasl/core/notifications/data/repos_impl/unavailable_activity_repository.dart';
import 'package:wasl/core/notifications/data/services/notification_store.dart';
import 'package:wasl/core/notifications/data/services/system_notifier.dart';
import 'package:wasl/core/edit_requests/data/repos/edit_requests_repository.dart';
import 'package:wasl/core/edit_requests/data/repos_impl/firebase_edit_requests_repository.dart';
import 'package:wasl/core/edit_requests/data/repos_impl/unavailable_edit_requests_repository.dart';
import 'package:wasl/core/edit_requests/data/services/identity_lookup_backfill.dart';
import 'package:wasl/features/dashboard/data/repos/dashboard_funding_repository.dart';
import 'package:wasl/features/dashboard/data/repos_impl/firebase_dashboard_funding_repository.dart';
import 'package:wasl/features/dashboard/data/repos_impl/unavailable_dashboard_funding_repository.dart';
import 'package:wasl/features/org_profile/data/repos/org_profile_repository.dart';
import 'package:wasl/features/org_profile/data/repos_impl/firebase_org_profile_repository.dart';
import 'package:wasl/features/org_profile/data/repos_impl/unavailable_org_profile_repository.dart';
import 'package:wasl/core/in_kind/data/services/in_kind_org.dart';
import 'package:wasl/features/in_kind/data/repos/in_kind_repository.dart';
import 'package:wasl/features/in_kind/data/repos_impl/firebase_in_kind_repository.dart';
import 'package:wasl/features/in_kind/data/repos_impl/unavailable_in_kind_repository.dart';
import 'package:wasl/core/location/data/repos/location_repository.dart';
import 'package:wasl/core/location/data/repos_impl/device_location_repository.dart';
import 'package:wasl/core/security/national_id_hasher.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/core/services/onboarding_store.dart';
import 'package:wasl/core/notifications/data/services/case_completion_push.dart';
import 'package:wasl/core/notifications/data/services/push_sender.dart';
import 'package:wasl/core/notifications/data/services/push_tokens.dart';
import 'package:wasl/core/services/link_opener.dart';
import 'package:wasl/core/services/phone_dialer.dart';
import 'package:wasl/features/reports/data/repos/report_export_repository.dart';
import 'package:wasl/features/reports/data/repos_impl/excel_report_export_repository.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';
import 'package:wasl/features/case_details/data/repos_impl/firebase_case_details_repository.dart';
import 'package:wasl/features/case_details/data/repos_impl/unavailable_case_details_repository.dart';
import 'package:wasl/features/cases/data/repos/cases_repository.dart';
import 'package:wasl/features/cases/data/repos_impl/firebase_cases_repository.dart';
import 'package:wasl/features/cases/data/repos_impl/unavailable_cases_repository.dart';
import 'package:wasl/features/aid_records/data/repos/aid_records_repository.dart';
import 'package:wasl/features/aid_records/data/repos_impl/firebase_aid_records_repository.dart';
import 'package:wasl/features/aid_records/data/repos_impl/unavailable_aid_records_repository.dart';
import 'package:wasl/features/donate/data/repos/donate_repository.dart';
import 'package:wasl/features/donate/data/repos_impl/firebase_donate_repository.dart';
import 'package:wasl/features/donate/data/repos_impl/unavailable_donate_repository.dart';
import 'package:wasl/features/donations/data/repos/donations_repository.dart';
import 'package:wasl/features/donations/data/repos_impl/firebase_donations_repository.dart';
import 'package:wasl/features/donations/data/repos_impl/unavailable_donations_repository.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';
import 'package:wasl/features/home/data/repos/home_repository.dart';
import 'package:wasl/features/home/data/repos_impl/firebase_home_repository.dart';
import 'package:wasl/features/home/data/repos_impl/unavailable_home_repository.dart';
import 'package:wasl/features/admin/data/repos_impl/firebase_admin_repository.dart';
import 'package:wasl/features/admin/data/repos_impl/unavailable_admin_repository.dart';
import 'package:wasl/features/add_new_case/data/repos_impl/firebase_add_new_case_repository.dart';
import 'package:wasl/features/add_new_case/data/repos_impl/unavailable_add_new_case_repository.dart';
import 'package:wasl/features/forgot_password/data/repos/reset_password_repository.dart';
import 'package:wasl/features/forgot_password/data/repos_impl/firebase_reset_password_repository.dart';
import 'package:wasl/features/forgot_password/data/repos_impl/unavailable_reset_password_repository.dart';
import 'package:wasl/features/login/data/repos/login_repository.dart';
import 'package:wasl/features/login/data/repos_impl/firebase_login_repository.dart';
import 'package:wasl/features/login/data/repos_impl/unavailable_login_repository.dart';
import 'package:wasl/features/register/data/repos/register_repository.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';
import 'package:wasl/features/public_cases/data/repos_impl/firebase_public_cases_repository.dart';
import 'package:wasl/features/public_cases/data/repos_impl/unavailable_public_cases_repository.dart';
import 'package:wasl/features/publish_case/data/repos/publish_case_repository.dart';
import 'package:wasl/features/publish_case/data/repos_impl/firebase_publish_case_repository.dart';
import 'package:wasl/features/publish_case/data/repos_impl/unavailable_publish_case_repository.dart';
import 'package:wasl/features/register/data/repos_impl/firebase_register_repository.dart';
import 'package:wasl/features/register/data/repos_impl/unavailable_register_repository.dart';

/// Global service locator. Views resolve their repositories here unless a
/// test injects one explicitly through the view constructor.
final GetIt sl = GetIt.instance;

/// Registers every service and repository once at startup.
///
/// When [firebaseReady] is false (or the Firebase SDK refuses to hand out an
/// instance) each repository falls back to its `Unavailable*` adapter, so the
/// app still launches and auth surfaces show a localized "not configured"
/// error instead of crashing.
Future<void> setupServiceLocator({required bool firebaseReady}) async {
  await sl.reset();

  sl.registerLazySingleton<CloudinaryService>(() => const CloudinaryService());
  sl.registerLazySingleton<ImageUploader>(() => sl<CloudinaryService>());
  sl.registerLazySingleton<OrganizationImageUploader>(
    () => sl<CloudinaryService>(),
  );

  sl.registerLazySingleton<NationalIdHasher>(NationalIdHasher.new);
  sl.registerLazySingleton<OnboardingStore>(
    () => const SharedPreferencesOnboardingStore(),
  );
  sl.registerLazySingleton<PhoneDialer>(() => const UrlLauncherPhoneDialer());
  sl.registerLazySingleton<LinkOpener>(() => const UrlLauncherLinkOpener());
  sl.registerLazySingleton<CaseChangeNotifier>(CaseChangeNotifier.new);
  sl.registerLazySingleton<NotificationStore>(
    () => const SharedPreferencesNotificationStore(),
  );
  sl.registerLazySingleton<SystemNotifier>(LocalSystemNotifier.new);
  sl.registerLazySingleton<ReportExportRepository>(
    () => const ExcelReportExportRepository(),
  );
  sl.registerLazySingleton<LocationRepository>(
    () => const DeviceLocationRepository(),
  );

  final firebase = firebaseReady ? _resolveFirebase() : null;
  if (firebase != null) {
    sl.registerSingleton<FirebaseAuth>(firebase.auth);
    sl.registerSingleton<FirebaseFirestore>(firebase.firestore);
    _registerFirebaseRepositories();
  } else {
    _registerUnavailableRepositories();
  }

  // One shared copy of the organization's cases for the dashboard and
  // reports; it patches single cases as CaseChangeNotifier reports them.
  sl.registerLazySingleton<OrgCasesStore>(
    () => OrgCasesStore(
      sl<OrgCasesRepository>(),
      changes: sl<CaseChangeNotifier>().changes,
    ),
  );
}

({FirebaseAuth auth, FirebaseFirestore firestore})? _resolveFirebase() {
  try {
    return (auth: FirebaseAuth.instance, firestore: FirebaseFirestore.instance);
  } catch (_) {
    return null;
  }
}

void _registerFirebaseRepositories() {
  sl.registerLazySingleton<LoginRepository>(
    () => FirebaseLoginRepository(sl<FirebaseAuth>(), sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<RegisterRepository>(
    () =>
        FirebaseRegisterRepository(sl<FirebaseAuth>(), sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<ResetPasswordRepository>(
    () => FirebaseResetPasswordRepository(sl<FirebaseAuth>()),
  );
  sl.registerLazySingleton<CaseOrgResolver>(
    () => CaseOrgResolver(sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<InKindOrgResolver>(
    () => InKindOrgResolver(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<CaseOrgResolver>(),
    ),
  );
  sl.registerLazySingleton<InKindRepository>(
    () => FirebaseInKindRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<InKindOrgResolver>(),
      sl<ImageUploader>(),
    ),
  );
  sl.registerLazySingleton<AdminRepository>(
    () => FirebaseAdminRepository(sl<FirebaseAuth>(), sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<AbuseReportsRepository>(
    () => FirebaseAbuseReportsRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
    ),
  );
  sl.registerLazySingleton<OrgCasesRepository>(
    () => FirebaseOrgCasesRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<CaseOrgResolver>(),
    ),
  );
  sl.registerLazySingleton<CasesRepository>(
    () => FirebaseCasesRepository(sl<OrgCasesRepository>()),
  );
  sl.registerLazySingleton<PushSender>(FcmPushSender.new);
  sl.registerLazySingleton<PushTokenRegistry>(
    () => FirebasePushTokenRegistry(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      FirebaseMessaging.instance,
    ),
  );
  sl.registerLazySingleton<CaseCompletionPush>(
    () => FirebaseCaseCompletionPush(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<CaseOrgResolver>(),
      sl<PushSender>(),
    ),
  );
  sl.registerLazySingleton<ActivityRepository>(
    () => FirebaseActivityRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<CaseOrgResolver>(),
      sl<InKindOrgResolver>(),
    ),
  );
  sl.registerLazySingleton<OrgProfileRepository>(
    () => FirebaseOrgProfileRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<ImageUploader>(),
    ),
  );
  sl.registerLazySingleton<PublishCaseRepository>(
    () => FirebasePublishCaseRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<CaseOrgResolver>(),
    ),
  );
  sl.registerLazySingleton<PublicCasesRepository>(
    () => FirebasePublicCasesRepository(sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<LivePublicCases>(
    () => FirebaseLivePublicCases(sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<HomeRepository>(
    () => FirebaseHomeRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<LivePublicCases>(),
    ),
  );
  sl.registerLazySingleton<AidRecordsRepository>(
    () => FirebaseAidRecordsRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<ImageUploader>(),
    ),
  );
  sl.registerLazySingleton<DonateRepository>(
    () => FirebaseDonateRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<ImageUploader>(),
    ),
  );
  sl.registerLazySingleton<DonationsRepository>(
    () => FirebaseDonationsRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<CaseOrgResolver>(),
      sl<CaseChangeNotifier>(),
    ),
  );
  sl.registerLazySingleton<DashboardFundingRepository>(
    () => FirebaseDashboardFundingRepository(sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<EditRequestsRepository>(
    () => FirebaseEditRequestsRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<CaseOrgResolver>(),
    ),
  );
  sl.registerLazySingleton<IdentityLookupBackfill>(
    () => FirebaseIdentityLookupBackfill(sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<StaffRepository>(
    () => FirebaseStaffRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<CaseOrgResolver>(),
    ),
  );
  sl.registerLazySingleton<ActivityLogRepository>(
    () => FirebaseActivityLogRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<CaseOrgResolver>(),
      sl<OrgCasesStore>(),
    ),
  );
  sl.registerLazySingleton<StaffPasswordRepository>(
    () => FirebaseStaffPasswordRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
    ),
  );
  sl.registerLazySingleton<CaseDetailsRepository>(
    () => FirebaseCaseDetailsRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<CaseChangeNotifier>(),
    ),
  );
  sl.registerLazySingleton<AddNewCaseRepository>(
    () => FirebaseAddNewCaseRepository(
      sl<FirebaseAuth>(),
      sl<FirebaseFirestore>(),
      sl<NationalIdHasher>(),
      sl<CaseOrgResolver>(),
      sl<CaseChangeNotifier>(),
    ),
  );
}

void _registerUnavailableRepositories() {
  sl.registerLazySingleton<InKindRepository>(
    () => const UnavailableInKindRepository(),
  );
  sl.registerLazySingleton<LoginRepository>(
    () => const UnavailableLoginRepository(),
  );
  sl.registerLazySingleton<RegisterRepository>(
    () => const UnavailableRegisterRepository(),
  );
  sl.registerLazySingleton<ResetPasswordRepository>(
    () => const UnavailableResetPasswordRepository(),
  );
  sl.registerLazySingleton<CasesRepository>(
    () => const UnavailableCasesRepository(),
  );
  sl.registerLazySingleton<OrgCasesRepository>(
    () => const UnavailableOrgCasesRepository(),
  );
  sl.registerLazySingleton<OrgProfileRepository>(
    () => const UnavailableOrgProfileRepository(),
  );
  sl.registerLazySingleton<ActivityRepository>(
    () => const UnavailableActivityRepository(),
  );
  sl.registerLazySingleton<PushTokenRegistry>(
    () => const NoopPushTokenRegistry(),
  );
  sl.registerLazySingleton<CaseCompletionPush>(
    () => const NoopCaseCompletionPush(),
  );
  sl.registerLazySingleton<DonationsRepository>(
    () => const UnavailableDonationsRepository(),
  );
  sl.registerLazySingleton<PublishCaseRepository>(
    () => const UnavailablePublishCaseRepository(),
  );
  sl.registerLazySingleton<PublicCasesRepository>(
    () => const UnavailablePublicCasesRepository(),
  );
  sl.registerLazySingleton<LivePublicCases>(
    () => const UnavailableLivePublicCases(),
  );
  sl.registerLazySingleton<HomeRepository>(
    () => const UnavailableHomeRepository(),
  );
  sl.registerLazySingleton<DonateRepository>(
    () => const UnavailableDonateRepository(),
  );
  sl.registerLazySingleton<AidRecordsRepository>(
    () => const UnavailableAidRecordsRepository(),
  );
  sl.registerLazySingleton<CaseDetailsRepository>(
    () => const UnavailableCaseDetailsRepository(),
  );
  sl.registerLazySingleton<DashboardFundingRepository>(
    () => const UnavailableDashboardFundingRepository(),
  );
  sl.registerLazySingleton<EditRequestsRepository>(
    () => const UnavailableEditRequestsRepository(),
  );
  sl.registerLazySingleton<IdentityLookupBackfill>(
    () => const NoopIdentityLookupBackfill(),
  );
  sl.registerLazySingleton<StaffRepository>(
    () => const UnavailableStaffRepository(),
  );
  sl.registerLazySingleton<StaffPasswordRepository>(
    () => const UnavailableStaffRepository(),
  );
  sl.registerLazySingleton<ActivityLogRepository>(
    () => const UnavailableActivityLogRepository(),
  );
  sl.registerLazySingleton<AddNewCaseRepository>(
    () => const UnavailableAddNewCaseRepository(),
  );
  sl.registerLazySingleton<AdminRepository>(
    () => const UnavailableAdminRepository(),
  );
  sl.registerLazySingleton<AbuseReportsRepository>(
    () => const UnavailableAbuseReportsRepository(),
  );
}

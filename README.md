# WASL – وصل

منصة خيرية مركزية تربط الجمعيات والمتبرعين والباحثين الميدانيين بسجل أسر موثوق.
الشعار: **معاً... نصل للخير**

> **الحالة الحالية:** المسار المتاح: `Splash` ← `Onboarding` (3 شرائح برسومات مولّدة محلياً في `assets/images/onboarding_*.png`) ← `Login`. من شاشة الدخول يمكن فتح `Forgot Password` و`Register` (إنشاء حساب متبرع أو جمعية). تسجيل الدخول وإنشاء الحساب يعملان مع **Firebase Auth** افتراضياً.

## الوثائق

التصميم مجمد عند `v1.0`. ابدأ من [فهرس الوثائق](docs/README.md) قبل أي تعديل في الكود.

## التشغيل — Firebase (افتراضي)

```bash
flutter pub get
flutter run
flutter test
flutter analyze
```

المتطلبات قبل التشغيل:

1. ملفات إعداد المنصات (`google-services.json`, `GoogleService-Info.plist`) و`firebase_options.dart`.
   الحد الأدنى لـ iOS هو **15.0** (مطلوب من Firebase iOS SDK 12.19.3).
2. تفعيل مزوّد **Email/Password** في Firebase Console ← Authentication ← Sign-in method.
3. نشر القواعد والفهارس: `firebase deploy --only firestore` (قائمة حالات الجمعية تحتاج فهرس `households: ownerOrgId + createdAt` في `firestore.indexes.json`).
4. إصدار custom claims من Admin SDK: `globalRole` و`orgRoles` و`orgId` — العميل لا يكتبها أبداً. أدوار الجمعية: `ORG_ADMIN`, `REGISTRATION_CLERK`, `SOCIAL_RESEARCHER`, `CASE_REVIEWER`, `AID_OFFICER`, `VIEWER` (القيم القديمة `ORG_STAFF`/`FIELD_RESEARCHER` تُقرأ كـ `REGISTRATION_CLERK`/`SOCIAL_RESEARCHER`). تسجيل حالة يتطلب `orgId` في الـ claims، أو حساب جمعية (`accountType = CHARITY_ORG`) يعمل كجمعية نفسها بمعرّف `uid` الخاص به.
5. تمرير مفتاح تجزئة الرقم القومي: `flutter run --dart-define=WASL_ID_PEPPER=<secret>` (بدونه يرفض التطبيق البحث عن التكرار وحفظ الحالات).
6. رفع شعار الجمعية (اختياري): أنشئ في Cloudinary ← Settings ← Upload ← Upload presets preset بوضع **Unsigned** ومقصور على الصور.
   انسخ `dart_defines.example.json` إلى `dart_defines.json` (غير مرفوع على git) واكتب فيه اسم الـ cloud والـ preset (و`WASL_ID_PEPPER`)، ثم شغّل:
   `flutter run --dart-define-from-file=dart_defines.json`.
   في Android Studio: Run ← Edit Configurations ← main.dart ← Additional run args: `--dart-define-from-file=dart_defines.json`.
   بدون هذه القيم يظهر تنبيه "رفع الشعار غير مُعدّ" تحت الشعار ويكمل التسجيل بدون صورة.

## خصوصية الرقم القومي (حل مؤقت)

لا يُخزَّن الرقم القومي الخام في Firestore. يُخزَّن `nationalIdHash` = HMAC-SHA256 للأرقام الـ14 بعد التطبيع بمفتاح `WASL_ID_PEPPER`، مع `nationalIdLast4` و`nationalIdKeyVersion`، ويتم البحث عن التكرار بالـ hash فقط (`NationalIdHasher` في `lib/core/security`).

> ⚠️ **هذا حل مؤقت من جهة العميل.** التصميم المعتمد في [docs/04-identity-matching.md](docs/04-identity-matching.md) يحسب الـ HMAC داخل Cloud Function بمفتاح في Secret Manager. المفتاح المُمرَّر بـ `--dart-define` موجود داخل التطبيق ويمكن استخراجه، لذلك يجب نقل التجزئة للخادم وتغيير `keyVersion` قبل الإنتاج. أي حالات قديمة تحتوي حقل `nationalId` خام تحتاج ترحيلاً (حساب الـ hash ثم حذف الحقل) عبر Admin SDK.

مسار الدخول: `Splash → Onboarding → Login`، ويمكن فتح `Forgot Password` لإرسال رابط إعادة التعيين عبر Firebase Auth. عند إنشاء حساب جديد يُنشأ credential في Auth ويُكتب ملف `users/{uid}`؛ **لا يحصل الحساب على أي دور إلى أن يعيّنه مدير المنصة عبر custom claims**. بيانات الجمعية المُدخلة أثناء التسجيل تُحفظ داخل ملف المستخدم نفسه (`organizationProfile`) بحالة `pending` لمراجعتها لاحقاً عبر Cloud Function؛ مجموعات `organizations` و`orgMemberships` تبقى للكتابة الموثوقة فقط.

> لا توجد Cloud Functions في هذه النسخة، لذلك لا تتم ترقية الجمعية تلقائياً إلى الدليل العام بعد اعتمادها.

## التشغيل — وضع العرض (اختياري)

لا يحتاج مشروع Firebase. بيانات محلية ثابتة لتجربة المسار كاملاً:

```bash
flutter run --dart-define=WASL_USE_FIREBASE=false
```

حسابات العرض:

| البريد | كلمة المرور | الدور |
|---|---|---|
| `admin@wasl.eg` | `Admin123!` | SUPER_ADMIN — اعتماد الجمعيات |
| `org@wasl.eg` | `Org123!` | ORG_ADMIN — إدارة الفريق |
| `staff@wasl.eg` | `Staff123!` | ORG_STAFF |
| `researcher@wasl.eg` | `Research123!` | FIELD_RESEARCHER |
| `donor@wasl.eg` | `Donor123!` | DONOR |

الاختبارات تعمل دائماً في وضع العرض عبر `Dependencies.init(useFirebase: false)`.

## هيكل الكود

```
lib/
  core/          config, di (get_it), theme, lang, services, error, extensions, widgets
    auth/        AppUser، enums، الأدوار (app_role) والصلاحيات (role_permissions)
    cases/       نماذج الحالة: HouseholdCase، CaseStatus، Need، AidRecord، FieldVisit…
    catalog/     EgyptLocations: محافظة ← مدينة/مركز ← حي (27 محافظة)
    validators/  مدخلات عامة + الرقم القومي والموبايل المصري
    security/    NationalIdHasher (حل مؤقت)
    responsive/  إعداد flutter_screenutil (تصميم 390×844)
    widgets/inputs/ AppTextField، AppDropdownField، AppDateField بنمطين dark/light
  features/
    login/          data(models/repos/repos_impl) + presentation(cubit/states/widgets/views)
    register/       data(models/repos/repos_impl) + presentation(cubit/states/widgets/views)
    forgot_password/data(models/repos/repos_impl) + presentation(cubit/states/widgets/views)
    splash/         presentation/views
    onboarding/     presentation/views + widgets
firestore.rules  قواعد الرفض الافتراضي
firestore.indexes.json  الفهارس المركّبة
test/            اختبارات الدخول والتسجيل وإعادة التعيين والسبلاش والـ onboarding
```

اللوجو داخل التطبيق وأيقونات المنصات مولّدة من `assets/images/w3.jpeg`.

المرحلة 1 تشمل: تسجيل الدخول، اعتماد الجمعية، إدارة أعضاء الجمعية، سجل Audit،
واختبارات رفض لكل قاعدة (متبرع لا يعتمد، جمعية غير معتمدة لا تكتب، عضوية ملغاة بلا صلاحية،
موافقة عبر جمعية أخرى مرفوضة، باحث بلا كتابة نهائية).

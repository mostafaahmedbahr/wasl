# WASL – وصل

منصة خيرية مركزية تربط الجمعيات والمتبرعين والباحثين الميدانيين بسجل أسر موثوق.
الشعار: **معاً... نصل للخير**

> **الحالة الحالية:** نسخة مصغّرة للمعاينة: `Splash` ← `Onboarding` (3 شرائح برسومات مولّدة محلياً في `assets/images/onboarding_*.png`) ← شاشة معاينة بسيطة مع زر إعادة التشغيل. زر تغيير اللغة مخفي؛ التطبيق يبدأ بالعربية. باقي الشاشات محذوفة من commit سابق.

## الوثائق

التصميم مجمد عند `v1.0`. ابدأ من [فهرس الوثائق](docs/README.md) قبل أي تعديل في الكود.

## التشغيل — وضع العرض (افتراضي)

لا يحتاج مشروع Firebase. بيانات محلية ثابتة لتجربة المسار كاملاً:

```bash
flutter pub get
flutter run
flutter test
flutter analyze
```

حسابات العرض:

| البريد | كلمة المرور | الدور |
|---|---|---|
| `admin@wasl.eg` | `Admin123!` | SUPER_ADMIN — اعتماد الجمعيات |
| `org@wasl.eg` | `Org123!` | ORG_ADMIN — إدارة الفريق |
| `staff@wasl.eg` | `Staff123!` | ORG_STAFF |
| `researcher@wasl.eg` | `Research123!` | FIELD_RESEARCHER |
| `donor@wasl.eg` | `Donor123!` | DONOR |

## التشغيل — وضع Firebase (Authentication فقط)

```bash
flutter run --dart-define=WASL_USE_FIREBASE=true
```

المتطلبات قبل التشغيل:

1. ملفات إعداد المنصات (`google-services.json`, `GoogleService-Info.plist`) و`firebase_options.dart`.
   الحد الأدنى لـ iOS هو **15.0** (مطلوب من Firebase iOS SDK 12.19.3).
2. نشر القواعد: `firebase deploy --only firestore:rules`.
3. إصدار custom claims من Admin SDK: `globalRole` و`orgRoles` و`orgId` — العميل لا يكتبها أبداً.

**ملاحظة:** لا توجد Cloud Functions في هذه النسخة. بيانات الجمعيات والفريق محلية (`in-memory`) في وضع العرض ووضع Firebase معاً. القواعد في `firestore.rules` ترفض كل كتابة مباشرة من العميل.

مسار الدخول: `Splash → Login`، ومن شاشة الدخول يمكن فتح `Register` أو `Forgot Password`. في وضع Firebase يتم إنشاء الحساب وإرسال رابط إعادة التعيين عبر Firebase Auth. الحسابات الجديدة تبدأ بدون أدوار إلى أن يعيّنها مدير المنصة عبر custom claims.

## هيكل الكود

```
lib/
  core/          config, di, theme, lang, services, error, extensions, widgets
  features/
    login/          data(models/repos/repos_impl) + presentation(cubit/states/widgets/views)
    register/       presentation(cubit/states/widgets/views) — عبر AuthRepository
    forgot_password/presentation(cubit/states/widgets/views) — عبر AuthRepository
    splash/         presentation/views
    organizations/  data(models/repos/repos_impl) + presentation(cubit/states/widgets/views)
firestore.rules  قواعد الرفض الافتراضي
test/            اختبارات إيجابية وسلبية للصلاحيات
```

اللوجو داخل التطبيق وأيقونات المنصات مولّدة من `assets/images/w3.jpeg`.

المرحلة 1 تشمل: تسجيل الدخول، اعتماد الجمعية، إدارة أعضاء الجمعية، سجل Audit،
واختبارات رفض لكل قاعدة (متبرع لا يعتمد، جمعية غير معتمدة لا تكتب، عضوية ملغاة بلا صلاحية،
موافقة عبر جمعية أخرى مرفوضة، باحث بلا كتابة نهائية).

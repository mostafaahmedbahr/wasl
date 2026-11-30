# WASL – وصل

منصة خيرية مركزية تربط الجمعيات والمتبرعين والباحثين الميدانيين بسجل أسر موثوق.
الشعار: **معاً... نصل للخير**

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

## التشغيل — وضع Firebase

```bash
flutter run --dart-define=WASL_USE_FIREBASE=true
```

المتطلبات قبل التشغيل:

1. ملفات إعداد المنصات (`google-services.json`, `GoogleService-Info.plist`) و`firebase_options.dart`.
2. نشر القواعد والدوال: `firebase deploy --only firestore:rules,functions`.
3. تفعيل App Check (الدوال تشترطه: `enforceAppCheck: true`).
4. إصدار custom claims من Admin SDK: `globalRole` و`orgRoles` و`orgId` — العميل لا يكتبها أبداً.

**قاعدة أمنية:** العميل يقرأ Firestore فقط. كل تعديل يمر عبر Cloud Function تعيد التحقق من الصلاحية وتكتب حدث Audit. القواعد في `firestore.rules` ترفض كل كتابة مباشرة.

## هيكل الكود

```
lib/
  core/        config, theme, l10n, error, di, backend
  features/
    access/       أدوار وصلاحيات ونطاقات (محرك قرار نقي)
    auth/         تسجيل الدخول + Cubit
    organizations/ جمعيات + عضويات + Cubit
    audit/        سجل عمليات للإضافة فقط
functions/     دوال Phase 1 الموثوقة (Node)
firestore.rules  قواعد الرفض الافتراضي
test/          اختبارات إيجابية وسلبية للصلاحيات
```

المرحلة 1 تشمل: تسجيل الدخول، اعتماد الجمعية، إدارة أعضاء الجمعية، سجل Audit،
واختبارات رفض لكل قاعدة (متبرع لا يعتمد، جمعية غير معتمدة لا تكتب، عضوية ملغاة بلا صلاحية،
موافقة عبر جمعية أخرى مرفوضة، باحث بلا كتابة نهائية).

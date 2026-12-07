# إشعارات Push («تم توصيل المساعدة»)

مفيش Cloud Functions، فتطبيق **الجمعية** هو اللي بيبعت الـ push بنفسه لما يدوس «تم توصيل المساعدة».

## إزاي شغالة

1. المتبرع لما يدخل التطبيق، الـ FCM token بتاع موبايله يتحفظ في `pushTokens/{uid}` = `{ tokens: [...], lang, updatedAt }` (لحد ٥ أجهزة). عند تسجيل الخروج الـ token بيتشال.
2. الجمعية تدوس «تم توصيل المساعدة» → الحالة تبقى `completed`.
3. تطبيق الجمعية يجيب تبرعات الحالة **المعتمدة** بس → `donorUid` → الـ tokens → يبعت عن طريق FCM HTTP v1، بلغة كل متبرع.
4. الإشعار المحلي في التطبيق (`case:<id>:completed`) لسه شغال زي ما هو؛ على أندرويد ليه نفس الـ tag، فما يظهرش مرتين.

الكود: `lib/core/notifications/data/services/` (`push_tokens.dart`، `push_sender.dart`، `case_completion_push.dart`).

## ⚠️ المفتاح جوه التطبيق

الإرسال محتاج مفتاح service account، وبما إن مفيش سيرفر فهو بيتحط في التطبيق، وأي حد يفك الـ APK يقدر ياخده. عشان كده **لازم** يكون حساب مخصوص صلاحيته **الإرسال بس**؛ لو اتسرق، أقصى حاجة: إشعارات مزعجة لمستخدميك، من غير أي وصول للداتا.

### إنشاء المفتاح (مرة واحدة)

1. Google Cloud Console → مشروع `wasl-24d2f` → **IAM & Admin → Service Accounts → Create service account**.
   - الاسم: `wasl-fcm-sender`.
   - الصلاحية (Role): **Firebase Cloud Messaging API Admin** — دي بس، ولا حاجة تانية.
2. افتح الحساب → **Keys → Add key → Create new key → JSON**، ونزّل الملف.
3. اتأكد إن **Firebase Cloud Messaging API (V1)** مفعّل (Firebase Console → Project settings → Cloud Messaging).
4. حوّل الملف لـ base64 (سطر واحد):

   ```bash
   base64 -i wasl-fcm-sender.json | tr -d '\n'
   ```

5. حط الناتج في `dart_defines.json` (مش بيترفع على Git):

   ```json
   "WASL_FCM_SERVICE_ACCOUNT": "<الناتج>"
   ```

6. ابني/شغّل بـ `--dart-define-from-file=dart_defines.json`.

**متحطش ملف الـ JSON في المشروع.** لو حصلت إساءة: امسح المفتاح من Google Cloud، واعمل واحد جديد، وانزل بنسخة جديدة.

من غير المفتاح التطبيق شغال عادي، بس من غير push (الإشعار المحلي بس).

## iOS

محتاج زيادة: ارفع **APNs Authentication Key** في Firebase Console → Cloud Messaging، وفي Xcode فعّل **Push Notifications** و **Background Modes → Remote notifications** للـ Runner (الـ Info.plist متظبط بالفعل).

## القواعد

`pushTokens/{uid}`: المتبرع يكتب الـ doc بتاعه بس؛ الجمعيات تقرأ. انشر القواعد بعد أي تعديل:

```bash
firebase deploy --only firestore:rules
```

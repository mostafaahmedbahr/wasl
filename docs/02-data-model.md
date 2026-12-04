# 02 — مخطط قاعدة البيانات (Cloud Firestore)

> هذا **تصميم** وليس ملفات تنفيذ. المبدأ الافتراضي: الرفض، ثم السماح باستثناء موثق.
> كل المجموعات الجديدة تحتاج: قاعدة Rules، دالة كتابة، حدث Audit، وفهرس إن لزم.

## 1. خريطة المجموعات

```text
organizations/{orgId}
users/{uid}
orgMemberships/{membershipId}
households/{householdId}
  └─ householdMembers/{memberId}
  └─ visits/{visitId}
identity_index/{version:hash}          ⛔ الخادم فقط
editRequests/{requestId}
aidRecords/{aidId}
needs/{needId}
aidTypes/{typeId}
publicCases/{caseId}
donations/{donationId}
auditLogs/{logId}                      ⛔ الخادم فقط، إضافة فقط
notifications/{notificationId}
reports/{reportId}                     (مخرجات معتمدة)
```

## 2. تفاصيل المستندات

### `organizations/{orgId}`
`nameAr`, `nameEn`, `status` (`pending|approved|suspended`), `approvalBy`, `approvedAt`, `governorate`, `area`, `phoneMasked`, `phoneLast4`, `publicationNumber` (اختياري), `logoUrl`, `logoPublicId`, `addressDetails`, `coordinates` (`{lat, lng}` من جهاز المستخدم أو فارغ), `locationSource` (`device|manual`), `websiteUrl` (اختياري), `contactEmail` (اختياري), `bankAccountNumber` (اختياري), `bankId`/`bankName` (اختياري، من القائمة المغلقة `RegistrationCatalog.banks`، لا نص حر), `createdByUid`, `createdAt`, `updatedAt`.
> لا يوجد حقل `registrationNumber` (أُلغي في REG-8). الصورة تُرفع إلى Cloudinary من العميل عبر unsigned preset (`WASL_CLOUDINARY_CLOUD_NAME` / `WASL_CLOUDINARY_UPLOAD_PRESET`)؛ لا secret في التطبيق. بيانات البنك تُعرض للمتبرعين بعد الاعتماد والمراجعة فقط (REG-10).

### `users/{uid}`
`email`, `displayName`, `globalRole` (`SUPER_ADMIN|DONOR|NONE`), `status` (`active|suspended`), `accountType` (`DONOR|CHARITY_ORG|ADMIN_FOR_APP`؛ الأخير يُضبط يدوياً فقط), `governorate`, `area`, `phoneMasked`, `phoneLast4`, `donorInterests[]`, `showNameInDonations` (افتراضي `true`), `dob` (`YYYY-MM-DD`), `gender` (`MALE|FEMALE`), `termsAcceptedAt`, `createdAt`, `lastLoginAt`.
> لا توجد صلاحية تشغيلية هنا؛ الصلاحية في `orgMemberships` (Admin SDK). الهاتف يُخزَّن مقنّعاً دائماً، ولا تُخزَّن كلمة المرور هنا. الوثيقة تُنشأ من العميل مباشرة بعد `createUserWithEmailAndPassword` عبر قاعدة `create` مقيدة، وتُمنع كتابة أي دور أو هاتف خام. حقول المتبرع (`dob`, `gender`, `donorInterests`, `showNameInDonations`) لا تُكتب في مستند الجمعية.

### `orgMemberships/{membershipId}`
`uid`, `orgId`, `role` (`ORG_ADMIN|REGISTRATION_CLERK|SOCIAL_RESEARCHER|CASE_REVIEWER|AID_OFFICER|VIEWER`؛ القيم القديمة `ORG_STAFF`→`REGISTRATION_CLERK` و`FIELD_RESEARCHER`→`SOCIAL_RESEARCHER`), `scopes[]` مثل `registry_viewer`, `aid_writer`, `needs_manager`, `edit_requester`, `status`, `assignedBy`, `assignedAt`, `revokedAt`.
> مفتاح مركّب منطقي: (uid, orgId) نشط واحد فقط.

### `households/{householdId}`
`internalRef` (فريد), `ownerOrgId`, `status` (`active|under_review|closed`), `closeReason?`,
`address` = `{ governorate, area, detailsRef }` — `detailsRef` يشير لمستند مقيد،
`familySize`, `socialStatus`, `economicStatus`, `notesInternal`,
`createdAt`, `updatedAt`, `createdBy`, `version`.

> **ممنوع** أي حقل `nationalId` خام هنا. الأسماء الكاملة للأفراد في المستندات الفرعية المقيدة.

### `householdMembers/{memberId}` (subcollection)
`householdId`, `role` (`father|mother|grandmother|child|other`), `fullName`, `fullNameMasked`,
`nationalIdHmac`, `nationalIdLast4`, `keyVersion`, `dob`, `occupation`, `phoneMasked`,
`isMatchKey` (للأب/الأم/الجدة), `active`, `createdAt`, `updatedAt`.

### `identity_index/{version:hash}` ⛔
`entries`: مصفوفة من `{ householdId, memberId, orgId, memberRole, active, linkedAt }`,
`keyVersion`, `createdAt`, `lastUpdatedAt`.
> مستند واحد لكل hash؛ تعدد الأسر = عناصر متعددة في المصفوفة، **بدون دمج**.

### `editRequests/{requestId}`
`householdId`, `requesterOrgId`, `ownerOrgId`, `fieldPath`, `oldValueRef`, `newValue`,
`reason`, `status` (`new|review|clarification|approved|rejected|escalated`),
`decidedBy`, `decidedAt`, `decisionNote`, `escalatedAt`, `parentRequestId?`,
`createdAt`, `updatedAt`.

### `aidRecords/{aidId}`
`householdId`, `orgId`, `staffUid`, `typeId`, `amount?`, `quantity?`, `unit?`,
`deliveredAt`, `status` (`planned|delivered|confirmed|cancelled`),
`proofPath?`, `notes`, `sourceNeedId?`, `supersedes?`, `createdAt`.
> **للإضافة فقط**: لا update ولا delete. التصحيح = مستند جديد بـ `supersedes`.

### `needs/{needId}`
`householdId`, `typeId`, `description`, `requiredAmount`, `collectedAmount`, `priority`
(`low|medium|high|urgent`), `status`, `responsibleOrgId`, `createdBy`, `approvedBy?`,
`createdAt`, `updatedAt`, `closedReason?`.

### `aidTypes/{typeId}`
`nameAr`, `nameEn`, `active`, `icon`, `sortOrder` — إدارة فقط.
الأنواع الافتتاحية: مالية، غذائية، علاج وأدوية، تعليم، إيجار وسكن، أجهزة منزلية، ملابس، طارئة، أخرى.

### `publicCases/{caseId}` (Projection)
`needId`, `title`, `category`, `governorate`, `area`, `requiredAmount`, `collectedAmount`,
`remainingAmount` (مشتق), `acceptingDonations` (مشتق), `story` (منقّح), `coverUrl`,
`status` (`published|paused|closed`), `publishedAt`, `publishedBy`.
> لا أسماء، لا أرقام، لا عنوان تفصيلي، لا مرجع داخلي للأسرة.
> `remainingAmount = max(0, requiredAmount - collectedAmount)`، و`acceptingDonations` = الحالة منشورة && متبقٍ > 0.

### `donations/{donationId}`
`donorUid`, `publicCaseId`, `amount`, `currency` (`EGP`), `status`
(`pending_review|confirmed|rejected|cancelled`), `proofPath`, `proofSha256`,
`note?`, `rejectReason?`, `reviewedBy?`, `createdAt`, `confirmedAt?`, `rejectedAt?`.
> الدفع يتم خارج المنصة؛ المتبرع يرفع صورة الإيصال والجمعية تعتمدها. العدّاد لا يتحرك قبل `confirmed`.

### `auditLogs/{logId}` ⛔
`event`, `actorUid`, `actorOrgId`, `targetType`, `targetId`, `before?`, `after?`,
`queryHash?`, `keyVersion?`, `resultCount?`, `reason?`, `requestId`, `timestamp` (خادم).

### `notifications/{notificationId}`
`recipientUid`, `type`, `titleKey`, `payload`, `readAt`, `createdAt`.

## 3. الفهارس المطلوبة

| المجموعة | الفهرس | الغرض |
|---|---|---|
| `identity_index` | `_id_` | بحث الـ hash |
| `households` | `ownerOrgId + updatedAt` | لوحة الجمعية |
| `households` | `status + ownerOrgId` | الحالات النشطة |
| `householdMembers` | `householdId + isMatchKey` | عرض الأفراد المطابقين |
| `editRequests` | `ownerOrgId + status + createdAt` | وارد الموافقة |
| `editRequests` | `requesterOrgId + status` | متابعة الطلب المرسل |
| `aidRecords` | `householdId + deliveredAt` | السجل الزمني |
| `aidRecords` | `orgId + createdAt` | تقارير الجمعية |
| `needs` | `status + typeId + governorate` | تصفية المتبرعين |
| `publicCases` | `status + category` | تصفح الحالات |
| `donations` | `donorUid + createdAt` | متابعة المتبرع |
| `donations` | `publicCaseId + status` | وارد اعتماد الجمعية وحساب المتحصّل |
| `donations` | `proofSha256` | منع إيصال مكرر |
| `auditLogs` | `targetId + timestamp` | تتبع كائن |
| `auditLogs` | `actorUid + timestamp` | تتبع مستخدم |

## 4. State Machines

### حالة الاحتياج
```text
new ──▶ review ──▶ approved ──▶ partially_funded ──▶ fully_funded ──▶ closed
              │         │              │
              └──▶ rejected           └──▶ closed (بسبب)
```
القفز المباشر إلى `approved` أو `fully_funded` يتطلب صلاحية إدارية وتسجيل سبب.

### حالة طلب التعديل
```text
new ──▶ review ──┬──▶ approved ──▶ (تطبيق + Audit)
                 ├──▶ rejected
                 ├──▶ clarification ──▶ new (نسخة جديدة، parentRequestId)
                 └──▶ escalated ──▶ (قرار إدارة: approved | rejected)
```

### حالة المساعدة
```text
planned ──▶ delivered ──▶ confirmed
    └──────▶ cancelled        delivered ──▶ cancelled (بسبب)
```

### حالة ملف الأسرة
```text
active ──▶ under_review ──▶ active
   └──────────────────────▶ closed (بسبب، بدون حذف)
```

### حالة التبرع
```text
pending_review ──▶ confirmed ──▶ (زيادة العدّاد + تحديث شريط التقدّم)
       ├─────────▶ rejected (بسبب موثق)
       └─────────▶ cancelled (من المتبرع قبل المراجعة)
```
التحويل إلى `confirmed` هو الوحيد الذي يزيد `collectedAmount`.

## 5. قواعد سلامة البيانات

- كل الكتابات الحساسة تمر بدالة خلفية تتحقق من `[org.status == approved]` و`membership.status == active` و`scopes`.
- `version` يزداد مع كل تعديل على الأسرة؛ العميل يرسل `expectedVersion` لمنع الكتابة المتزامنة المتضاربة.
- إنشاء الملف في `household` + `householdMembers` + `identity_index` + `auditLogs` تتم في transaction واحدة.
- `collectedAmount` يُحدَّث فقط عند تحويل التبرع إلى `confirmed`، داخل transaction مع تحديث حالة `Need` و`publicCase`، ويُحسب من التبرعات المعتمدة فقط.
- `remainingAmount = max(0, requiredAmount - collectedAmount)` قيمة مشتقة تُحسب للعرض، لا تُخزَّن مصدراً للحقيقة.
- عند اكتمال المبلغ تُوقف الحالة التبرعات الجديدة تلقائياً؛ أي تبرع معتمد بعدها يُسجَّل ويظهر كزيادة.
- الاحتفاظ: أرشفة بعد 5 سنوات بدون حذف مادي؛ التفاصيل في `07-open-questions.md`.

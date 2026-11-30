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
`nameAr`, `nameEn`, `status` (`pending|approved|suspended`), `approvalBy`, `approvedAt`, `governorate`, `area`, `logoUrl`, `contactEmail`, `createdAt`, `updatedAt`.

### `users/{uid}`
`email`, `displayName`, `globalRole` (`SUPER_ADMIN|DONOR|NONE`), `status` (`active|suspended`), `phoneMasked`, `createdAt`, `lastLoginAt`.
> لا توجد صلاحية تشغيلية هنا؛ الصلاحية في `orgMemberships`.

### `orgMemberships/{membershipId}`
`uid`, `orgId`, `role` (`ORG_ADMIN|ORG_STAFF|FIELD_RESEARCHER`), `scopes[]` مثل `registry_viewer`, `aid_writer`, `needs_manager`, `edit_requester`, `status`, `assignedBy`, `assignedAt`, `revokedAt`.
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
`story` (منقّح)، `coverUrl`, `status` (`published|paused|closed`), `publishedAt`, `publishedBy`.
> لا أسماء، لا أرقام، لا عنوان تفصيلي، لا مرجع داخلي للأسرة.

### `donations/{donationId}`
`donorUid`, `publicCaseId`, `amount`, `status` (`initiated|confirmed|failed|refunded`),
`paymentRef`, `receiptRef`, `createdAt`, `confirmedAt`.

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

## 5. قواعد سلامة البيانات

- كل الكتابات الحساسة تمر بدالة خلفية تتحقق من `[org.status == approved]` و`membership.status == active` و`scopes`.
- `version` يزداد مع كل تعديل على الأسرة؛ العميل يرسل `expectedVersion` لمنع الكتابة المتزامنة المتضاربة.
- إنشاء الملف في `household` + `householdMembers` + `identity_index` + `auditLogs` تتم في transaction واحدة.
- `collectedAmount` و`requiredAmount` يُحدَّثان داخل transaction مع `Donation`.
- الاحتفاظ: لا حذف مادي للسجلات في الإنتاج؛ سياسة الأرشفة تُحدد في `07-open-questions.md`.

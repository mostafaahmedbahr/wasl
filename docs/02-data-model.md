# 02 — مخطط قاعدة البيانات (Cloud Firestore)

> هذا **تصميم** وليس ملفات تنفيذ. المبدأ الافتراضي: الرفض، ثم السماح باستثناء موثق.
> كل المجموعات الجديدة تحتاج: قاعدة Rules تعيد التحقق من كل شرط، وفهرس إن لزم.
> (v1.4) لا Cloud Functions: كل كتابة من التطبيق، و«⛔ الخادم فقط» تعني **لا كتابة من أحد حالياً**.

## 1. خريطة المجموعات

```text
organizations/{orgId}
users/{uid}
orgMemberships/{membershipId}
households/{householdId}
  └─ householdMembers/{memberId}
  └─ visits/{visitId}
identity_index/{version:hash}          ⛔ الخادم فقط
identityLookup/{nationalIdHash}        (v1.8) مرجع الأسر لكل رقم مُجزَّأ، get فقط
editRequests/{requestId}
aidRecords/{aidId}
needs/{needId}
aidTypes/{typeId}
publicCases/{caseId}
donations/{donationId}
donationProofs/{proofSha256}           (v1.4) بصمة الإيصال، إنشاء فقط
caseFunding/{caseId}                   (v1.4) المتحصّل لكل حالة، يزيد مع كل اعتماد
inKindOffers/{offerId}                 (v1.10) عرض تبرع عيني من متبرع
  └─ private/contact                   (v1.10) تواصل المتبرع، للجمعية الحاجزة فقط
  └─ private/claimer                   (v1.12) الجمعية الحاجزة وتواصلها، للمتبرع
auditLogs/{logId}                      ⛔ الخادم فقط، إضافة فقط (مؤجل في v1.4)
notifications/{notificationId}
reports/{reportId}                     (مخرجات معتمدة)
```

## 2. تفاصيل المستندات

### `organizations/{orgId}`
`nameAr`, `nameEn`, `status` (`pending|approved|suspended`), `approvalBy`, `approvedAt`, `governorate`, `area`, `phoneMasked`, `phoneLast4`, `publicationNumber` (اختياري), `logoUrl`, `logoPublicId`, `addressDetails`, `coordinates` (`{lat, lng}` من جهاز المستخدم أو فارغ), `locationSource` (`device|manual`), `websiteUrl` (اختياري), `contactEmail` (اختياري), `contactPhone` (v1.12، اختياري، رقم عام للمتبرعين `^01[0-9]{9}$` يُحفظ كامل عمداً، ولازم للحجز العيني INK-10), `bankAccountNumber` (اختياري), `bankId`/`bankName` (اختياري، من القائمة المغلقة `RegistrationCatalog.banks`، لا نص حر), `createdByUid`, `createdAt`, `updatedAt`.
> لا يوجد حقل `registrationNumber` (أُلغي في REG-8). الصورة تُرفع إلى Cloudinary من العميل عبر unsigned preset (`WASL_CLOUDINARY_CLOUD_NAME` / `WASL_CLOUDINARY_UPLOAD_PRESET`)؛ لا secret في التطبيق. بيانات البنك تُعرض للمتبرعين بعد الاعتماد والمراجعة فقط (REG-10).

### `users/{uid}`
`email`, `displayName`, `globalRole` (`SUPER_ADMIN|DONOR|NONE`), `status` (`active|suspended`), `accountType` (`DONOR|CHARITY_ORG|ADMIN_FOR_APP|CHARITY_STAFF`؛ `ADMIN_FOR_APP` يُضبط يدوياً فقط، و`CHARITY_STAFF` (v1.9) تنشئه الجمعية لموظفيها), `staffOrgId` و`passwordTemporary` (v1.9، للموظف فقط), `governorate`, `area`, `phoneMasked`, `phoneLast4`, `donorInterests[]`, `showNameInDonations` (افتراضي `true`), `dob` (`YYYY-MM-DD`), `gender` (`MALE|FEMALE`), `termsAcceptedAt`, `createdAt`, `lastLoginAt`.
> لا توجد صلاحية تشغيلية هنا؛ الصلاحية في `orgMemberships` (Admin SDK). الهاتف يُخزَّن مقنّعاً دائماً، ولا تُخزَّن كلمة المرور هنا. الوثيقة تُنشأ من العميل مباشرة بعد `createUserWithEmailAndPassword` عبر قاعدة `create` مقيدة، وتُمنع كتابة أي دور أو هاتف خام. حقول المتبرع (`dob`, `gender`, `donorInterests`, `showNameInDonations`) لا تُكتب في مستند الجمعية.

### `orgMemberships/{membershipId}`
`uid`, `orgId`, `role` (`ORG_ADMIN|REGISTRATION_CLERK|SOCIAL_RESEARCHER|CASE_REVIEWER|AID_OFFICER|VIEWER`؛ القيم القديمة `ORG_STAFF`→`REGISTRATION_CLERK` و`FIELD_RESEARCHER`→`SOCIAL_RESEARCHER`), `scopes[]` مثل `registry_viewer`, `aid_writer`, `needs_manager`, `edit_requester`, `status`, `assignedBy`, `assignedAt`, `revokedAt`.
> مفتاح مركّب منطقي: (uid, orgId) نشط واحد فقط.

> **(v1.9) كما هو منفّذ:** معرّف المستند = `uid` الموظف (جمعية واحدة لكل حساب موظف). الحقول: `uid`, `orgId`, `orgName`, `role`, `status` (`active|revoked`), `displayName`, `email`, `assignedByUid`, `assignedAt`, `updatedAt`, `updatedByUid`. لا `scopes` ولا حذف: الإيقاف `status = revoked`. تكتبه الجمعية (أو `ORG_ADMIN` فيها) فقط لحساب `users/{uid}` نوعه `CHARITY_STAFF` و`staffOrgId` = نفس الجمعية؛ والتحديث `role`/`status` فقط، ولا أحد يعدّل عضويته هو.

### `households/{householdId}`
`internalRef` (فريد), `ownerOrgId`, `status` (`active|under_review|closed`), `closeReason?`,
`address` = `{ governorate, area, detailsRef }` — `detailsRef` يشير لمستند مقيد،
`familySize`, `socialStatus`, `economicStatus`, `notesInternal`,
`createdAt`, `updatedAt`, `createdBy`, `version`.

> **ممنوع** أي حقل `nationalId` خام هنا. الأسماء الكاملة للأفراد في المستندات الفرعية المقيدة.

### `households/{householdId}` (v1.6 — كما هو منفّذ)
مستند واحد مسطّح: `caseCode` (`CASE-00001`), `ownerOrgId`, `status` (`new|under_review|needs_completion|accepted|rejected|approved|completed|archived`),
`fullName`, `nationalIdHash`, `nationalIdKeyVersion`, `nationalIdLast4`, `dob`, `primaryPhone`, `alternatePhone?`, `maritalStatus`,
`address` (`governorate, area, details, housingType, rentAmount`), `family` (العدد + `members[]`), `assessment`, `needs[]`, `previousAid`, `documents`,
`statusHistory[]` = `{from, to, byUid, byName, at, reason?}`, `employeeName`, `createdByUid`, `createdAt`, `updatedAt`, `updatedByUid?`, `version`.
> (v1.6) نوعان فقط من التحديث: **تعديل البيانات** (`primaryPhone`, `alternatePhone`, `address`, `family`, `assessment`, `needs`, `previousAid`) أو **تغيير الحالة** (`status` + عنصر جديد في آخر `statusHistory`)، ومع كل منهما `updatedAt` (خادم) و`updatedByUid` و`version + 1`.
> `statusHistory[].at` وقت الجهاز (الـ serverTimestamp غير مسموح داخل المصفوفات)، والقاعدة تقبله فقط لو في حدود ١٠ دقائق من وقت الخادم؛ `updatedAt` هو المرجع.

### `householdMembers/{memberId}` (subcollection)
`householdId`, `role` (`father|mother|grandmother|child|other`), `fullName`, `fullNameMasked`,
`nationalIdHmac`, `nationalIdLast4`, `keyVersion`, `dob`, `occupation`, `phoneMasked`,
`isMatchKey` (للأب/الأم/الجدة), `active`, `createdAt`, `updatedAt`.

### `identity_index/{version:hash}` ⛔
`entries`: مصفوفة من `{ householdId, memberId, orgId, memberRole, active, linkedAt }`,
`keyVersion`, `createdAt`, `lastUpdatedAt`.
> مستند واحد لكل hash؛ تعدد الأسر = عناصر متعددة في المصفوفة، **بدون دمج**.

### `identityLookup/{nationalIdHash}` (v1.8)
`owners` (map: `householdId → {ownerOrgId, caseCode}`), `lastHouseholdId`, `updatedAt`.
> بديل `identity_index` بدون خادم: لا اسم ولا عنوان ولا هاتف، فقط أي أسرة تحمل نفس رقم رب الأسرة المُجزَّأ وأي جمعية تملكها. يُكتب مع إنشاء الحالة في نفس الـ transaction (`set` مع `merge`)، والحالات القديمة تُضاف مرة واحدة لكل جمعية على كل جهاز عند فتح لوحة التحكم. الكتابة إدخال واحد لكل مرة، من مالك الأسرة فقط، ومطابق للأسرة (`getAfter`). القراءة `get` للجمعيات المعتمدة ومدير التطبيق، و`list` ممنوع.

### `editRequests/{requestId}`
`householdId`, `caseCode`, `nationalIdHash`, `ownerOrgId`, `requesterOrgId`, `requesterOrgName`, `requesterUid`,
`note` (التصحيح المطلوب نصاً)، `reason`, `status` (`new|clarification|approved|rejected`),
`decisionNote`, `decidedByUid`, `decidedByAdmin`, `decidedAt`, `parentRequestId?`,
`createdAt`, `updatedAt`.
> (v1.8) لا `fieldPath`/`newValue`/`oldValueRef`: الطلب ملاحظة حرة تطبّقها الجمعية المالكة بنفسها. لا حالة `review` ولا `escalated` مخزّنة: الطلب `new` الأقدم من 72 ساعة «متأخر» وقت القراءة.

### `aidRecords/{aidId}`
`householdId`, `orgId`, `staffUid`, `typeId`, `amount?`, `quantity?`, `unit?`,
`deliveredAt`, `status` (`planned|delivered|confirmed|cancelled`),
`proofPath?`, `notes`, `sourceNeedId?`, `supersedes?`, `createdAt`.
> **للإضافة فقط**: لا update ولا delete. التصحيح = مستند جديد بـ `supersedes`.

### `aidRecords/{aidId}` (v1.6 — كما هو منفّذ)
`caseId` (= `households/{id}`), `orgId` (= `ownerOrgId`), `type` (من `NeedType`), `value?` (جنيه > 0), `quantity?` (> 0),
`date` (تاريخ التسليم), `deliveryMethod` (`in_person|home_delivery|bank_transfer|mobile_wallet|voucher|other`),
`deliveredByUid`, `deliveredByName`, `proofUrl?` + `proofPublicId?` (Cloudinary), `notes?`, `supersedes?`, `createdAt`.
> إنشاء فقط. يُقرأ باستعلام `orgId == X && caseId == Y` (بدون فهرس مركّب، والترتيب في التطبيق).

### `needs/{needId}`
`householdId`, `typeId`, `description`, `requiredAmount`, `collectedAmount`, `priority`
(`low|medium|high|urgent`), `status`, `responsibleOrgId`, `createdBy`, `approvedBy?`,
`createdAt`, `updatedAt`, `closedReason?`.

### `aidTypes/{typeId}`
`nameAr`, `nameEn`, `active`, `icon`, `sortOrder` — إدارة فقط.
الأنواع الافتتاحية: مالية، غذائية، علاج وأدوية، تعليم، إيجار وسكن، أجهزة منزلية، ملابس، طارئة، أخرى.

### `publicCases/{caseId}` (v1.5 — المنفّذ)
معرّف المستند = معرّف `households/{id}` نفسه (ليس الكود `CASE-xxxxx`).
`ownerOrgId`, `orgName`, `orgLogoUrl?`, `title` (٥–٨٠ حرف), `story` (٢٠–١٠٠٠ حرف، منقّحة بيد الجمعية),
`category` (من `NeedType`), `governorate`, `area` (منسوخة من عنوان الحالة، بلا تفاصيل),
`requiredAmount` (> 0، يُقترح من مجموع `needs[].estimatedCost`),
`payment` = `{ bankName, bankAccountNumber, note }` (من ملف الجمعية + تعليمات اختيارية مثل رقم إنستاباي/محفظة),
`status` (`published|paused|closed`؛ (v1.6) `closed` نهائي ويحدث فقط مع إغلاق الحالة), `closedReason?` (يُكتب مع `closed` فقط = `completed|rejected|archived`؛ `completed` = تم توصيل المساعدة), `publishedByUid`, `publishedAt`, `updatedAt`.
> المتحصّل يُقرأ من `caseFunding/{caseId}`، والمتبقي = `max(0, requiredAmount − collectedAmount)` للعرض.
> لا ينشر إلا جمعية **معتمدة** (`organizationProfile.status == approved`) لحالة تملكها.

### `publicCases/{caseId}` (Projection — تصميم v1.0)
`needId`, `title`, `category`, `governorate`, `area`, `requiredAmount`, `collectedAmount`,
`remainingAmount` (مشتق), `acceptingDonations` (مشتق), `story` (منقّح), `coverUrl`,
`status` (`published|paused|closed`), `publishedAt`, `publishedBy`.
> لا أسماء، لا أرقام، لا عنوان تفصيلي، لا مرجع داخلي للأسرة.
> `remainingAmount = max(0, requiredAmount - collectedAmount)`، و`acceptingDonations` = الحالة منشورة && متبقٍ > 0.

### `donations/{donationId}` (v1.4)
`donorUid`, `donorName` (اسم المتبرع أو «متبرع» حسب `showNameInDonations`),
`caseId` (= `households/{id}` = `publicCases/{id}`), `caseTitle` (عنوان الحالة المنشورة؛ المتبرع لا يعرف `caseCode`),
`orgId` (= `ownerOrgId` للحالة؛ الجمعية التي تراجع),
`amount` (> 0), `currency` (`EGP`), `status` (`pending_review|confirmed|rejected|cancelled`),
`proofUrl` + `proofPublicId` (Cloudinary), `proofSha256`, `note?`,
`rejectReason?`, `reviewedByUid?`, `reviewedAt?`, `createdAt`.
> الدفع يتم خارج المنصة؛ المتبرع يرفع صورة الإيصال والجمعية تعتمدها يدوياً. العدّاد لا يتحرك قبل `confirmed`.
> بعد القرار المستند مقفول (DONOR-8). الحقول التي تغيّرها الجمعية: `status`, `reviewedByUid`, `reviewedAt`, و`rejectReason` عند الرفض فقط.

### `donationProofs/{proofSha256}` (v1.4)
`donationId`, `donorUid`, `createdAt`.
> يُنشأ في نفس الـ batch مع التبرع. معرّف المستند هو البصمة، فإنشاؤه مرة ثانية يصبح update مرفوضاً ⇒ الإيصال المكرر مرفوض بدون خادم.

### `caseFunding/{caseId}` (v1.4)
`orgId`, `collectedAmount`, `confirmedCount`, `lastDonationId`, `updatedAt`.
> يُنشأ مع أول تبرع معتمد للحالة. كل اعتماد يزيد `collectedAmount` بمبلغ التبرع و`confirmedCount` بواحد،
> ويكتب `lastDonationId` = التبرع الذي تم اعتماده، فتربط القاعدة الزيادة بتبرع حقيقي انتقل للتو إلى `confirmed`.
> المطلوب = مجموع `needs[].estimatedCost` للحالة، والمتبقي مشتق للعرض.

### `inKindOffers/{offerId}` (v1.10)
`donorUid`, `category` (`clothes|furniture|appliances|food|school|medical|toys|other`),
`condition` (`new|good|used`), `title` (٣–٨٠), `quantity?` (≤ ٦٠), `description?` (≤ ٥٠٠),
`photos[]` (≤ ٤، كل عنصر `{url, publicId}` من Cloudinary), `governorate` (معرّف `EgyptLocations`), `area?` (معرّف المدينة),
`handover` (`pickup|dropoff`), `status` (`open|claimed|received|cancelled`),
`claimedOrgId?`, `claimedOrgName?`, `claimedByUid?`, `claimedAt?`, `claimCounts?` (v1.12: `{orgId: عدد الحجوزات}`، ≤ ٢ لكل جمعية، INK-12),
`receivedByUid?`, `receivedAt?`, `cancelledAt?`, `createdAt`, `updatedAt`, `expiresAt?` (v1.10 فقط، يُتجاهل من v1.12).
> لا اسم ولا رقم في المستند نفسه: الجمعيات في المحافظة تقرؤه كله. (v1.12) مفيش انتهاء: العرض متاح لحد الاستلام أو الإلغاء (INK-7).
> (v1.12) «الحجز فاتت مهلته» = `claimed` و`claimedAt` + ٧ أيام فات، يُحسب وقت القراءة (INK-11).
> الاستعلامات بمساواة فقط (`governorate + status in [open, claimed]`، `claimedOrgId`، `donorUid`) والترتيب في التطبيق، فلا فهرس مركّب جديد.

### `inKindOffers/{offerId}/private/contact` (v1.10)
`donorUid`, `donorName` (٢–١٢٠), `phone` (`^01[0-9]{9}$`), `addressDetails?` (≤ ٢٠٠), `createdAt`.
> يُنشأ مع العرض في نفس الـ batch ولا يُعدَّل. القراءة `get` فقط: المتبرع، والجمعية الحاجزة في `claimed`/`received`، ومدير التطبيق (INK-2).

### `inKindOffers/{offerId}/private/claimer` (v1.12)
`orgId` (= `claimedOrgId`), `orgName` (= `claimedOrgName`), `phone` (= `organizationProfile.contactPhone`، `^01[0-9]{9}$`), `contactName` (≤ ١٢٠، ممكن فاضي),
ونسخة من ملف الجمعية مطابقة لـ `users/{orgId}`: `nameEn`, `about`, `addressDetails`, `contactEmail`, `websiteUrl`
(من `organizationProfile`، فاضية لو مش موجودة), `governorate`, `area`, `coordinates?` (`{lat, lng}`), `logoUrl?`؛ و`claimedByUid`, `createdAt`.
> يُكتب (أو يُستبدل) مع كل حجز في نفس الـ transaction، و`createdAt == claimedAt == request.time`. القراءة `get` فقط:
> المتبرع ما دام `orgId` هو الحاجز الحالي و`status` في `claimed`/`received`، والجمعية صاحبة `orgId`، ومدير التطبيق (INK-10).

### `abuseReports/{reporterUid}_{targetType}_{targetId}` (v1.11)
`reporterUid`, `reporterName` (= `users/{uid}.displayName`), `targetType` (`case|charity`),
`targetId` (للحالة: `caseId`؛ للجمعية: `orgId`), `caseId` (الحالة المنشورة اللي اتبلّغ منها), `caseTitle`, `orgId`, `orgName`,
`reason` (`fraud|fake_case|duplicate|inappropriate|other`), `details?` (≤ ٥٠٠؛ ≥ ١٠ مع `other`),
`status` (`open|resolved|dismissed`), `createdAt`, `reviewedByUid?`, `reviewedAt?`, `resolutionNote?` (٣–٣٠٠).
> المعرّف يمنع تكرار البلاغ (REP-2). قائمة المدير `orderBy createdAt desc limit 200` والتصفية بالحالة في التطبيق، وعدّاد المفتوح `status == open` بـ `count()`، فلا فهرس مركّب.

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
| `publicCases` | `status + publishedAt` | تصفح الحالات المنشورة (التصفية بالنوع والمحافظة على الصفحات المحمّلة) |
| `donations` | `donorUid + createdAt` | متابعة المتبرع |
| `donations` | `orgId + status + createdAt` | وارد اعتماد الجمعية (بانتظار / معتمد / مرفوض) |
| `donationProofs` | `_id_` (البصمة) | منع إيصال مكرر |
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
new ──┬──▶ approved ──▶ (الجمعية المالكة تطبّق التصحيح بنفسها)
      ├──▶ rejected (بملاحظة)
      ├──▶ clarification (بملاحظة) ──▶ new (نسخة جديدة، parentRequestId)
      └── (بعد 72 ساعة بدون قرار: الإدارة) ──▶ approved | rejected
```
(v1.8) قرار واحد فقط من `new`، ولا رجوع بعده.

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
التحويل إلى `confirmed` هو الوحيد الذي يزيد `collectedAmount`. `confirmed` و`rejected` و`cancelled` حالات نهائية.

### حالة التبرع العيني (v1.10)
```text
open ──▶ claimed ──▶ received
  │         │
  │         └──▶ open (الجمعية تلغي الحجز)
  └──▶ cancelled ◀── claimed (المتبرع يلغي)
claimed + ٧ أيام من claimedAt ⇒ «متاح للجمعيات» (مشتق) ──▶ claimed (أي جمعية ليها حجز باقي) أو received (نفس الجمعية)
```
`received` و`cancelled` نهائيتان، ومفيش انتهاء (v1.12). الحجز من `open`، أو من حجز فاتت مهلته، وكل جمعية مرتين بالكتير على نفس العرض.

### حالة البلاغ (v1.11)
```text
open ──▶ resolved   (تمت المعالجة، بملاحظة)
  └────▶ dismissed  (مرفوض، بملاحظة)
```
الحالتان نهائيتان، والقرار من مدير التطبيق فقط.

## 5. قواعد سلامة البيانات

- (v1.4) كل الكتابات الحساسة من التطبيق، وقاعدة Firestore تتحقق من الجمعية والحالة والحقول المسموح بتغييرها؛ ما لا تستطيع القاعدة التحقق منه لا يُسمح به.
- `version` يزداد مع كل تعديل على الأسرة؛ العميل يرسل `expectedVersion` لمنع الكتابة المتزامنة المتضاربة.
- إنشاء الملف في `household` + `householdMembers` + `identity_index` + `auditLogs` تتم في transaction واحدة.
- `collectedAmount` (في `caseFunding/{caseId}`) يُحدَّث فقط عند تحويل التبرع إلى `confirmed`، داخل transaction واحدة من التطبيق، والقاعدة تتحقق بـ `get`/`getAfter` أن الزيادة = مبلغ تبرع انتقل في نفس الكتابة من `pending_review` إلى `confirmed`.
- `remainingAmount = max(0, requiredAmount - collectedAmount)` قيمة مشتقة تُحسب للعرض، لا تُخزَّن مصدراً للحقيقة.
- عند اكتمال المبلغ تُوقف الحالة التبرعات الجديدة تلقائياً؛ أي تبرع معتمد بعدها يُسجَّل ويظهر كزيادة.
- الاحتفاظ: أرشفة بعد 5 سنوات بدون حذف مادي؛ التفاصيل في `07-open-questions.md`.

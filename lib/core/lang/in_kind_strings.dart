import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/utils/date_formatters.dart';

/// Bilingual copy for in-kind donations (docs v1.10).
extension InKindStringsX on AppStrings {
  // ---- Labels ----

  String inKindCategory(InKindCategory category) => switch (category) {
    InKindCategory.clothes => isArabic ? 'هدوم' : 'Clothes',
    InKindCategory.furniture => isArabic ? 'أثاث' : 'Furniture',
    InKindCategory.appliances => isArabic ? 'أجهزة كهربائية' : 'Appliances',
    InKindCategory.food => isArabic ? 'أكل' : 'Food',
    InKindCategory.school =>
      isArabic ? 'كتب ومستلزمات مدرسية' : 'Books & school supplies',
    InKindCategory.medical => isArabic ? 'أدوات طبية' : 'Medical equipment',
    InKindCategory.toys => isArabic ? 'لعب أطفال' : 'Toys',
    InKindCategory.other => isArabic ? 'حاجة تانية' : 'Something else',
  };

  String inKindCondition(InKindCondition condition) => switch (condition) {
    InKindCondition.brandNew => isArabic ? 'جديد' : 'New',
    InKindCondition.good =>
      isArabic ? 'مستعمل بحالة كويسة' : 'Used, good condition',
    InKindCondition.used => isArabic ? 'مستعمل' : 'Used',
  };

  String inKindHandover(InKindHandover handover) => switch (handover) {
    InKindHandover.pickup =>
      isArabic ? 'الجمعية تستلم مني' : 'The charity picks it up',
    InKindHandover.dropoff =>
      isArabic ? 'هوصّله للجمعية بنفسي' : 'I will bring it to the charity',
  };

  String inKindStage(InKindStage stage) => switch (stage) {
    InKindStage.open => isArabic ? 'متاح للجمعيات' : 'Open to charities',
    InKindStage.claimed => isArabic ? 'محجوز لجمعية' : 'Claimed',
    InKindStage.received => isArabic ? 'تم الاستلام' : 'Received',
    InKindStage.cancelled => isArabic ? 'ملغي' : 'Cancelled',
  };

  String inKindPostedOn(DateTime? date) => date == null
      ? ''
      : (isArabic
            ? 'اتنشر ${formatDisplayDate(date)}'
            : 'Posted ${formatDisplayDate(date)}');

  String inKindClaimedBy(String name) =>
      isArabic ? 'حجزته: $name' : 'Claimed by $name';

  String inKindReceivedBy(String name) =>
      isArabic ? 'استلمته: $name' : 'Received by $name';

  // ---- Entry points ----

  String get inKindMyTitle =>
      isArabic ? 'تبرعاتي العينية' : 'My in-kind donations';
  String get inKindMyHint => isArabic
      ? 'هدوم، أثاث، أجهزة… حاجة عندك والجمعية تستلمها'
      : 'Clothes, furniture, appliances… goods a charity collects';
  String get inKindHomeTitle =>
      isArabic ? 'عندك حاجة تتبرع بيها؟' : 'Have something to give?';
  String get inKindHomeBody => isArabic
      ? 'هدوم أو أثاث أو أجهزة مش محتاجها؟ صوّرها وجمعية قريبة منك تستلمها.'
      : 'Clothes, furniture or appliances you no longer need? Snap a photo and a nearby charity collects them.';
  String get inKindHomeAction => isArabic ? 'تبرع عيني' : 'Give in kind';
  String get inKindBoardTitle =>
      isArabic ? 'التبرعات العينية' : 'In-kind donations';
  String get inKindBoardHint => isArabic
      ? 'هدوم وأثاث وأجهزة من متبرعين في محافظتك'
      : 'Clothes, furniture and appliances from donors in your governorate';

  // ---- Donor list ----

  String get inKindMySubtitle => isArabic
      ? 'تابع حالة كل تبرع: متاح، اتحجز، أو اتسلم.'
      : 'Follow each one: open, claimed or received.';
  String get inKindNew => isArabic ? 'تبرع عيني جديد' : 'New in-kind donation';
  String get inKindMyEmpty => isArabic
      ? 'لسه ما عرضتش حاجة. اضغط «تبرع عيني جديد» وصوّر اللي عايز تتبرع بيه.'
      : 'Nothing offered yet. Tap "New in-kind donation" and add a photo.';
  String get inKindCancel => isArabic ? 'إلغاء التبرع' : 'Withdraw';
  String get inKindCancelConfirm => isArabic
      ? 'متأكد إنك عايز تلغي التبرع ده؟ الجمعيات مش هتشوفه تاني.'
      : 'Withdraw this donation? Charities will no longer see it.';
  String get inKindCancelled =>
      isArabic ? 'اتلغى التبرع.' : 'Donation withdrawn.';
  String get inKindConfirm => isArabic ? 'تأكيد' : 'Confirm';

  // ---- Form ----

  String get inKindFormTitle =>
      isArabic ? 'تبرع عيني جديد' : 'New in-kind donation';
  String get inKindSectionItem =>
      isArabic ? 'إيه اللي هتتبرع بيه؟' : 'What is it?';
  String get inKindSectionPlace =>
      isArabic ? 'المكان والتسليم' : 'Place and handover';
  String get inKindSectionContact =>
      isArabic ? 'بيانات التواصل' : 'How to reach you';
  String get inKindFieldCategory => isArabic ? 'النوع' : 'Type';
  String get inKindFieldCondition => isArabic ? 'الحالة' : 'Condition';
  String get inKindFieldTitle => isArabic ? 'العنوان' : 'Title';
  String get inKindFieldTitleHint =>
      isArabic ? 'مثلاً: هدوم أطفال شتوي' : 'e.g. Winter clothes for kids';
  String get inKindFieldQuantity => isArabic
      ? 'الكمية أو المقاسات (اختياري)'
      : 'Quantity or sizes (optional)';
  String get inKindFieldDescription =>
      isArabic ? 'وصف (اختياري)' : 'Description (optional)';
  String get inKindFieldGovernorate => isArabic ? 'المحافظة' : 'Governorate';
  String get inKindFieldCity =>
      isArabic ? 'المدينة / المركز (اختياري)' : 'City (optional)';
  String get inKindFieldHandover => isArabic ? 'التسليم' : 'Handover';
  String get inKindFieldName => isArabic ? 'الاسم' : 'Name';
  String get inKindFieldPhone => isArabic ? 'رقم الموبايل' : 'Mobile number';
  String get inKindFieldAddress =>
      isArabic ? 'عنوان الاستلام (اختياري)' : 'Pickup address (optional)';
  String get inKindPhotos => isArabic ? 'الصور' : 'Photos';
  String inKindPhotosHint(int max) => isArabic
      ? 'لحد $max صور. الصورة الواضحة بتخلي الجمعية تحجز أسرع.'
      : 'Up to $max photos. A clear photo gets it claimed sooner.';
  String get inKindPhotosUnavailable => isArabic
      ? 'رفع الصور مش متاح في النسخة دي من التطبيق. تقدر تنشر التبرع من غير صور.'
      : 'Photo upload is not available in this build. You can publish without photos.';
  String inKindPhoneFromProfile(String last4) => isArabic
      ? 'الرقم اللي في حسابك بينتهي بـ $last4'
      : 'The number on your account ends in $last4';
  String get inKindAddPhoto => isArabic ? 'إضافة صورة' : 'Add photo';
  String get inKindPrivacyNote => isArabic
      ? 'رقمك وعنوانك هيظهروا للجمعية اللي تحجز التبرع بس، مش لأي حد تاني.'
      : 'Your number and address are shown only to the charity that claims this donation.';
  String get inKindAvailabilityNote => isArabic
      ? 'التبرع بيفضل متاح للجمعيات في محافظتك لحد ما جمعية تستلمه أو تلغيه إنت.'
      : 'It stays open to charities in your governorate until one receives it or you withdraw it.';
  String get inKindPublish => isArabic ? 'نشر التبرع' : 'Publish';
  String get inKindPublished => isArabic
      ? 'اتنشر التبرع. هنبلغك أول ما جمعية تحجزه.'
      : 'Published. We will tell you once a charity claims it.';
  String inKindLength(int min, int max) =>
      isArabic ? 'من $min لـ $max حرف' : 'Between $min and $max characters';
  String inKindMaxLength(int max) =>
      isArabic ? 'بحد أقصى $max حرف' : 'At most $max characters';
  String get inKindRequired => isArabic ? 'مطلوب' : 'Required';
  String get inKindPhoneInvalid => isArabic
      ? 'اكتب رقم موبايل مصري صحيح (11 رقم يبدأ بـ 01)'
      : 'Enter a valid Egyptian mobile (11 digits, starts with 01)';
  String get inKindImagePickFailed =>
      isArabic ? 'تعذّر اختيار الصورة.' : 'Could not pick the photo.';

  // ---- Charity board ----

  String get inKindTabAvailable =>
      isArabic ? 'متاحة في محافظتك' : 'Open near you';
  String get inKindTabMine => isArabic ? 'اللي حجزتها' : 'Claimed by you';
  String get inKindAvailableEmpty => isArabic
      ? 'مفيش تبرعات عينية متاحة في محافظتك دلوقتي. هنبلغك أول ما يتنشر جديد.'
      : 'No open in-kind donations in your governorate right now. We will tell you when one is posted.';
  String get inKindMineEmpty => isArabic
      ? 'لسه ما حجزتش تبرعات. افتح «متاحة في محافظتك» واختار.'
      : 'Nothing claimed yet. Pick one from "Open near you".';
  String get inKindAllTypes => isArabic ? 'الكل' : 'All';

  // ---- Details ----

  String get inKindDetailsTitle =>
      isArabic ? 'تفاصيل التبرع' : 'Donation details';
  String get inKindClaim => isArabic ? 'احجز التبرع' : 'Claim it';
  String get inKindClaimConfirm => isArabic
      ? 'هتحجز التبرع ده لجمعيتك وهيختفي من باقي الجمعيات. هتظهرلك بيانات المتبرع عشان تتفق معاه على الاستلام. لو ما استلمتوش خلال ٧ أيام هيتفتح تاني لباقي الجمعيات. كل جمعية ليها تحجز نفس التبرع مرتين بس.'
      : 'This donation will be reserved for your charity and hidden from others. You will see the donor\'s contact to arrange the handover. If you do not collect it within 7 days, it opens to the other charities again. Each charity may claim the same donation twice at most.';
  String get inKindClaimContactName => isArabic
      ? 'اسم المسؤول عن الاستلام (اختياري)'
      : 'Who will collect it (optional)';
  String get inKindClaimShareNote => isArabic
      ? 'المتبرع هيشوف بروفايل الجمعية كامل: الاسم والنبذة والعنوان والموقع ورقم التواصل والإيميل والموقع الإلكتروني.'
      : 'The donor sees your charity\'s full profile: name, about, address, location, contact phone, email and website.';
  String inKindCollectBy(DateTime date) => isArabic
      ? 'استلم التبرع قبل ${formatDisplayDate(date)}، وإلا هيتفتح لباقي الجمعيات.'
      : 'Collect it before ${formatDisplayDate(date)}, or it opens to the other charities.';
  String get inKindOwnClaimLapsedCanReclaim => isArabic
      ? 'عدّى أسبوع من غير استلام، فالتبرع اتفتح لباقي الجمعيات. تقدر تحجزه تاني (دي آخر مرة)، أو تسجّل الاستلام لو استلمته فعلاً.'
      : 'A week passed without collection, so the donation is open to the other charities again. You may claim it once more (the last time), or mark it received if you did collect it.';
  String get inKindOwnClaimLapsedNoMore => isArabic
      ? 'عدّى أسبوع من غير استلام، وحجزت التبرع ده مرتين قبل كده فمش هتقدر تحجزه تاني. لو استلمته فعلاً سجّل الاستلام قبل ما جمعية تانية تحجزه.'
      : 'A week passed without collection and you already claimed this donation twice, so you cannot claim it again. If you did collect it, mark it received before another charity claims it.';
  String get inKindClaimsUsedUp => isArabic
      ? 'جمعيتك حجزت التبرع ده مرتين قبل كده ومتقدرش تحجزه تاني.'
      : 'Your charity already claimed this donation twice and cannot claim it again.';
  String get inKindClaimAgain => isArabic ? 'احجزه تاني' : 'Claim it again';
  String get inKindCharityProfile =>
      isArabic ? 'بروفايل الجمعية' : 'Charity profile';
  String get inKindCharityAbout => isArabic ? 'عن الجمعية' : 'About';
  String get inKindCharityContact => isArabic ? 'التواصل' : 'Contact';
  String get inKindCharityLocation => isArabic ? 'العنوان' : 'Address';
  String get inKindCharityOpenMap =>
      isArabic ? 'افتح على الخريطة' : 'Open in maps';
  String get inKindCharityOpenFailed =>
      isArabic ? 'تعذّر فتح الرابط.' : 'Could not open the link.';
  String get inKindClaimerTitle =>
      isArabic ? 'الجمعية اللي هتستلم' : 'Charity collecting it';
  String get inKindClaimerReceivedTitle =>
      isArabic ? 'الجمعية اللي استلمت' : 'Charity that received it';
  String inKindClaimerDeadline(DateTime date) => isArabic
      ? 'لو ما استلمتش قبل ${formatDisplayDate(date)} التبرع هيتفتح لباقي الجمعيات.'
      : 'If it is not collected by ${formatDisplayDate(date)}, it opens to the other charities.';
  String get inKindDonorClaimLapsed => isArabic
      ? 'الجمعية ما استلمتش التبرع خلال أسبوع من الحجز، فاتفتح تاني لباقي الجمعيات في محافظتك.'
      : 'The charity did not collect it within a week, so it is open again to the other charities in your governorate.';
  String get inKindClaimed => isArabic
      ? 'اتحجز لجمعيتك. اتصل بالمتبرع واتفقوا على الاستلام.'
      : 'Claimed for your charity. Call the donor to arrange the handover.';
  String get inKindReceive => isArabic ? 'تم الاستلام' : 'Mark as received';
  String get inKindReceiveConfirm => isArabic
      ? 'استلمت التبرع فعلاً؟ الخطوة دي نهائية والمتبرع هيوصله إشعار.'
      : 'Did you receive it? This is final and the donor is notified.';
  String get inKindReceivedToast =>
      isArabic ? 'اتسجّل الاستلام. شكراً!' : 'Marked as received. Thank you!';
  String get inKindRelease => isArabic ? 'إلغاء الحجز' : 'Release claim';
  String get inKindReleaseConfirm => isArabic
      ? 'هترجّع التبرع لباقي الجمعيات ومش هتقدر تشوف بيانات المتبرع تاني.'
      : 'The donation goes back to the other charities and you lose access to the donor\'s contact.';
  String get inKindReleased => isArabic ? 'اتلغى الحجز.' : 'Claim released.';
  String get inKindContactTitle =>
      isArabic ? 'بيانات المتبرع' : 'Donor contact';
  String get inKindCall => isArabic ? 'اتصال' : 'Call';
  String get inKindCallFailed =>
      isArabic ? 'الجهاز ده مش بيقدر يتصل.' : 'This device cannot place calls.';
  String get inKindNoPermission => isArabic
      ? 'الحجز والاستلام لمسؤول الجمعية أو مسؤول المساعدات.'
      : 'Claiming and receiving are for the charity admin or the aid officer.';
  String get inKindPendingCharity => isArabic
      ? 'الحجز متاح بعد ما إدارة التطبيق تعتمد الجمعية.'
      : 'You can claim once the app admin approves your charity.';
  String get inKindClaimedByOther => isArabic
      ? 'التبرع ده اتحجز لجمعية تانية.'
      : 'Another charity claimed this donation.';

  // ---- Notifications ----

  String get inKindNotifyNewTitle =>
      isArabic ? 'تبرع عيني جديد في محافظتك' : 'New in-kind donation near you';
  String inKindNotifyNewBody(String title) => isArabic
      ? 'متبرع عرض «$title». افتحه واحجزه لو جمعيتك محتاجاه.'
      : 'A donor offered "$title". Open it and claim it if you need it.';
  String get inKindNotifyClaimedTitle =>
      isArabic ? 'جمعية حجزت تبرعك' : 'A charity claimed your donation';
  String inKindNotifyClaimedBody(String title, String? org) => isArabic
      ? '${org ?? 'جمعية'} حجزت «$title» وهتتواصل معاك للاستلام.'
      : '${org ?? 'A charity'} claimed "$title" and will contact you to collect it.';
  String get inKindNotifyReceivedTitle =>
      isArabic ? 'تم استلام تبرعك 🎉' : 'Your donation was received 🎉';
  String inKindNotifyReceivedBody(String title) => isArabic
      ? 'الجمعية استلمت «$title». شكراً إنك شاركت!'
      : 'The charity received "$title". Thank you for giving!';

  // ---- Errors ----

  String inKindError(String? code) => switch (code) {
    'already_claimed' => inKindClaimedByOther,
    'offer_closed' =>
      isArabic
          ? 'حالة التبرع اتغيّرت. حدّث الصفحة.'
          : 'This donation changed. Refresh the page.',
    'offer_not_found' =>
      isArabic ? 'التبرع مش موجود.' : 'This donation no longer exists.',
    'claim_limit' => inKindClaimsUsedUp,
    'no_contact_phone' =>
      isArabic
          ? 'ضيف «رقم التواصل مع المتبرعين» في بيانات الجمعية الأول (المزيد ← بيانات الجمعية)، عشان يظهر للمتبرع.'
          : 'Add a "Phone for donors" to your charity profile first (More → Charity profile) so the donor can reach you.',
    'claimer_unavailable' =>
      isArabic
          ? 'تعذّر تحميل بيانات الجمعية.'
          : 'Could not load the charity\'s details.',
    'contact_unavailable' =>
      isArabic
          ? 'بيانات المتبرع بتظهر للجمعية اللي حاجزة التبرع بس.'
          : 'Only the charity holding the claim sees the donor\'s contact.',
    'no_governorate' =>
      isArabic
          ? 'حدد محافظة الجمعية من «بيانات الجمعية» الأول.'
          : 'Set your charity\'s governorate in its profile first.',
    'charity_pending' => inKindPendingCharity,
    'permission_denied' =>
      isArabic
          ? 'مش مسموح لحسابك بالخطوة دي.'
          : 'Your account may not do this.',
    'not_org_member' =>
      isArabic
          ? 'حسابك مش مرتبط بجمعية.'
          : 'Your account is not linked to a charity.',
    'account_suspended' || 'charity_rejected' || 'charity_inactive' =>
      isArabic ? 'الجمعية موقوفة.' : 'This charity is suspended.',
    'not_signed_in' => isArabic ? 'سجّل الدخول الأول.' : 'Sign in first.',
    'firebase_unavailable' =>
      isArabic
          ? 'الخدمة مش متاحة على الجهاز ده.'
          : 'The service is not available on this device.',
    'cloudinary_not_configured' =>
      isArabic
          ? 'رفع الصور مش متظبط في النسخة دي. انشر من غير صور أو حاول بعدين.'
          : 'Photo upload is not set up in this build. Publish without photos or try later.',
    'cloudinary_file_too_large' =>
      isArabic
          ? 'الصورة كبيرة. اختار صورة أصغر.'
          : 'The photo is too large. Pick a smaller one.',
    'cloudinary_network' ||
    'cloudinary_preset_invalid' ||
    'cloudinary_upload_failed' =>
      isArabic
          ? 'تعذّر رفع الصور. اتأكد من الإنترنت وحاول تاني.'
          : 'Could not upload the photos. Check the connection and try again.',
    'in_kind_save_failed' =>
      isArabic
          ? 'تعذّر نشر التبرع. حاول تاني.'
          : 'Could not publish. Try again.',
    'in_kind_update_failed' =>
      isArabic
          ? 'تعذّر حفظ التغيير. حاول تاني.'
          : 'Could not save the change. Try again.',
    _ =>
      isArabic
          ? 'تعذّر تحميل التبرعات العينية. اسحب للتحديث.'
          : 'Could not load in-kind donations. Pull to refresh.',
  };
}

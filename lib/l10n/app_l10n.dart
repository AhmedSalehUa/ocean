import 'package:flutter/material.dart';

/// Hand-rolled localization layer. Strings live here so the project builds
/// without a codegen step. The keys match `app_en.arb` / `app_ar.arb`
/// so you can switch to `flutter gen-l10n` later without changing call sites.
class AppL10n {
  AppL10n(this.locale);
  final Locale locale;

  static const supported = [Locale('en'), Locale('ar')];

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  bool get isAr => locale.languageCode == 'ar';

  String _t(String en, String ar) => isAr ? ar : en;

  // ─── Login & shell ───
  String get appName => _t('Ocean Ship', 'أوشن شيب');
  String get tagline =>
      _t('Chain of custody,\nverified at the bay.', 'سلسلة الحراسة،\nمُتحقَّقة عند الرصيف.');
  String get loginEyebrow => _t('Representative sign-in', 'تسجيل دخول الممثل');
  String get username => _t('Username', 'اسم المستخدم');
  String get password => _t('Password', 'كلمة المرور');
  String get continueAction => _t('Continue', 'متابعة');
  String get verifyingToken => _t('Verifying token…', 'جارٍ التحقق من الرمز…');
  String get continueOffline => _t('Continue offline', 'المتابعة بدون إنترنت');
  String get offlineSessionHint => _t(
      'No internet? Enter with your last session and sync when you\'re back online.',
      'لا يوجد إنترنت؟ ادخل بجلستك الأخيرة وستتم المزامنة عند عودة الاتصال.');
  String get jwtFooter => _t('JWT · Role REPRESENTATIVE only', 'JWT · للممثلين فقط');
  String get copyright => _t('© Ocean Delivery · Audit ledger', '© أوشن للتوصيل · سجل التدقيق');

  // ─── Dashboard ───
  String greeting(String name, String role) => _t('Hi, $name · $role', 'مرحباً، $name · $role');
  String get greetingMorning => _t('Good morning', 'صباح الخير');
  String get greetingAfternoon => _t('Good afternoon', 'مساء الخير');
  String get greetingEvening => _t('Good evening', 'مساء الخير');
  String get statOpen => _t('Open', 'مفتوحة');
  String get statClosed => _t('Closed', 'مغلقة');
  String get statTotal => _t('Total', 'الإجمالي');
  String mastersToClear(int count) {
    if (isAr) {
      if (count == 0) return 'لا توجد طلبات رئيسية.';
      if (count == 1) return 'طلب رئيسي واحد للإنجاز.';
      return '$count طلبات رئيسية للإنجاز.';
    }
    if (count == 0) return 'No master orders.';
    if (count == 1) return '1 master order to clear.';
    return '$count master orders to clear.';
  }

  String get searchHint =>
      _t('Search master PO, vendor, SKU…', 'ابحث عن طلب رئيسي أو مورّد أو رمز…');
  String get openSection => _t('Open', 'مفتوحة');
  String get recentlyClosedSection => _t('Recently closed', 'مغلقة مؤخراً');
  String get vesselName => _t('Vessel name', 'اسم المركب');
  String get etaDate => _t('ETA date', 'تاريخ الوصول');
  String get portName => _t('Port', 'الميناء');
  String get masterStatusNew => _t('New', 'جديد');
  String get masterStatusInProgress => _t('In progress', 'قيد التنفيذ');
  String get masterStatusDelivered => _t('Delivered', 'مكتمل');
  String get masterStatusPartial => _t('Partial', 'جزئي');
  String get masterStatusClosed => _t('Closed', 'مغلق');
  String get masterFallbackTitle => _t('Master PO', 'أمر رئيسي');

  // ─── Delivery note ───
  String get deliveryNote => _t('Delivery note', 'مستند التسليم');
  String get deliveryNoteTemplate => _t('Template', 'غير مكتمل');
  String get deliveryNoteCompleted => _t('Completed', 'مكتمل');
  String get downloadDeliveryNote => _t('Download', 'تنزيل');
  String get uploadCompletedNote => _t('Upload filled version', 'رفع النسخة المكتملة');
  String get addFileTitle => _t('Add a file', 'إضافة ملف');
  String get chooseDocument => _t('Choose a document', 'اختيار مستند');
  String get lpoStepTitle => _t('LPO step', 'خطوة أمر الشراء');
  String get uploadLpoProof => _t('Upload LPO proof', 'رفع إثبات أمر الشراء');
  String get uploadingLpoProof => _t('Uploading LPO proof…', 'جارٍ رفع إثبات أمر الشراء…');
  String get lpoProofUploaded => _t('LPO proof uploaded', 'تم رفع إثبات أمر الشراء');
  String get lpoProofUploadFailed =>
      _t('Couldn\'t upload the LPO proof.', 'تعذّر رفع إثبات أمر الشراء.');
  String get downloadingDeliveryNote => _t('Downloading delivery note…', 'جارٍ تنزيل المستند');
  String get uploadingDeliveryNote => _t('Uploading delivery note…', 'جارٍ رفع المستند');
  String get deliveryNoteUploaded => _t('Delivery note uploaded', 'تم رفع المستند');
  String get deliveryNoteDownloadFailed =>
      _t('Couldn\'t download the delivery note.', 'تعذّر تنزيل المستند.');
  String deliveryNoteNoOpener(String fileName) => _t(
      'Downloaded, but no app on the device can open $fileName. Try installing a PDF viewer.',
      'تم التنزيل، لكن لا يوجد تطبيق على الجهاز يفتح $fileName. جرّب تثبيت قارئ PDF.');
  String get savedToDownloads =>
      _t('Saved to Downloads › Ocean Delivery', 'تم الحفظ في التنزيلات › Ocean Delivery');
  String get deliveryNoteUploadFailed =>
      _t('Couldn\'t upload the delivery note.', 'تعذّر رفع المستند.');
  String get deliveryNoteNotAvailable =>
      _t('No delivery note has been uploaded yet.', 'لم يتم رفع مستند تسليم بعد.');
  String get deliveryNoteUploadLocked => _t('Upload unlocks after the Master PO is completed.',
      'يُتاح الرفع بعد اكتمال أمر الشراء الرئيسي.');
  String get unsupportedFileType => _t('This file type isn\'t allowed.', 'نوع الملف غير مسموح.');
  String get yardFeed => _t('Yard feed', 'أخبار الساحة');

  // ─── Assistant (SUB_LOGISTICS_OFFICER) ───
  String get assistantHomeTitle => _t('My tasks', 'مهامي');
  String get assistantTasksEyebrow => _t('Assigned steps', 'الخطوات المخصصة');
  String get assistantNoTasks =>
      _t('No steps assigned to you yet.', 'لا توجد خطوات مخصصة لك بعد.');
  String get assistantRepLabel => _t('Representative', 'المندوب الأساسي');
  String get stepLevelLpo => _t('LPO step', 'خطوة أمر الشراء');
  String get stepLevelVendor => _t('Vendor step', 'خطوة المورد');
  String get stepLevelItem => _t('Item step', 'خطوة البنود');
  String itemsToCapture(int count) =>
      _t('$count item(s) to capture', '$count بند للتصوير');
  String get lpoNotSupportedYet =>
      _t('LPO step capture is coming soon.', 'تصوير خطوة أمر الشراء قريباً.');

  // ─── Assign assistant (representative) ───
  String get assignAssistant => _t('Assign assistant', 'إسناد مندوب مساعد');
  String get assignRepOnly =>
      _t('Only the representative can assign.', 'الإسناد متاح للمندوب الأساسي فقط.');
  String get assignAssistantSubtitle =>
      _t('Pick a vendor to assign steps', 'اختر مورّداً لإسناد خطواته');
  String get assignAssistantTitle => _t('Assign assistant', 'إسناد مندوب مساعد');
  String get selectAssistant => _t('Assistant', 'المندوب المساعد');
  String get selectSteps => _t('Steps to assign', 'الخطوات المُسندة');
  String get noAssistantsAvailable =>
      _t('No assistant accounts available.', 'لا توجد حسابات مساعدين متاحة.');
  String get noAssignment => _t('No assistant assigned', 'لا يوجد مندوب مساعد مُسند');
  String get saveAssignment => _t('Save assignment', 'حفظ الإسناد');
  String get clearAssignment => _t('Clear assignment', 'إلغاء الإسناد');
  String get assignmentSaved => _t('Assignment saved', 'تم حفظ الإسناد');
  String get assignmentCleared => _t('Assignment cleared', 'تم إلغاء الإسناد');
  String get assignmentSaveFailed =>
      _t('Couldn\'t save the assignment.', 'تعذّر حفظ الإسناد.');
  String get chooseAssistantAndSteps =>
      _t('Choose an assistant and at least one step.', 'اختر مندوباً مساعداً وخطوة واحدة على الأقل.');
  String get unassignedOption => _t('None (unassign)', 'بدون (إلغاء الإسناد)');
  String get currentlyAssignedTo => _t('Currently assigned to', 'مُسند حالياً إلى');

  // ─── Vendor list ───
  String get masterPurchaseOrder => _t('Master Purchase Order', 'أمر الشراء الرئيسي');
  String get vendorPos => _t('Vendor POs', 'أوامر المورّدين');
  String vendors(int count) {
    if (isAr) return count == 1 ? 'مورّد واحد' : '$count مورّدون';
    return count == 1 ? '1 vendor' : '$count vendors';
  }

  String clearedRatio(int done, int total) =>
      _t('$done/$total vendor POs cleared', '$done/$total مكتمل');
  String clearedShort(int done, int total) => _t('$done/$total cleared', '$done/$total مكتمل');
  String get mapAction => _t('Map', 'خريطة');
  String finalizedAt(String at) => _t('finalized $at', 'أُنهي في $at');

  // ─── Detail / steps ───
  String get items => _t('Items', 'البنود');
  String get stepCurrent => _t('Current step', 'الخطوة الحالية');
  String get stepCompleted => _t('Completed', 'مكتمل');
  String get stepInProgress => _t('In progress', 'قيد التنفيذ');
  String get shipmentPhoto => _t('Shipment photo', 'صورة الشحنة');
  String get itemPhoto => _t('Item photo', 'صورة البند');
  String get finalStep => _t('Final step', 'الخطوة النهائية');
  String get startVendor => _t('Start verification', 'بدء التحقق');
  String get captureShipment => _t('Capture shipment photo', 'التقاط صورة الشحنة');
  String get captureItems => _t('Capture item photos', 'التقاط صور البنود');
  String get viewProofs => _t('Proof history', 'سجل الإثبات');
  String get finalize => _t('Finalize', 'إنهاء');
  String get markMissing => _t('Mark missing', 'تحديد كمفقود');
  String get retake => _t('Retake', 'إعادة الالتقاط');
  String get submit => _t('Submit', 'إرسال');
  String get done => _t('Done', 'تم');

  // ─── Shipment capture ───
  String get shipmentCaptureTitle => _t('Shipment-level proof', 'إثبات على مستوى الشحنة');
  String get shipmentCaptureSubtitle =>
      _t('Group photo + GPS for the whole delivery', 'صورة جماعية + GPS للتسليم بأكمله');
  String get waitingGps => _t('Acquiring GPS lock…', 'جارٍ تثبيت موقع GPS…');
  String get gpsLocked => _t('GPS locked', 'تم تثبيت GPS');
  String get shutterLocked =>
      _t('Wait for GPS lock to enable shutter', 'بانتظار GPS لتمكين الالتقاط');
  String get captureNow => _t('Capture', 'التقاط');
  String get pickItemTitle => _t('Pick an item', 'اختر بنداً');
  String get capturedBadge => _t('Captured', 'تم التقاطه');
  String get takePhoto => _t('Take photo', 'التقاط صورة');
  String get uploadFromGallery => _t('Upload from gallery', 'رفع من المعرض');
  String get addAnotherPhoto => _t('Add another', 'إضافة صورة');
  String photosCaptured(int count) =>
      _t('$count photo(s) captured', '$count صورة ملتقطة');
  String submitPhotos(int count) => _t('Submit $count photos (PDF)', 'إرسال $count صور (PDF)');
  String get choosePhotoSource => _t('Add a photo', 'إضافة صورة');
  String get openSettings => _t('Open settings', 'فتح الإعدادات');
  String get gpsBlocked => _t('Location permission is required', 'إذن الموقع مطلوب');
  String get cameraBlocked => _t('Camera permission is required', 'إذن الكاميرا مطلوب');
  String get shipmentProofEyebrow => _t('SHIPMENT PROOF', 'إثبات الشحنة');
  String get frameUnloadingScene =>
      _t('Frame the entire unloading scene', 'اضبط مشهد التفريغ بالكامل');
  String get flip => _t('Flip', 'تبديل');
  String get hdr => _t('HDR', 'HDR');
  String get retry => _t('Retry', 'إعادة');

  // ─── Item loop ───
  String get itemLoopTitle => _t('Per-item verification', 'التحقق من كل بند');
  String get itemLoopSubtitle => _t('Capture proof for every line item', 'التقط إثباتاً لكل بند');
  String deliveredCount(int count) => _t('$count delivered', '$count مُسلَّمة');
  String missingCount(int count) => _t('$count missing', '$count مفقودة');
  String pendingCount(int count) => _t('$count pending', '$count قيد الانتظار');
  String itemsRemaining(int count) => _t('$count items remaining', 'بقي $count عناصر');
  String capturedItem(String code, int remaining) =>
      _t('$code captured · $remaining items remaining', 'تم التقاط $code · بقي $remaining عناصر');
  String uploadingItem(String code) => _t('Uploading photo for $code…', 'جارٍ رفع صورة $code…');
  String get uploadingShipment => _t('Uploading shipment photo…', 'جارٍ رفع صورة الشحنة…');
  String itemOfTotal(int index, int total) => _t('Item $index of $total', 'البند $index من $total');
  String uploadingBadge(int count) => _t('Uploading $count…', 'جارٍ رفع $count…');
  String failedBadge(int count) =>
      _t('$count failed · tap to retry', '$count فشل · اضغط لإعادة المحاولة');
  String get startItemCapture => _t('Start item capture', 'بدء التقاط البنود');
  String get confirmPhoto => _t('OK', 'موافق');
  String get nextItem => _t('Next', 'التالي');
  String get noPendingItems => _t('No pending items', 'لا توجد بنود معلقة');
  String markedMissingItem(String code, int remaining) => _t(
      '$code marked missing · $remaining items remaining',
      'تم تحديد $code كمفقود · بقي $remaining عناصر');
  String get allItemsCaptured => _t('All items captured', 'تم التقاط جميع البنود');
  String get markMissingTitle => _t('Mark this item as missing?', 'تحديد هذا البند كمفقود؟');
  String get markMissingBody => _t(
      "This item won't be re-introduced into this Vendor PO. The Master PO will be recomputed.",
      'لن يُعاد إدخال هذا البند في أمر المورّد. سيُعاد احتساب الأمر الرئيسي.');
  String get markRejected => _t('Reject', 'رفض');
  String get markRejectedTitle =>
      _t('Reject this item at the final step?', 'رفض هذا البند في الخطوة النهائية؟');
  String get markRejectedBody => _t(
      'Rejection is recorded against this final step only. The item stays on the PO but is flagged.',
      'يُسجَّل الرفض على الخطوة النهائية فقط. يبقى البند ضمن الأمر مع وضع علامة الرفض.');
  String get confirm => _t('Confirm', 'تأكيد');
  String get cancel => _t('Cancel', 'إلغاء');

  // ─── Proofs ───
  String get proofsTitle => _t('Proof history', 'سجل الإثبات');
  String get shipmentProofs => _t('Shipment proofs', 'إثباتات الشحنة');
  String get itemProofs => _t('Item proofs', 'إثباتات البنود');
  String get autoCompleted => _t('Auto-completed', 'إنهاء تلقائي');
  String get noProofs => _t('No proofs uploaded yet', 'لا توجد إثباتات بعد');
  String get viewOnMap => _t('View location on map', 'عرض الموقع على الخريطة');
  String get locationUnavailable =>
      _t('Location not recorded for this proof.', 'لم يتم تسجيل موقع لهذا الإثبات.');
  String get mapOpenFailed => _t('Couldn\'t open the map app.', 'تعذّر فتح تطبيق الخرائط.');
  String get imageLoadFailed => _t('Image failed to load.', 'تعذّر تحميل الصورة.');

  // ─── Finalize / handoff ───
  String get finalizeTitle => _t('Finalize Vendor PO', 'إنهاء أمر المورّد');
  String get confirmFinalDelivery => _t('Finish', 'إنهاء');
  String finalizeBody(
          {required int delivered,
          required int missing,
          required int total,
          required String outcome}) =>
      _t('$delivered delivered · $missing missing · $total total. The system will assign $outcome on submit.',
          '$delivered مُسلَّمة · $missing مفقودة · $total الإجمالي. النظام سيُسجِّل $outcome عند الإرسال.');
  String get fullyDelivered => _t('FULLY DELIVERED', 'تسليم كامل');
  String get partiallyDelivered => _t('PARTIALLY DELIVERED', 'تسليم جزئي');
  String get finalizeBlocked => _t('Resolve every item (delivered or missing) before submitting.',
      'حل كل البنود (تسليم أو مفقود) قبل الإرسال.');

  String get handoffTitle => _t('Audit row sealed', 'تم ختم سجل التدقيق');
  String get handoffBody => _t('Master PO progress recomputed. Procurement has been notified.',
      'أُعيد حساب تقدُّم الأمر الرئيسي. تم إشعار المشتريات.');
  String get backToDashboard => _t('Back to dashboard', 'العودة إلى لوحة التحكم');

  // ─── Step done ───
  String get stepDoneTitle => _t('Step complete', 'اكتملت الخطوة');
  String stepLockedHint(String requiredStepName) => _t(
      'Complete "$requiredStepName" first to unlock this step.',
      'أكمل "$requiredStepName" أولاً لفتح هذه الخطوة.');
  String get finalizeBlockedSteps =>
      _t('Finish every step before finalizing.', 'أكمل جميع الخطوات قبل الإنهاء.');
  String stepDoneSubtitle(String stepName) =>
      _t('$stepName captured and uploaded.', 'تم التقاط ورفع $stepName.');
  String get stepDoneContinue => _t('Go to next step', 'الانتقال إلى الخطوة التالية');
  String get stepDoneFinalize => _t('Finalize delivery', 'إنهاء التسليم');
  String get stepDoneReturn => _t('Return', 'رجوع');
  String get backToSteps => _t('Back to steps', 'العودة إلى الخطوات');
  String get stepNext => _t('Next step', 'الخطوة التالية');
  String get backToMyTasks => _t('Back to my tasks', 'العودة إلى مهامي');
  String get stepDoneAwaitingUploads =>
      _t('Waiting for background uploads to finish…', 'في انتظار اكتمال الرفع في الخلفية…');
  String stepDoneFailedUploads(int n) => _t('$n upload(s) failed — retry before continuing.',
      'فشل رفع $n عنصر — أعد المحاولة قبل المتابعة.');

  // ─── Settings ───
  String get languageEnglish => 'English';
  String get languageArabic => 'العربية';
  String get toggleLanguage => _t('Language', 'اللغة');
  String get logout => _t('Sign out', 'تسجيل الخروج');

  // ─── Representatives ───
  String get primaryRepresentative => _t('Primary rep', 'المندوب الرئيسي');
  String get subRepresentative => _t('Assistant', 'المندوب الفرعي');
  String get uploadedBy => _t('Uploaded by', 'تم رفعه بواسطة');
  String get peopleDetails => _t('Details', 'التفاصيل');
  String get offlineBanner => _t(
      "You're offline — changes sync when you reconnect",
      'غير متصل — ستتم المزامنة عند عودة الاتصال');
  String get syncTitle => _t('Sync', 'المزامنة');
  String get syncAllDone => _t('Everything is synced.', 'تمت مزامنة كل شيء.');
  String get syncNow => _t('Sync now', 'مزامنة الآن');
  String get syncQueued => _t('Queued', 'في الانتظار');
  String syncPending(int n) => _t('$n pending', '$n قيد الانتظار');
  String syncFailed(int n) => _t('$n failed', '$n فشل');
  String syncBannerPending(int n) =>
      _t('$n change(s) waiting to sync', '$n تغيير بانتظار المزامنة');
  String get syncBannerSyncing => _t('Syncing…', 'جارٍ المزامنة…');

  // ─── Master steps (step → vendors flow) ───
  String get masterStepsTitle => _t('Workflow steps', 'خطوات سير العمل');
  String get masterStepsEyebrow => _t('Steps', 'الخطوات');
  String get downloadSoftCopy => _t('Download LPO (PDF)', 'تحميل أمر الشراء (PDF)');
  String get softCopyUnavailable =>
      _t('Could not open the file', 'تعذّر فتح الملف');
  String get chooseStepSubtitle =>
      _t('Choose a step to see its vendors', 'اختر خطوة لعرض موردّيها');
  String get chooseVendorSubtitle =>
      _t('Choose a vendor to capture this step', 'اختر مورّداً لالتقاط هذه الخطوة');
  String get captureScopeVendor => _t(
      'One photo per vendor · across all products', 'صورة واحدة لكل مورّد · لكل المنتجات');
  String get captureScopeItem =>
      _t('Captured for each item', 'تُلتقط لكل بند على حدة');

  // Step-level assistant assignment (applies to all vendors in the step).
  String get assigneeForStep =>
      _t('Assistant for this step', 'المندوب المساعد لهذه الخطوة');
  String get notAssigned => _t('Not assigned', 'غير مُسند');
  String get captureImage => _t('Capture image', 'التقاط صورة');
  String get changeAction => _t('Change', 'تغيير');
  String get assignAcrossVendorsHint =>
      _t('Applies to all vendors in this step', 'يُطبَّق على كل الموردين في هذه الخطوة');
  String assignedToVendors(int applied, int total) => _t(
      'Assigned across $applied of $total vendors',
      'تم الإسناد على $applied من $total مورّد');
  String get finishMasterBody => _t(
      'All steps are done. Finalize every vendor PO under this order?',
      'تم إنهاء كل الخطوات. هل تريد إنهاء كل أوامر الموردين تحت هذا الأمر؟');
  String finalizedVendors(int finalized, int total) => _t(
      'Finalized $finalized of $total vendors',
      'تم إنهاء $finalized من $total مورّد');
  String get allFinalized =>
      _t('All vendor POs are already finalized.', 'كل أوامر الموردين منتهية بالفعل.');
  String get poFinished => _t('Order finalized', 'تم إنهاء الأمر');
  String get finishOrderBody => _t(
      'Finalize the whole order? This ends all its vendor POs.',
      'هل تريد إنهاء الأمر بالكامل؟ ده بينهي كل أوامر الموردين.');
  String get noStepsYet => _t('No steps on this order yet.', 'لا توجد خطوات على هذا الأمر بعد.');
  String get stepStatusCompleted => _t('Completed', 'مكتملة');
  String get stepStatusInProgress => _t('In progress', 'قيد التنفيذ');
  String get stepStatusPending => _t('Pending', 'قيد الانتظار');
  String get stepStatusNotApplicable => _t('N/A', 'لا تنطبق');
  String get stepRequired => _t('Required', 'إلزامية');
  String get stepOptional => _t('Optional', 'اختيارية');
  String get stepFinal => _t('Final', 'نهائية');
  String stepTargetsProgress(int done, int total) =>
      _t('$done/$total done', '$done/$total منجزة');
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppL10n.supported.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppL10n> load(Locale locale) async => AppL10n(locale);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

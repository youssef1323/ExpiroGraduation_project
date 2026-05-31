import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../service/prefs_keys.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  AppStrings — accessed exactly like AppColors:
//    final s = AppStrings.of(context);
//    Text(s.appName)
// ─────────────────────────────────────────────────────────────────────────────

class AppStrings {
  final bool isAr;
  AppStrings._(this.isAr);

  factory AppStrings.of(BuildContext context) {
    // Reads the Locale that MyApp pushed into the widget tree.
    final locale = Localizations.localeOf(context);
    return AppStrings._(locale.languageCode == 'ar');
  }

  // ── App ───────────────────────────────────────────────────────────────────
  String get appName          => isAr ? 'إكسبايرو'             : 'Expiro';
  String get appTagline       => isAr ? 'لا تدع الأشياء تنتهي صلاحيتها' : 'Never let things go to waste';

  // ── Splash ────────────────────────────────────────────────────────────────
  String get loading          => isAr ? 'جاري التحميل'         : 'Loading';

  // ── Onboarding ────────────────────────────────────────────────────────────
  String get skip             => isAr ? 'تخطى'                 : 'Skip';
  String get next             => isAr ? 'التالي'               : 'Next';
  String get getStarted       => isAr ? 'ابدأ الآن'            : 'Get Started';

  String get onboard1Title    => isAr ? 'لا تفوتك أي تاريخ'   : 'Never Miss a Date';
  String get onboard1Sub      => isAr
      ? 'تتبع جميع تواريخ انتهاء الصلاحية في مكان واحد — بطاقات الهوية والاشتراكات و المنتجات وغيرها.'
      : 'Track all your important expiration dates in one place — IDs, subscriptions, Products & more.';

  String get onboard2Title    => isAr ? 'احصل على تنبيهات مبكرة' : 'Get Notified Early';
  String get onboard2Sub      => isAr
      ? 'استقبل تنبيهات ذكية قبل انتهاء أي شيء لتكون دائماً في الوقت المناسب.'
      : 'Receive smart reminders before anything expires so you always have time to renew.';

  String get onboard3Title    => isAr ? 'ابقَ منظماً'           : 'Stay Organized';
  String get onboard3Sub      => isAr
      ? 'ضع كل شيء تحت السيطرة وتخلص من ضغط المستندات المنتهية الصلاحية.'
      : 'Keep everything under control and never deal with the stress of expired documents again.';

  // ── Auth — Login ──────────────────────────────────────────────────────────
  String get welcomeBack      => isAr ? 'مرحباً بعودتك 👋'     : 'Welcome Back 👋';
  String get loginSubtitle    => isAr ? 'سجّل دخولك'           : 'Login to your account';
  String get email            => isAr ? 'البريد الإلكتروني'    : 'Email';
  String get emailHint        => isAr ? 'أدخل بريدك الإلكتروني' : 'Enter your email';
  String get password         => isAr ? 'كلمة المرور'          : 'Password';
  String get passwordHint     => isAr ? 'أدخل كلمة المرور'     : 'Enter your password';
  String get forgotPassword   => isAr ? 'نسيت كلمة المرور؟'    : 'Forgot Password?';
  String get login            => isAr ? 'تسجيل الدخول'         : 'Login';
  String get noAccount        => isAr ? 'ليس لديك حساب؟'       : "Don't have an account?";
  String get register         => isAr ? 'إنشاء حساب'           : 'Register';

  // Auth errors
  String get errEnterEmail    => isAr ? 'الرجاء إدخال بريدك الإلكتروني' : 'Please enter your email';
  String get errValidEmail    => isAr ? 'الرجاء إدخال بريد إلكتروني صحيح' : 'Please enter a valid email';
  String get errEnterPassword => isAr ? 'الرجاء إدخال كلمة المرور' : 'Please enter your password';
  String get errPasswordLen   => isAr ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل' : 'Password must be at least 6 characters';
  String get errEmailNotRegistered => isAr ? 'هذا البريد غير مسجل' : 'This email is not registered';
  String get errWrongPassword      => isAr ? 'كلمة المرور غير صحيحة' : 'Incorrect password';
  String get errEmailAlreadyUsed   => isAr ? 'هذا البريد مسجل بالفعل' : 'This email is already registered';

  // ── Forgot Password & Social Login Strings ─────────────────────────────────
  String get forgotPasswordTitle   => isAr ? 'استعادة كلمة المرور' : 'Reset Password';
  String get forgotPasswordSub     => isAr ? 'أدخل بريدك الإلكتروني لاستعادة حسابك' : 'Enter your email to recover your account';
  String get otpSentNotification   => isAr ? 'رمز التحقق الوهمي الخاص بك هو: ' : 'Your mock verification code is: ';
  String get enterOtpTitle         => isAr ? 'أدخل رمز التحقق' : 'Enter Verification Code';
  String get enterOtpSub           => isAr ? 'أدخل الرمز المكون من 4 أرقام المرسل لبريدك' : 'Enter the 4-digit code sent to your email';
  String get errInvalidOtp         => isAr ? 'رمز التحقق غير صحيح' : 'Invalid verification code';
  String get createNewPassTitle    => isAr ? 'إنشاء كلمة مرور جديدة' : 'Create New Password';
  String get createNewPassSub      => isAr ? 'يجب أن تكون كلمة المرور الجديدة مختلفة' : 'Your new password must be different';
  String get resetSuccessTitle     => isAr ? 'تم تغيير كلمة المرور' : 'Password Reset Success';
  String get resetSuccessSub       => isAr ? 'تم تحديث كلمة المرور بنجاح. يمكنك الآن تسجيل الدخول.' : 'Your password has been reset successfully. You can now login.';
  String get verifyCodeBtn         => isAr ? 'تحقق من الرمز' : 'Verify Code';
  String get resetPasswordBtn      => isAr ? 'إعادة تعيين كلمة المرور' : 'Reset Password';
  String get linkedAccountsTitle   => isAr ? 'الحسابات المرتبطة' : 'Linked Accounts';
  String get linkAccountBtn        => isAr ? 'ربط الحساب' : 'Link Account';
  String get accountLinkedSuccess  => isAr ? 'تم ربط الحساب بنجاح!' : 'Account linked successfully!';
  String get alreadyLinked         => isAr ? 'مرتبط بالفعل' : 'Already Linked';
  
  // Social login specific simulation
  String get googleAccountSelect   => isAr ? 'اختر حساباً للمتابعة إلى إكسبايرو' : 'Choose an account to continue to Expiro';
  String get useAnotherAccount     => isAr ? 'استخدام حساب آخر' : 'Use another account';
  String get fbPermissionRequest   => isAr ? 'يطلب إكسبايرو الوصول إلى اسمك وصورتك الشخصية.' : 'Expiro requests access to your name and profile picture.';
  String get continueAsFb          => isAr ? 'متابعة باسم ' : 'Continue as ';
  String get appleIdSignIn         => isAr ? 'تسجيل الدخول باستخدام Apple ID' : 'Sign in with Apple ID';
  String get shareMyEmail          => isAr ? 'مشاركة بريدي الإلكتروني' : 'Share My Email';
  String get hideMyEmail           => isAr ? 'إخفاء بريدي الإلكتروني' : 'Hide My Email';
  String get continueApple         => isAr ? 'متابعة بكلمة المرور / FaceID' : 'Continue with Password / FaceID';
  String get authenticatingSocial  => isAr ? 'جاري التحقق...' : 'Authenticating...';

  // ── Auth — Register ───────────────────────────────────────────────────────
  String get noAccountQ      => isAr ? 'ليس لديك حساب؟'        : "Don't have account?";
  String get registerSub     => isAr ? 'سجّل للبدء'            : 'Register to get started';
  String get fullName        => isAr ? 'الاسم الكامل'           : 'Full Name';
  String get fullNameHint    => isAr ? 'أدخل اسمك الكامل'      : 'Enter your full name';
  String get confirmPassword => isAr ? 'تأكيد كلمة المرور'     : 'Confirm Password';
  String get confirmPassHint => isAr ? 'أكّد كلمة المرور'      : 'Confirm your password';
  String get alreadyAccount  => isAr ? 'لديك حساب بالفعل؟ '    : 'Already have an account? ';

  // Register errors
  String get errEnterName    => isAr ? 'الرجاء إدخال اسمك'     : 'Please enter your name';
  String get errNameLen      => isAr ? 'الاسم يجب أن يكون حرفين على الأقل' : 'Name must be at least 2 characters';
  String get errEnterConfirm => isAr ? 'الرجاء تأكيد كلمة المرور' : 'Please confirm your password';
  String get errPassMatch    => isAr ? 'كلمتا المرور غير متطابقتين' : 'Passwords do not match';

  // ── Home Screen ───────────────────────────────────────────────────────────
  String get totalItems      => isAr ? 'إجمالي المنتجات'       : 'Total Items';
  String get expireSoon      => isAr ? 'تنتهي قريباً'          : 'Expire Soon';
  String get expired         => isAr ? 'منتهية الصلاحية'       : 'Expired';
  String get all             => isAr ? 'الكل'                  : 'All';
  String get fav             => isAr ? 'المفضلة'               : 'Fav';
  String get soon            => isAr ? 'تنتهي قريباً'                : 'Soon';
  String get fresh           => isAr ? 'صالحة'                 : 'Fresh';
  String get addItem         => isAr ? 'إضافة منتج'            : 'Add Item';
  String get searchHint      => isAr ? 'ابحث عن منتج...'       : 'Search items...';

  String get noResults       => isAr ? 'لا نتائج لـ'           : 'No results for';
  String get noFavs          => isAr
      ? 'لا مفضلات بعد.\nاسحب يميناً على أي منتج لإضافته!'
      : 'No favorites yet.\nSwipe right on any item to add it!';
  String get noItems         => isAr ? 'لا توجد منتجات بعد. أضف منتجك الأول!' : 'No items yet. Add your first item!';

  // Item card
  String get qty             => isAr ? 'الكمية:'               : 'Qty:';
  String get edit            => isAr ? 'تعديل'                 : 'Edit';
  String get delete          => isAr ? 'حذف'                   : 'Delete';
  String get favorite        => isAr ? 'مفضلة'                 : 'Favorite';
  String get removeFav       => isAr ? 'إلغاء المفضلة'         : 'Remove Fav';

  String daysAgo(int d)     => isAr ? 'انتهت منذ $d يوم'       : 'Expires ${d} day(s) ago';
  String get expiresToday    => isAr ? 'تنتهي اليوم'            : 'Expires today';
  String expiresIn(int d)   => isAr ? 'تنتهي خلال $d يوم'      : 'Expires in $d day(s)';

  String addedFav(String n) => isAr ? '"$n" أضيفت للمفضلة'     : '"$n" added to Favorites';
  String removedFav(String n)=> isAr ? '"$n" أزيلت من المفضلة' : '"$n" removed from Favorites';
  String deletedItem(String n)=> isAr ? '"$n" تم الحذف'         : '"$n" deleted';
  String get undo            => isAr ? 'تراجع'                  : 'UNDO';

  // Add / Edit Sheet
  String get addNewItem      => isAr ? 'إضافة منتج جديد'       : 'Add New Item';
  String get editItem        => isAr ? 'تعديل المنتج'          : 'Edit Item';
  String get productType     => isAr ? 'نوع المنتج'            : 'Product Type';
  String get itemName        => isAr ? 'اسم المنتج'            : 'Item Name';
  String get itemNameHint    => isAr ? 'مثال: حليب، دواء، كريم' : 'e.g., Milk, Medicine, Face Cream';
  String get quantity        => isAr ? 'الكمية'                : 'Quantity';
  String get expirationDate  => isAr ? 'تاريخ الانتهاء'        : 'Expiration Date';
  String get dateHint        => isAr ? 'يوم/شهر/سنة'           : 'mm/dd/yyyy';
  String get saveChanges     => isAr ? 'حفظ التغييرات'         : 'Save Changes';
  String get errItemName     => isAr ? 'الرجاء إدخال اسم المنتج' : 'Please enter item name';
  String get errSelectDate   => isAr ? 'الرجاء اختيار تاريخ الانتهاء' : 'Please select an expiration date';

  // Barcode Scanner Strings
  String get scanBarcode            => isAr ? 'مسح الباركود' : 'Scan Barcode';
  String get scanning               => isAr ? 'جاري المسح...' : 'Scanning...';
  String get productNotFound        => isAr ? 'لم يتم العثور على المنتج في قاعدة البيانات' : 'Product not found in database';
  String get barcodeLookupFailed    => isAr ? 'فشل الاتصال بالإنترنت للبحث عن المنتج' : 'Internet connection failed during lookup';
  String get scanSuccess            => isAr ? 'تم العثور على المنتج بنجاح!' : 'Product found successfully!';
  String get cameraPermissionReq    => isAr ? 'مطلوب إذن الكاميرا لمسح الباركود' : 'Camera permission is required to scan';
  String get cameraPermissionSet    => isAr ? 'يرجى تفعيل إذن الكاميرا من إعدادات النظام' : 'Please enable camera permission in system settings';
  String get lookingUpProduct        => isAr ? 'جاري البحث عن تفاصيل المنتج...' : 'Looking up product details...';
  String get alignBarcode           => isAr ? 'ضع الباركود داخل الإطار لمسحه تلقائياً' : 'Align the barcode inside the frame to scan';

  // Product types
  String get typeFood        => isAr ? 'طعام'                  : 'Food';
  String get typeDairy       => isAr ? 'ألبان'                 : 'Dairy';
  String get typeMeat        => isAr ? 'لحوم'                  : 'Meat';
  String get typeVeg         => isAr ? 'خضروات'                : 'Vegetables';
  String get typeMed         => isAr ? 'دواء'                  : 'Medicine';
  String get typeCosm        => isAr ? 'تجميل'                 : 'Cosmetics';
  String get typeHouse       => isAr ? 'منزلية'                : 'Household';
  String get typeOther       => isAr ? 'أخرى'                  : 'Other';

  // Helper — استخدمه في أي شاشة بدل item.type.label
  String typeLabelFromType(dynamic type) {
    final name = type.toString().split('.').last;
    switch (name) {
      case 'food':        return typeFood;
      case 'dairy':       return typeDairy;
      case 'meat':        return typeMeat;
      case 'vegetables':  return typeVeg;
      case 'medicine':    return typeMed;
      case 'cosmetics':   return typeCosm;
      case 'household':   return typeHouse;
      default:            return typeOther;
    }
  }

  // Status labels
  String get statusExpired   => isAr ? 'منتهية'                : 'Expired';
  String get statusSoon      => isAr ? 'قريباً'                : 'Soon';
  String get statusFresh     => isAr ? 'صالحة'                 : 'Fresh';

  // Helper للـ ItemStatus — استخدمه بدل item.statusLabel
  String statusLabelStr(dynamic status) {
    final name = status.toString().split('.').last;
    switch (name) {
      case 'expired': return statusExpired;
      case 'soon':    return statusSoon;
      default:        return statusFresh;
    }
  }

  // ── Stats Screen ──────────────────────────────────────────────────────────
  String get statistics      => isAr ? 'الإحصائيات'            : 'Statistics';
  String get statsSubtitle   => isAr ? 'تتبع رؤى مخزونك'      : 'Track your inventory insights';
  String get categories      => isAr ? 'الفئات'               : 'Categories';
  String get freshItems      => isAr ? 'منتجات صالحة'          : 'Fresh Items';
  String get statusDist      => isAr ? 'توزيع الحالة'          : 'Status Distribution';
  String get itemsByCategory => isAr ? 'المنتجات حسب الفئة'   : 'Items by Category';
  String get noData          => isAr ? 'لا بيانات'             : 'No data';
  String get noDataYet       => isAr ? 'لا بيانات بعد'         : 'No data yet';

  // ── Settings Screen ───────────────────────────────────────────────────────
  String get settings        => isAr ? 'الإعدادات'             : 'Settings';
  String get settingsSub     => isAr ? 'خصّص تجربتك'           : 'Customize your experience';
  String get appearance      => isAr ? 'المظهر'                : 'Appearance';
  String get darkMode        => isAr ? 'الوضع الليلي'          : 'Dark Mode';
  String get darkModeSub     => isAr ? 'التبديل بين الوضع الفاتح والداكن' : 'Switch between light and dark themes';
  String get language        => isAr ? 'اللغة'                 : 'Language';
  String get languageSub     => isAr ? 'العربية / الإنجليزية'  : 'Arabic / English';
  String get arabic          => isAr ? '🇸🇦  العربية'           : '🇸🇦  Arabic';
  String get english         => isAr ? '🇬🇧  الإنجليزية'        : '🇬🇧  English';

  String get notifications   => isAr ? 'الإشعارات'             : 'Notifications';
  String get enableNotif     => isAr ? 'تفعيل الإشعارات'       : 'Enable Notifications';
  String get enableNotifSub  => isAr ? 'احصل على إشعارات للمنتجات المنتهية' : 'Get notified about expiring items';
  String get remindBefore    => isAr ? 'التذكير قبل انتهاء الصلاحية' : 'Remind me before expiry';
  String get remindBeforeSub => isAr ? 'اختر مدة التذكير المبكر' : 'Choose how early you want to be notified';
  String get days            => isAr ? '📅  أيام'              : '📅  Days';
  String get months          => isAr ? '🗓  أشهر'              : '🗓  Months';

  String get testInstant     => isAr ? 'اختبار إشعار فوري'     : 'Test Instant Notification';
  String get testScheduled   => isAr ? 'اختبار مجدول (10 ثواني)' : 'Test Scheduled (10 sec)';
  String get instantSent     => isAr ? 'أُرسل الإشعار الفوري!' : 'Instant test sent — check now!';
  String get scheduledSent   => isAr ? 'مجدول بعد 10 ثواني، أغلق التطبيق!' : 'Scheduled → 10 sec, exit app!';

  String get dataManagement  => isAr ? 'إدارة البيانات'        : 'Data Management';
  String get exportData      => isAr ? 'تصدير البيانات'        : 'Export Data';
  String get exportCSV       => isAr ? 'تصدير كـ CSV (جداول)' : 'Export as CSV (Spreadsheet)';
  String get exportPDF       => isAr ? 'تصدير كـ PDF (مستند للطباعة)' : 'Export as PDF (Printable)';
  String get selectExportFormat => isAr ? 'اختر صيغة التصدير' : 'Select Export Format';
  String get generatingExport => isAr ? 'جاري تجهيز الملف للتصدير...' : 'Preparing file for export...';
  String get exportError     => isAr ? 'حدث خطأ أثناء تصدير البيانات' : 'An error occurred during export';
  String get pdfReportTitle  => isAr ? 'تقرير المنتجات وصلاحيتها' : 'Product Expiration Report';
  String get clearAllItems   => isAr ? 'مسح جميع المنتجات'     : 'Clear All Items';
  String get clearAllConfirm => isAr
      ? 'هل أنت متأكد أنك تريد حذف جميع المنتجات؟ لا يمكن التراجع عن هذا.'
      : 'Are you sure you want to delete all items? This cannot be undone.';
  String clearAllMsg(int n)  => isAr
      ? 'هل تريد حذف $n منتج؟ لا يمكن التراجع.'
      : 'Are you sure you want to delete all $n items? This cannot be undone.';
  String get cancel          => isAr ? 'إلغاء'                 : 'Cancel';
  String get confirm         => isAr ? 'تأكيد'                 : 'Confirm';
  String get cleared         => isAr ? 'تم مسح جميع المنتجات' : 'All items cleared';
  String get exported        => isAr ? 'تم تصدير البيانات بنجاح.' : 'Your data has been exported successfully.';
  String get ok              => isAr ? 'حسناً'                  : 'OK';
  String get export          => isAr ? 'تصدير'                  : 'Export';

  String get about           => isAr ? 'حول'                   : 'About';
  String get version         => isAr ? 'الإصدار'               : 'Version';
  String get storage         => isAr ? 'التخزين'               : 'Storage';
  String get localStorage    => isAr ? 'الجهاز المحلي'         : 'Local Device';
  String get localStorageMsg => isAr
      ? 'بياناتك محفوظة على جهازك. صدّر بياناتك بانتظام للاحتفاظ بنسخة احتياطية.'
      : 'All your items are saved on your device. Export your data regularly to keep a backup.';
  String get localStorageTitle => isAr ? 'بياناتك محفوظة محلياً' : 'Your data is stored locally';

  // ── Profile Screen ────────────────────────────────────────────────────────
  String get profile         => isAr ? 'الملف الشخصي'          : 'Profile';
  String get editProfile     => isAr ? 'تعديل الملف الشخصي'    : 'Edit Profile';
  String get allItems        => isAr ? 'جميع المنتجات'          : 'All Items';
  String get expiringSoon    => isAr ? 'تنتهي قريباً'           : 'Expiring Soon';
  String get seeAll          => isAr ? 'عرض الكل'               : 'See all';
  String get allFresh        => isAr ? 'جميع المنتجات صالحة!'  : 'All items are fresh!';

  // Profile settings tiles
  String get notifSettings   => isAr ? 'إعدادات الإشعارات'     : 'Notification Settings';
  String get appearanceTile  => isAr ? 'المظهر'                : 'Appearance';
  String get backupRestore   => isAr ? 'النسخ الاحتياطي والاستعادة' : 'Backup & Restore';
  String get logout          => isAr ? 'تسجيل الخروج'          : 'Log Out';

  // Profile days labels
  String get today           => isAr ? 'اليوم!'                : 'Today!';
  String get oneDayLeft      => isAr ? 'يوم واحد متبقٍ'        : '1 day left';
  String daysLeft(int d)     => isAr ? '$d أيام متبقية'        : '$d days left';
  String get expiredLabel    => isAr ? 'منتهية!'               : 'Expired!';

  // Profile photo
  String get profilePhoto    => isAr ? 'صورة الملف الشخصي'     : 'Profile Photo';
  String get choosePhoto     => isAr ? 'اختر طريقة إضافة صورتك' : 'Choose how to set your photo';
  String get takePhoto       => isAr ? 'التقاط صورة'           : 'Take a Photo';
  String get useCamera       => isAr ? 'استخدم الكاميرا'       : 'Use your camera';
  String get chooseGallery   => isAr ? 'اختر من المعرض'        : 'Choose from Gallery';
  String get browsePhotos    => isAr ? 'تصفح صورك'             : 'Browse your photos';
  String get removePhoto     => isAr ? 'إزالة الصورة'          : 'Remove Photo';
  String get useDefault      => isAr ? 'استخدم الصورة الافتراضية' : 'Use default avatar';
  String get imgError        => isAr ? 'تعذّر تحميل الصورة'    : 'Could not load image';
  String get name            => isAr ? 'الاسم'                 : 'Name';
  String get nameHint        => isAr ? 'اسمك'                  : 'Your name';

  // Logout dialog
  String get logoutQ         => isAr ? 'تسجيل الخروج؟'         : 'Log Out?';
  String get logoutMsg       => isAr
      ? 'هل أنت متأكد أنك تريد تسجيل الخروج؟ يمكنك تسجيل الدخول مرة أخرى في أي وقت.'
      : "Are you sure you want to log out?\nYou can log back in anytime.";

  // ── Contact & About ───────────────────────────────────────────────────────
  String get contactUs       => isAr ? 'تواصل معنا'            : 'Contact Us';
  String get hereToHelp      => isAr ? 'نحن هنا للمساعدة!'     : "We're here to help!";
  String get reachOut        => isAr ? 'تواصل معنا عبر أي من المنصات التالية' : 'Reach out through any of the channels below';

  String get aboutUs         => isAr ? 'عنّا'                  : 'About Us';
  String get ourMission      => isAr ? 'مهمتنا'                : 'Our Mission';
  String get ourMissionBody  => isAr
      ? 'إكسبايرو صُمِّم لمساعدتك على تتبع تواريخ انتهاء الصلاحية بسهولة — من الطعام والدواء إلى مستحضرات التجميل والمنتجات المنزلية — حتى لا يضيع شيء.'
      : 'Expiro was built to help you track expiration dates effortlessly — from food and medicine to cosmetics and household items — so nothing goes to waste.';
  String get privacyFirst    => isAr ? 'الخصوصية أولاً'        : 'Privacy First';
  String get privacyBody     => isAr
      ? 'جميع بياناتك محفوظة محلياً على جهازك. لا نجمع أو نشارك أي معلومات شخصية. منتجاتك ملكك وحدك.'
      : "All your data is stored locally on your device. We don't collect or share any personal information. Your items are yours alone.";
  String get madeWithLove    => isAr ? 'صُنع بكل حب'           : 'Made with Love';
  String get madeBody        => isAr
      ? 'صُمِّم وطُوِّر ليكون بسيطاً وسريعاً وجميلاً. نعمل باستمرار على تحسين تجربتك.'
      : "Designed and developed to be simple, fast, and beautiful. We're constantly working to improve your experience.";
  String get copyright       => isAr ? '© 2025 إكسبايرو. جميع الحقوق محفوظة.' : '© 2025 Expiro. All rights reserved.';

  // Nav bar
  String get home            => isAr ? 'الرئيسية'              : 'Home';
  String get stats           => isAr ? 'الإحصائيات'            : 'Stats';

  // ── Notification strings (used inside NotificationService) ────────────────
  String expiringIn(String label, String type) =>
      isAr ? 'تنتهي خلال $label  •  $type' : 'Expiring in $label  •  $type';
  String expiresDay(String when, String type) =>
      isAr ? 'تنتهي $when  •  $type'         : 'Expires $when  •  $type';
  String get expiresTodayNotif => isAr ? 'تنتهي اليوم'         : 'Expires TODAY';
  String get expiresTomorrow   => isAr ? 'غداً'                 : 'TOMORROW';

  // Day/month labels
  String dayLabel(int v)    => isAr ? (v == 1 ? 'يوم واحد'   : '$v أيام')  : (v == 1 ? '1 day'   : '$v days');
  String monthLabel(int v)  => isAr ? (v == 1 ? 'شهر واحد'   : '$v أشهر') : (v == 1 ? '1 month' : '$v months');
}

// ─────────────────────────────────────────────────────────────────────────────
//  Language helpers — call from MyApp to switch language
// ─────────────────────────────────────────────────────────────────────────────

Future<Locale> loadSavedLocale() async {
  final prefs   = await SharedPreferences.getInstance();
  final langCode = prefs.getString(PrefsKeys.language) ?? 'en';
  return Locale(langCode);
}

Future<void> saveLocale(String langCode) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(PrefsKeys.language, langCode);
}
import 'package:flutter/material.dart';

/// App strings for localization. Use [AppStrings.get(locale)] in UI.
abstract class AppStrings {
  String get appTitle;
  String get appSubtitle;
  String get email;
  String get password;
  String get forgotPassword;
  String get login;
  String get signUp;
  String get dontHaveAccount;
  String get alreadyHaveAccount;
  String get createAccount;
  String get fullName;
  String get confirmPassword;
  String get signUpSuccessful;
  String get cityOptional;
  String get neighborhoodOptional;
  String get cityNeighborhoodNote;
  String get tellUsAboutYou;
  String get favoriteGenres;
  String get favoriteGenresRequired;
  String get languagesLabel;
  String get languagesRequired;
  String get nameRequired;
  String get selectAtLeastOneGenre;
  String get selectAtLeastOneLanguage;
  String get finish;
  String get setUpProfile;
  String get yourNeighborhood;
  String get neighborhoodName;
  String get neighborhoodHint;
  String get neighborhoodLabel;
  String get cancel;
  String get ok;
  String get welcome;
  String get loggedInAs;
  String get comingSoon;
  String get editProfile;
  String get profileSetup;
  String get uploadPhotoOptional;
  String get bioOptional;
  String get save;
  String get profilePhoto;
  String get bio;
  String get saveSuccess;
  String get viewProfile;
  String get city;
  String get neighborhood;
  String get genres;
  String get languages;
  String get noBio;
  String get retry;
  String get logout;
  String get pleaseSignInAgain;
  String get languageEn;
  String get languageAr;
  String get verifyEmailTitle;
  String get verifyEmailMessage;
  String get resendVerificationEmail;
  String get iveVerified;
  String get verificationEmailSent;
  String get notVerifiedYet;
  String get checkSpamFolder;

  // Google & Phone Authentication
  String get signInWithGoogle;
  String get signInWithPhone;
  String get phoneNumber;
  String get enterPhoneNumber;
  String get verifyPhoneNumber;
  String get enterOtp;
  String get otpCodeSent;
  String get resendOtp;
  String get signInWithGoogleFailed;
  String get phoneVerificationFailed;
  String get invalidOtp;
  String get continueButton;
  String get orContinueWith;
  String get landingTagline;

  // Add Book
  String get addBook;
  String get bookTitle;
  String get author;
  String get bookLanguageLabel;
  String get conditionLabel;
  String get descriptionOptional;
  String get bookPhotoRequired;
  String get searchGoogleBooks;
  String get upgradeToPremiumForUnlimitedBooks;
  String get addBookSuccess;
  String get upgradeToPremium;

  // Nav / Shell
  String get home;
  String get bookClubs;

  // Swap Feed (Home)
  String get searchBooksHint;
  String get filter;
  String get all;
  String get noBooksAvailable;
  String get locationLabel;
  String get requestSwap;
  String get descriptionLabel;
  String get yourListing;
  String get selectBookToOffer;
  String get requestSwapMessageHint;
  String get requestSent;
  String get sendRequest;
  String get noBooksToOfferForSwap;
  String get requests;
  String get received;
  String get sent;
  String get history;
  String get accept;
  String get decline;
  String get openChat;
  String get swapAccepted;
  String get coordinateMeetupMessage;
  String get declineReasonTitle;
  String get declineReasonLocation;
  String get declineReasonBookPreference;
  String get declineReasonAlreadySwapped;

  // My Books Screen
  String get myBooks;
  String get myClubs;
  String get messages;
  String get noMyBooks;
  String get markAsSwapped;
  String get markAsAvailable;
  String get deleteBook;
  String get deleteBookConfirm;
  String get bookDeleted;
  String get available;
  String get swapped;
  String get edit;

  /// Display label for city option (key is from AppConstants.egyptianCities).
  String cityOptionLabel(String key);

  /// Display label for genre option (key is from AppConstants.bookGenres).
  String genreOptionLabel(String key);

  /// Display label for language option (key is from AppConstants.languages).
  String languageOptionLabel(String key);

  /// Display label for neighborhood option (Cairo/Alexandria/Other).
  String neighborhoodOptionLabel(String key);

  /// Display label for book condition (Like New, Good, Fair, Poor).
  String bookConditionOptionLabel(String key);

  /// Display label for book language (Arabic, English, Both).
  String bookLanguageOptionLabel(String key);

  static AppStrings get(Locale locale) {
    if (locale.languageCode == 'ar') return _AppStringsAr();
    return _AppStringsEn();
  }
}

class _AppStringsEn extends AppStrings {
  @override
  String get appTitle => 'Ketabna';
  @override
  String get appSubtitle => 'Swap It!';
  @override
  String get email => 'Email';
  @override
  String get password => 'Password';
  @override
  String get forgotPassword => 'Forgot Password?';
  @override
  String get login => 'Login';
  @override
  String get signUp => 'Sign Up';
  @override
  String get dontHaveAccount => "Don't have an account? ";
  @override
  String get alreadyHaveAccount => 'Already have an account? ';
  @override
  String get createAccount => 'Create Account';
  @override
  String get fullName => 'Full Name';
  @override
  String get confirmPassword => 'Confirm Password';
  @override
  String get signUpSuccessful => 'Sign up successful!';
  @override
  String get cityOptional => 'City (optional)';
  @override
  String get neighborhoodOptional => 'Neighborhood (optional)';
  @override
  String get cityNeighborhoodNote =>
      'City and neighborhood are optional here but required for swapping books.';
  @override
  String get tellUsAboutYou => 'Tell us a bit about you';
  @override
  String get favoriteGenres => 'Favorite genres';
  @override
  String get favoriteGenresRequired => 'Favorite genres (required)';
  @override
  String get languagesLabel => 'Languages';
  @override
  String get languagesRequired => 'Languages (required)';
  @override
  String get nameRequired => 'Please enter your name.';
  @override
  String get selectAtLeastOneGenre => 'Please select at least one genre.';
  @override
  String get selectAtLeastOneLanguage => 'Please select at least one language.';
  @override
  String get finish => 'Finish';
  @override
  String get setUpProfile => 'Set up your profile';
  @override
  String get yourNeighborhood => 'Your neighborhood';
  @override
  String get neighborhoodName => 'Neighborhood name';
  @override
  String get neighborhoodHint => 'e.g. Agouza, Hadayek El Maadi';
  @override
  String get neighborhoodLabel => 'Neighborhood';
  @override
  String get cancel => 'Cancel';
  @override
  String get ok => 'OK';
  @override
  String get welcome => 'Welcome to Ketabna!';
  @override
  String get loggedInAs => 'Logged in as: ';
  @override
  String get comingSoon => 'Profile and other features coming soon...';
  @override
  String get editProfile => 'Edit profile';
  @override
  String get profileSetup => 'Profile setup';
  @override
  String get uploadPhotoOptional => 'Upload profile photo (optional)';
  @override
  String get bioOptional => 'Bio (optional)';
  @override
  String get save => 'Save';
  @override
  String get profilePhoto => 'Profile photo';
  @override
  String get bio => 'Bio';
  @override
  String get saveSuccess => 'Profile saved.';
  @override
  String get viewProfile => 'Profile';
  @override
  String get city => 'City';
  @override
  String get neighborhood => 'Neighborhood';
  @override
  String get genres => 'Genres';
  @override
  String get languages => 'Languages';
  @override
  String get noBio => 'No bio yet.';
  @override
  String get retry => 'Retry';
  @override
  String get logout => 'Logout';
  @override
  String get pleaseSignInAgain => 'Please sign in again';
  @override
  String get languageEn => 'EN';
  @override
  String get languageAr => 'ع';
  @override
  String get verifyEmailTitle => 'Verify your email';
  @override
  String get verifyEmailMessage =>
      'We sent a verification link to your email. Please open the link to verify your account.';
  @override
  String get resendVerificationEmail => 'Resend verification email';
  @override
  String get iveVerified => "I've verified my email";
  @override
  String get verificationEmailSent =>
      'Verification email sent. Check your inbox.';
  @override
  String get notVerifiedYet =>
      'Not verified yet. Open the link we sent to your email.';
  @override
  String get checkSpamFolder =>
      "If you don't see the email, check your spam or junk folder.";

  // Google & Phone Authentication
  @override
  String get signInWithGoogle => 'Sign in with Google';
  @override
  String get signInWithPhone => 'Sign in with Phone';
  @override
  String get phoneNumber => 'Phone Number';
  @override
  String get enterPhoneNumber => 'Enter your phone number';
  @override
  String get verifyPhoneNumber => 'Verify Phone Number';
  @override
  String get enterOtp => 'Enter OTP';
  @override
  String get otpCodeSent => 'Verification code sent to your phone';
  @override
  String get resendOtp => 'Resend code';
  @override
  String get signInWithGoogleFailed => 'Failed to sign in with Google';
  @override
  String get phoneVerificationFailed => 'Phone verification failed';
  @override
  String get invalidOtp => 'Invalid verification code';
  @override
  String get continueButton => 'Continue';
  @override
  String get orContinueWith => 'Or continue with';
  @override
  String get landingTagline => 'Swap books with readers near you';

  // Add Book
  @override
  String get addBook => 'Add Book';
  @override
  String get bookTitle => 'Title';
  @override
  String get author => 'Author';
  @override
  String get bookLanguageLabel => 'Language';
  @override
  String get conditionLabel => 'Condition';
  @override
  String get descriptionOptional => 'Description (optional)';
  @override
  String get bookPhotoRequired => 'Book photo (required)';
  @override
  String get searchGoogleBooks => 'Search Google Books';
  @override
  String get upgradeToPremiumForUnlimitedBooks =>
      'Upgrade to Premium for unlimited books';
  @override
  String get addBookSuccess => 'Book added successfully.';
  @override
  String get upgradeToPremium => 'Upgrade to Premium';

  // Nav / Shell
  @override
  String get home => 'Home';
  @override
  String get bookClubs => 'Clubs';

  // Swap Feed (Home)
  @override
  String get searchBooksHint => 'Search by title or author';
  @override
  String get filter => 'Filters';
  @override
  String get all => 'All';
  @override
  String get noBooksAvailable => 'No books available for swap';
  @override
  String get locationLabel => 'Location';
  @override
  String get requestSwap => 'Request Swap';
  @override
  String get descriptionLabel => 'Description';
  @override
  String get yourListing => 'Your listing';
  @override
  String get selectBookToOffer => 'Select your book to offer';
  @override
  String get requestSwapMessageHint =>
      'Introduce yourself, suggest meetup location (optional)';
  @override
  String get requestSent => 'Request sent!';
  @override
  String get sendRequest => 'Send request';
  @override
  String get noBooksToOfferForSwap =>
      'You have no books listed to offer. Add books in My Books first.';
  @override
  String get requests => 'Requests';
  @override
  String get received => 'Received';
  @override
  String get sent => 'Sent';
  @override
  String get history => 'History';
  @override
  String get accept => 'Accept';
  @override
  String get decline => 'Decline';
  @override
  String get openChat => 'Open chat';
  @override
  String get swapAccepted => 'Swap accepted! ✅';
  @override
  String get coordinateMeetupMessage =>
      'Great! Let\'s coordinate when and where to meet.';
  @override
  String get declineReasonTitle => 'Reason for declining (optional)';
  @override
  String get declineReasonLocation => 'Location doesn\'t work';
  @override
  String get declineReasonBookPreference => 'Book preference';
  @override
  String get declineReasonAlreadySwapped => 'Already swapped this book';

  // My Books Screen
  @override
  String get myBooks => 'My Books';
  @override
  String get myClubs => 'My Clubs';
  @override
  String get messages => 'Messages';
  @override
  String get noMyBooks => 'You haven\'t listed any books yet';
  @override
  String get markAsSwapped => 'Mark as Swapped';
  @override
  String get markAsAvailable => 'Mark as Available';
  @override
  String get deleteBook => 'Delete Book';
  @override
  String get deleteBookConfirm => 'Are you sure you want to delete this book?';
  @override
  String get bookDeleted => 'Book deleted successfully';
  @override
  String get available => 'Available';
  @override
  String get swapped => 'Swapped';
  @override
  String get edit => 'Edit';

  @override
  String cityOptionLabel(String key) => key;

  @override
  String genreOptionLabel(String key) => key;

  @override
  String languageOptionLabel(String key) => key;

  @override
  String neighborhoodOptionLabel(String key) => key;

  @override
  String bookConditionOptionLabel(String key) => key;

  @override
  String bookLanguageOptionLabel(String key) => key;
}

class _AppStringsAr extends AppStrings {
  @override
  String get appTitle => 'كتابنا';
  @override
  String get appSubtitle => 'بدل كتابك';
  @override
  String get email => 'البريد الإلكتروني';
  @override
  String get password => 'كلمة المرور';
  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';
  @override
  String get login => 'تسجيل الدخول';
  @override
  String get signUp => 'إنشاء حساب';
  @override
  String get dontHaveAccount => 'ليس لديك حساب؟ ';
  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟ ';
  @override
  String get createAccount => 'إنشاء حساب';
  @override
  String get fullName => 'الاسم الكامل';
  @override
  String get confirmPassword => 'تأكيد كلمة المرور';
  @override
  String get signUpSuccessful => 'تم إنشاء الحساب بنجاح!';
  @override
  String get cityOptional => 'المدينة (اختياري)';
  @override
  String get neighborhoodOptional => 'المنطقة (اختياري)';
  @override
  String get cityNeighborhoodNote =>
      'المدينة والمنطقة اختياريان هنا لكن مطلوبان عند تبديل الكتب.';
  @override
  String get tellUsAboutYou => 'اخبرنا عنك قليلاً';
  @override
  String get favoriteGenres => 'الأنواع المفضلة';
  @override
  String get favoriteGenresRequired => 'الأنواع المفضلة (مطلوب)';
  @override
  String get languagesLabel => 'اللغات';
  @override
  String get languagesRequired => 'اللغات (مطلوب)';
  @override
  String get nameRequired => 'يرجى إدخال اسمك.';
  @override
  String get selectAtLeastOneGenre => 'يرجى اختيار نوع واحد على الأقل.';
  @override
  String get selectAtLeastOneLanguage => 'يرجى اختيار لغة واحدة على الأقل.';
  @override
  String get finish => 'إنهاء';
  @override
  String get setUpProfile => 'إعداد حسابك';
  @override
  String get yourNeighborhood => 'منطقتك';
  @override
  String get neighborhoodName => 'اسم المنطقة';
  @override
  String get neighborhoodHint => 'مثال: العجوزة، حدائق المعادي';
  @override
  String get neighborhoodLabel => 'المنطقة';
  @override
  String get cancel => 'إلغاء';
  @override
  String get ok => 'موافق';
  @override
  String get welcome => 'مرحباً بك في كتابنا!';
  @override
  String get loggedInAs => 'مسجل كـ ';
  @override
  String get comingSoon => 'الملف والميزات الأخرى قريباً...';
  @override
  String get editProfile => 'تعديل ملفك';
  @override
  String get profileSetup => 'انشاء الملف';
  @override
  String get uploadPhotoOptional => 'رفع صورة الملف (اختياري)';
  @override
  String get bioOptional => 'نبذة (اختياري)';
  @override
  String get save => 'حفظ';
  @override
  String get profilePhoto => 'صورة الملف';
  @override
  String get bio => 'نبذة';
  @override
  String get saveSuccess => 'تم حفظ الملف.';
  @override
  String get viewProfile => 'الملف';
  @override
  String get city => 'المدينة';
  @override
  String get neighborhood => 'المنطقة';
  @override
  String get genres => 'الأنواع';
  @override
  String get languages => 'اللغات';
  @override
  String get noBio => 'لا توجد نبذة بعد.';
  @override
  String get retry => 'إعادة المحاولة';
  @override
  String get logout => 'تسجيل الخروج';
  @override
  String get pleaseSignInAgain => 'يرجى تسجيل الدخول مرة أخرى';
  @override
  String get languageEn => 'EN';
  @override
  String get languageAr => 'ع';
  @override
  String get verifyEmailTitle => 'تحقق من بريدك الإلكتروني';
  @override
  String get verifyEmailMessage =>
      'أرسلنا رابط تحقق إلى بريدك. افتح الرابط للتحقق من حسابك.';
  @override
  String get resendVerificationEmail => 'إعادة إرسال رابط التحقق';
  @override
  String get iveVerified => 'قمت بالتحقق من بريدي';
  @override
  String get verificationEmailSent => 'تم إرسال رابط التحقق. تحقق من بريدك.';
  @override
  String get notVerifiedYet =>
      'لم يتم التحقق بعد. افتح الرابط الذي أرسلناه إلى بريدك.';
  @override
  String get checkSpamFolder =>
      'إذا لم تجد الرسالة، تحقق من مجلد البريد العشوائي أو غير المرغوب فيه.';

  // Google & Phone Authentication
  @override
  String get signInWithGoogle => 'تسجيل الدخول عبر جوجل';
  @override
  String get signInWithPhone => 'تسجيل الدخول برقم الهاتف';
  @override
  String get phoneNumber => 'رقم الهاتف';
  @override
  String get enterPhoneNumber => 'أدخل رقم هاتفك';
  @override
  String get verifyPhoneNumber => 'التحقق من رقم الهاتف';
  @override
  String get enterOtp => 'أدخل رمز التحقق';
  @override
  String get otpCodeSent => 'تم إرسال رمز التحقق إلى هاتفك';
  @override
  String get resendOtp => 'إعادة إرسال الرمز';
  @override
  String get signInWithGoogleFailed => 'فشل تسجيل الدخول عبر جوجل';
  @override
  String get phoneVerificationFailed => 'فشل التحقق من رقم الهاتف';
  @override
  String get invalidOtp => 'رمز التحقق غير صحيح';
  @override
  String get continueButton => 'متابعة';
  @override
  String get orContinueWith => 'أو متابعة عبر';
  @override
  String get landingTagline => 'بدل كتبك مع القراء من حولك';

  // Add Book
  @override
  String get addBook => 'إضافة كتاب';
  @override
  String get bookTitle => 'العنوان';
  @override
  String get author => 'المؤلف';
  @override
  String get bookLanguageLabel => 'اللغة';
  @override
  String get conditionLabel => 'الحالة';
  @override
  String get descriptionOptional => 'الوصف (اختياري)';
  @override
  String get bookPhotoRequired => 'صورة الكتاب (مطلوبة)';
  @override
  String get searchGoogleBooks => 'البحث في Google Books';
  @override
  String get upgradeToPremiumForUnlimitedBooks =>
      'ترقية إلى Premium لإضافة كتب غير محدودة';
  @override
  String get addBookSuccess => 'تمت إضافة الكتاب بنجاح.';
  @override
  String get upgradeToPremium => 'ترقية إلى Premium';

  // Nav / Shell
  @override
  String get home => 'الرئيسية';
  @override
  String get bookClubs => 'النوادي';

  // Swap Feed (Home)
  @override
  String get searchBooksHint => 'البحث بالعنوان أو المؤلف';
  @override
  String get filter => 'تصفية';
  @override
  String get all => 'الكل';
  @override
  String get noBooksAvailable => 'لا توجد كتب متاحة للتبديل';
  @override
  String get locationLabel => 'الموقع';
  @override
  String get requestSwap => 'طلب التبديل';
  @override
  String get descriptionLabel => 'الوصف';
  @override
  String get yourListing => 'إعلانك';
  @override
  String get selectBookToOffer => 'اختر الكتاب الذي تعرضه';
  @override
  String get requestSwapMessageHint =>
      'عرّف بنفسك، اقترح مكان اللقاء (اختياري)';
  @override
  String get requestSent => 'تم إرسال الطلب!';
  @override
  String get sendRequest => 'إرسال الطلب';
  @override
  String get noBooksToOfferForSwap =>
      'ليس لديك كتب معروضة للتبديل. أضف كتباً من كتبي أولاً.';
  @override
  String get requests => 'الطلبات';
  @override
  String get received => 'الواردة';
  @override
  String get sent => 'المرسلة';
  @override
  String get history => 'السجل';
  @override
  String get accept => 'قبول';
  @override
  String get decline => 'رفض';
  @override
  String get openChat => 'فتح المحادثة';
  @override
  String get swapAccepted => 'تم قبول التبديل! ✅';
  @override
  String get coordinateMeetupMessage =>
      'رائع! لنتفق على وقت ومكان اللقاء.';
  @override
  String get declineReasonTitle => 'سبب الرفض (اختياري)';
  @override
  String get declineReasonLocation => 'الموقع لا يناسبني';
  @override
  String get declineReasonBookPreference => 'تفضيل الكتاب';
  @override
  String get declineReasonAlreadySwapped => 'تم تبديل هذا الكتاب مسبقاً';

  // My Books Screen
  @override
  String get myBooks => 'كتبي';
  @override
  String get myClubs => 'نواديي';
  @override
  String get messages => 'الرسائل';
  @override
  String get noMyBooks => 'لم تقم بإضافة أي كتب بعد';
  @override
  String get markAsSwapped => 'تعيين كمُبدّل';
  @override
  String get markAsAvailable => 'تعيين كمتاح';
  @override
  String get deleteBook => 'حذف الكتاب';
  @override
  String get deleteBookConfirm => 'هل أنت متأكد من حذف هذا الكتاب؟';
  @override
  String get bookDeleted => 'تم حذف الكتاب بنجاح';
  @override
  String get available => 'متاح';
  @override
  String get swapped => 'تم التبديل';
  @override
  String get edit => 'تعديل';

  static const Map<String, String> _cityAr = {
    'Cairo': 'القاهرة',
    'Alexandria': 'الإسكندرية',
    'Giza': 'الجيزة',
    'Shubra El Kheima': 'شبرا الخيمة',
    'Port Said': 'بورسعيد',
    'Suez': 'السويس',
    'Luxor': 'الأقصر',
    'Aswan': 'أسوان',
    'Mansoura': 'المنصورة',
    'Tanta': 'طنطا',
    'Ismailia': 'الإسماعيلية',
    'Damietta': 'دمياط',
    'Zagazig': 'الزقازيق',
    'Asyut': 'أسيوط',
    'Minya': 'المنيا',
    'Other': 'أخرى',
  };

  static const Map<String, String> _genreAr = {
    'Fiction': 'خيال',
    'Non-Fiction': 'غير خيالي',
    'Science': 'علوم',
    'Politics': 'سياسة',
    'History': 'تاريخ',
    'Biography': 'سيرة ذاتية',
    'Philosophy': 'فلسفة',
    'Religion': 'دين',
    'Literature': 'أدب',
    'Poetry': 'شعر',
    'Mystery': 'غموض',
    'Thriller': 'إثارة',
    'Romance': 'رومانسية',
    'Fantasy': 'فانتازيا',
    'Science Fiction': 'خيال علمي',
    'Horror': 'رعب',
    'Self-Help': 'تطوير ذاتي',
    'Business': 'أعمال',
    'Art': 'فن',
    'Music': 'موسيقى',
    'Other': 'أخرى',
  };

  static const Map<String, String> _languageAr = {
    'Arabic': 'العربية',
    'English': 'الإنجليزية',
    'Other languages': 'لغات أخرى',
  };

  static const Map<String, String> _conditionAr = {
    'Like New': 'كالجديد',
    'Good': 'جيد',
    'Fair': 'مقبول',
    'Poor': 'ضعيف',
  };

  static const Map<String, String> _bookLanguageAr = {
    'Arabic': 'العربية',
    'English': 'الإنجليزية',
    'Other': 'أخرى',
  };

  static const Map<String, String> _neighborhoodAr = {
    'Zamalek': 'الزمالك',
    'Maadi': 'المعادي',
    'Heliopolis': 'هليوبوليس',
    'Nasr City': 'مدينة نصر',
    'New Cairo': 'القاهرة الجديدة',
    '6th of October': 'السادس من أكتوبر',
    'Dokki': 'الدقي',
    'Mohandessin': 'المهندسين',
    'Garden City': 'جاردن سيتي',
    'Downtown': 'وسط البلد',
    'Stanley': 'ستانلي',
    'Sidi Bishr': 'سيدي بشر',
    'Gleem': 'جليم',
    'Saba Pasha': 'سابا باشا',
    'Smouha': 'سموحة',
    'Miami': 'ميامي',
    'Montaza': 'المنتزه',
    'Other': 'أخرى',
  };

  @override
  String cityOptionLabel(String key) => _cityAr[key] ?? key;

  @override
  String genreOptionLabel(String key) => _genreAr[key] ?? key;

  @override
  String languageOptionLabel(String key) => _languageAr[key] ?? key;

  @override
  String neighborhoodOptionLabel(String key) => _neighborhoodAr[key] ?? key;

  @override
  String bookConditionOptionLabel(String key) => _conditionAr[key] ?? key;

  @override
  String bookLanguageOptionLabel(String key) =>
      _bookLanguageAr[key] ?? key;
}

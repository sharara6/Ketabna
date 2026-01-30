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

  /// Display label for city option (key is from AppConstants.egyptianCities).
  String cityOptionLabel(String key);
  /// Display label for genre option (key is from AppConstants.bookGenres).
  String genreOptionLabel(String key);
  /// Display label for language option (key is from AppConstants.languages).
  String languageOptionLabel(String key);
  /// Display label for neighborhood option (Cairo/Alexandria/Other).
  String neighborhoodOptionLabel(String key);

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
  String cityOptionLabel(String key) => key;

  @override
  String genreOptionLabel(String key) => key;

  @override
  String languageOptionLabel(String key) => key;

  @override
  String neighborhoodOptionLabel(String key) => key;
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
  String neighborhoodOptionLabel(String key) =>
      _neighborhoodAr[key] ?? key;
}

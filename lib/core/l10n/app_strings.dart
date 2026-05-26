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
  /// Profile tab app bar overflow (⋯) — opens [profileMenu] screen.
  String get profileMenuTitle;
  String get profileFavoriteGenresSection;
  String get profileMyCollectionSection;
  String get profileAddNewBook;
  /// Home: other users' books to swap (horizontal list).
  String get homeSwapRecommendationsSection;
  /// Home top promo carousel (titles + short body per slide).
  String get homeBannerSlide1Title;
  String get homeBannerSlide1Body;
  String get homeBannerSlide2Title;
  String get homeBannerSlide2Body;
  String get homeBannerSlide3Title;
  String get homeBannerSlide3Body;
  String get couldNotOpenLink;
  String get city;
  String get neighborhood;
  String get genres;
  String get languages;
  String get noBio;
  String get retry;
  String get checkConnection;
  String get offline;
  String get logout;
  String get pleaseSignInAgain;
  String get language;
  String get languageEn;
  String get languageAr;
  /// Language switcher pill: shown when UI is English (tap → Arabic).
  String get languagePillSwitchToArabic;
  /// Language switcher pill: shown when UI is Arabic (tap → English).
  String get languagePillSwitchToEnglish;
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
  String get mobileNumber;
  String get phoneAuthHeadline;
  String get phoneAuthOtpNotice;
  String get phonePrivacyAgreementLead;
  String get phonePrivacyPolicyLabel;
  String get phoneDigitsHint;
  String get countryEgyptWithCode;
  String get phoneNumberInvalid;
  String get enterPhoneNumber;
  String get verifyPhoneNumber;
  String get enterOtp;
  String get otpVerificationTitle;
  /// First line before masked phone on OTP screen (no trailing number).
  String get otpEnterCodeSentToLead;
  String get otpCodeSent;
  String get resendOtp;
  String get signInWithGoogleFailed;
  String get phoneVerificationFailed;
  String get invalidOtp;
  String get otpCodeRequired;
  String get otpCodeMustBeSixDigits;
  String get continueButton;
  String get orContinueWith;
  String get landingTagline;

  /// Pre–profile-setup carousel (swap, clubs, chat).
  String get onboardingSlide1Title;
  String get onboardingSlide1Subtitle;
  String get onboardingSlide2Title;
  String get onboardingSlide2Subtitle;
  String get onboardingSlide3Title;
  String get onboardingSlide3Subtitle;
  String get onboardingNext;
  String get onboardingGetStarted;
  String get onboardingSkip;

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
  String get addBookSectionBookCover;
  String get addBookSectionBookDetails;
  String get addBookSectionClassification;
  String get addBookSectionDescription;
  String get addBookSectionLocation;
  String get addBookTapToAddPhoto;
  String get addBookGoogleSearchHint;
  String get addBookTitleHint;
  String get addBookAuthorHint;
  String get addBookDescriptionHint;
  String get addBookCityNameLabel;
  String get addBookCityNameHint;
  String get addBookGenreNameLabel;
  String get addBookGenreNameHint;
  String get addBookLanguageNameLabel;
  String get addBookLanguageNameHint;
  String addBookGenreSummary(String name);
  String addBookLanguageSummary(String name);
  String addBookCitySummary(String name);
  String addBookNeighborhoodSummary(String name);
  String get addBookTitleRequired;
  String get addBookAuthorRequired;
  String get addBookGenreRequired;
  String get addBookBookLanguageRequired;
  String get addBookConditionRequired;
  String get addBookCityRequired;
  String get addBookNeighborhoodRequired;
  String get addBookPleaseEnterGenreName;
  String get addBookPleaseEnterLanguageName;
  String get addBookPleaseEnterCityName;
  String get addBookPleaseEnterNeighborhoodName;
  String get imagePickerGallery;
  String get imagePickerCamera;
  String get googleBooksNoResults;

  // Swap Feed (Home)
  String get searchBooksHint;
  String get filter;
  String get all;
  String get noBooksAvailable;
  String get noBooksAvailableAddYours;
  String get locationLabel;
  String get requestSwap;
  String get descriptionLabel;
  String get yourListing;
  String get acceptSwapRequest;
  String get noBooksToOfferForSwap;
  String get selectBookToOffer;
  String get swapMessageHint;
  String get sendRequest;
  String get requestSent;
  String get requests;
  String get received;
  String get sent;
  String get history;
  String get requestsYouReceived;
  String get requestsYouSent;
  String get requestsHistory;
  String get statusPending;
  String get statusAccepted;
  String get statusDeclined;
  String get statusCompleted;
  String get statusCancelled;
  String get accept;
  String get decline;
  String get declineReason;
  String get declineReasonLocation;
  String get declineReasonBookPreference;
  String get declineReasonAlreadySwapped;
  String get swapAcceptedOpenChat;
  String get noReceivedRequests;
  String get noSentRequests;
  String get noRequestHistory;
  String get coordinateMeetupMessage;
  /// Pre-filled accept message in English: mentions the two books being swapped.
  String coordinateMeetupWithBooksEn(String requestedTitle, String offeredTitle);
  /// Pre-filled accept message in Arabic: mentions the two books being swapped.
  String coordinateMeetupWithBooksAr(String requestedTitle, String offeredTitle);
  /// Swap request card header: current user and the other party (e.g. "You & Sara").
  String youAndPerson(String name);
  String get swapAcceptedWithCheck;
  String get markAsComplete;
  String get cancelSwap;
  String get cancelSwapConfirm;
  String get swapCancelledMessage;
  /// e.g. "12 km" on request cards.
  String swapRequestDistanceKm(int km);
  String get youHaveConfirmed;
  String waitingForToConfirm(String name);
  String get swapCompletedMessage;
  String get openChat;
  String get requestSwapToMessage;
  String get swapRequestDetails;
  String get requestedBookLabel;
  String get offeredBookLabel;
  String get swapRequestNoteHeading;
  String get swapRequestedOn;
  String get swapRequestNotFound;
  String get swapRequestAccessDenied;

  // My Books Screen
  String get myBooks;
  String get myClubs;
  String get members;
  /// e.g. "12 members" (club header).
  String membersCount(int count);
  String get messages;
  String get noMessagesYet;
  /// Chat date dividers (relative to calendar day).
  String get chatDateToday;
  String get chatDateYesterday;
  String get chatInputHint;
  String get chatSendTooltip;
  String get chatScreenTitle;
  String get chatErrorLoadingConversation;
  String get chatConversationNotFound;
  String get chatErrorLoadingMessages;
  String get chatMessageSendingSlow;
  String get chatMessageSendFailed;
  String get chatSwapAcceptedSnack;
  String get chatSwapAcceptFailed;
  String get startConversation;
  String get noClubsYet;
  String get joinFirstBookClub;
  String get browseBooks;
  String get exploreClubs;
  String get clubsJoined;
  String get clubsCreated;
  String get searchClubs;
  String get noClubsAvailable;
  String get imageUploadFailedRetry;
  String get noMyBooks;
  String get listYourFirstBook;
  String get markAsSwapped;
  String get markAsAvailable;
  String get deleteBook;
  String get deleteBookConfirm;
  String get bookDeleted;
  String get available;
  String get swapped;
  String get edit;

  // Bottom nav & app bar
  String get navTabHome;
  String get navTabClubs;
  /// Clubs list app bar: tap opens create club (premium gate same as FAB).
  String get createClubAppBar;
  /// Create club flow: centered app bar title on [CreateClubScreen].
  String get createClubScreenTitle;
  /// Create club form: field labels (shown above inputs; required uses red *).
  String get createClubFormClubNameLabel;
  String get createClubFormDescriptionLabel;
  String get createClubFormBookTitleLabel;
  String get createClubFormClubFocusLabel;
  /// Create club: genre vs book-specific focus chips.
  String get createClubFocusGenreBased;
  String get createClubFocusBookSpecific;
  /// Create club: private club toggle.
  String get createClubPrivateLabel;
  String get createClubPrivateSubtitle;
  String get createClubPublicSubtitle;
  String get createClubCoverHelper;
  String get createClubHintClubName;
  String get createClubHintDescription;
  String get createClubHintBookTitle;
  /// Create club form: primary submit button label.
  String get createClubSubmitLabel;
  /// Centered app bar title on club detail screen.
  String get clubDetails;
  String get joinClub;
  String get leaveClub;
  String get kickMember;
  String get kickMemberTitle;
  String kickMemberConfirm(String memberName);
  String get memberKicked;
  String get makeClubPrivate;
  String get makeClubPublic;
  String get clubPrivacyNowPrivate;
  String get clubPrivacyNowPublic;
  String get clubOwnerBadge;
  String get shareClubInvite;
  String get clubInviteShareSubject;
  String clubInviteShareMessage(String clubName, String inviteLink);
  /// Generic delete action (e.g. discussion overflow menu).
  String get delete;
  String get deleteDiscussionTitle;
  String get deleteDiscussionConfirm;
  String get discussionDeleted;
  String discussionReplies(int count);
  String get deleteReplyTitle;
  String get deleteReplyConfirm;
  String get replyDeleted;
  /// Discussion thread screen (app bar + empty/error states).
  String get discussionScreenTitle;
  String get discussionNotFound;
  String get discussionReplyTakingLong;
  String get discussionReplyPostFailed;
  String get discussionNoRepliesYet;
  String get discussionBeFirstToReply;
  String get discussionErrorLoadingReplies;
  String get discussionWriteReplyHint;
  String get discussionErrorLoading;
  String get discussionFailedDelete;
  String get replyFailedDelete;
  /// Club detail: discussions section + start-discussion composer.
  String get clubDiscussionsTitle;
  String get clubNoDiscussionsYet;
  String get clubBeFirstDiscussion;
  String get clubDiscussionsLoadError;
  String get clubDiscussionInputHint;
  String get clubDiscussionPostTakingLong;
  String get clubDiscussionPostFailed;
  /// Create club / clubs filter: language dropdown label.
  String get clubLanguageFieldLabel;
  String get navTabProfile;
  /// Alias for nav tab (e.g. tests/semantics). Same as [navTabHome].
  String get home;
  /// Alias for nav tab (e.g. tests/semantics). Same as [navTabClubs].
  String get bookClubs;
  String get notifications;
  String get globalSearchHint;
  String get notificationsComingSoon;
  String get notificationsEmpty;
  String get notificationsMarkAllRead;

  // Report & block
  String get reportUser;
  String get blockUser;
  String get unblockUser;
  String reportUserTitle(String name);
  String get reportUserSubtitle;
  String get reportReasonHarassment;
  String get reportReasonSpam;
  String get reportReasonInappropriate;
  String get reportReasonScam;
  String get reportReasonOther;
  String get reportDetailsHint;
  String get reportDetailsOptional;
  String get submitReport;
  String get reportSubmitted;
  String blockUserConfirm(String name);
  String get userBlocked;
  String get userUnblocked;
  String get userAlreadyBlocked;
  String get blockedUsers;
  String get blockedUsersEmpty;
  String get defaultUserDisplayName;
  String get cannotMessageBlockedUser;

  // Premium
  String get premiumUpgradeTitle;
  String get premiumBenefitsUnlimitedBooks;
  String get premiumBenefitsUnlimitedClubs;
  String get premiumBenefitsUnlimitedChats;
  String get premiumBenefitsCreateClubs;
  String get premiumBenefitsVerifiedBadge;
  String get premiumPriceMonthly;
  String get premiumPriceYearly;
  String get upgradeNow;
  String get maybeLater;
  String get premiumBadge;
  /// Profile ⋯ menu row title; trailing shows [planFree] or [premiumBadge].
  String get subscription;
  String get planFree;
  String get manageSubscription;
  String get premiumExpiresOn;
  String get upgradeToPremiumCardTitle;
  String get freeUserBookLimitMessage;
  String get freeUserClubLimitMessage;
  String get freeUserChatLimitMessage;
  String get premiumBenefitsSection;
  String get premiumPricingSection;
  String get softLaunchGiftTitle;
  String get softLaunchGiftSubtitle;
  String get softLaunchFreeNoPayment;
  String get softLaunchLaterPricing;
  String get activateFreeTrial;
  String get premiumActivatedTitle;
  String premiumActivatedBody(String endDate);
  String get startExploring;
  String get trialEndedTitle;
  String trialEndedBody(int books, int clubs, int messages);
  String get joinWaitlist;
  String get continueFree;
  String get premiumBenefitPriorityFeed;
  String get premiumTrialBadgeLabel;
  String trialDaysLeftLabel(int days);
  String trialEndsInDaysBanner(int days);
  String get trialEndsTomorrowBanner;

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

  /// Club language only: stored values [English], [Arabic], [Both] → ENG, ARB, ENG & ARB.
  String clubLanguageOptionLabel(String key);

  static AppStrings get(Locale locale) {
    if (locale.languageCode == 'ar') return _AppStringsAr();
    return _AppStringsEn();
  }
}

class _AppStringsEn extends AppStrings {
  @override
  String get appTitle => 'SwaPook';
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
  String get welcome => 'Welcome to SwaPook!';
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
  String get profileMenuTitle => 'Menu';
  @override
  String get profileFavoriteGenresSection => 'My favorite book genres';
  @override
  String get profileMyCollectionSection => 'My books';
  @override
  String get profileAddNewBook => 'Add book';
  @override
  String get homeSwapRecommendationsSection => 'Swap recommendations';
  @override
  String get homeBannerSlide1Title => 'Swap books near you';
  @override
  String get homeBannerSlide1Body =>
      'Discover readers in your area and trade your next read.';
  @override
  String get homeBannerSlide2Title => 'Join book clubs';
  @override
  String get homeBannerSlide2Body =>
      'Meet readers and discuss your favorite titles together.';
  @override
  String get homeBannerSlide3Title => 'List your books';
  @override
  String get homeBannerSlide3Body =>
      'Add books to your shelf to start swapping with others.';
  @override
  String get couldNotOpenLink => 'Could not open link';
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
  String get checkConnection => 'Check your connection';
  @override
  String get offline => 'Offline';
  @override
  String get logout => 'Logout';
  @override
  String get pleaseSignInAgain => 'Please sign in again';
  @override
  String get language => 'Language';
  @override
  String get languageEn => 'EN';
  @override
  String get languageAr => 'ع';
  @override
  String get languagePillSwitchToArabic => 'عربي';
  @override
  String get languagePillSwitchToEnglish => 'ENG english';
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
  String get mobileNumber => 'Mobile number';
  @override
  String get phoneAuthHeadline => 'Login or sign up';
  @override
  String get phoneAuthOtpNotice =>
      'We will send you an OTP for verification';
  @override
  String get phonePrivacyAgreementLead => 'By proceeding, you agree to our ';
  @override
  String get phonePrivacyPolicyLabel => 'Privacy policy';
  @override
  String get phoneDigitsHint => '01xxxxxxxxx';
  @override
  String get countryEgyptWithCode => 'Egypt +20';
  @override
  String get phoneNumberInvalid =>
      'Enter a valid 11-digit Egyptian number (e.g. 01xxxxxxxxx)';
  @override
  String get enterPhoneNumber => 'Enter your phone number';
  @override
  String get verifyPhoneNumber => 'Verify Phone Number';
  @override
  String get enterOtp => 'Enter OTP';
  @override
  String get otpVerificationTitle => 'OTP Verification';
  @override
  String get otpEnterCodeSentToLead => 'Enter the 6-digit code sent to';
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
  String get otpCodeRequired => 'Please enter the verification code.';
  @override
  String get otpCodeMustBeSixDigits => 'Enter all 6 digits.';
  @override
  String get continueButton => 'Continue';
  @override
  String get orContinueWith => 'Or continue with';
  @override
  String get landingTagline => 'Swap books with readers near you';

  @override
  String get onboardingSlide1Title => 'Swap books near you';
  @override
  String get onboardingSlide1Subtitle =>
      'List what you\'ve read, discover what others offer, and trade real copies.';
  @override
  String get onboardingSlide2Title => 'Join book clubs';
  @override
  String get onboardingSlide2Subtitle =>
      'Find circles that match your taste and read together at your pace.';
  @override
  String get onboardingSlide3Title => 'Chat to coordinate';
  @override
  String get onboardingSlide3Subtitle =>
      'Message readers to arrange swaps and stay in touch with your club.';
  @override
  String get onboardingNext => 'Next';
  @override
  String get onboardingGetStarted => 'Get started';
  @override
  String get onboardingSkip => 'Skip';

  // Add Book
  @override
  String get addBook => 'Add Book';
  @override
  String get bookTitle => 'Book title';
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
  @override
  String get addBookSectionBookCover => 'Book cover';
  @override
  String get addBookSectionBookDetails => 'Book details';
  @override
  String get addBookSectionClassification => 'Classification';
  @override
  String get addBookSectionDescription => 'Description';
  @override
  String get addBookSectionLocation => 'Location';
  @override
  String get addBookTapToAddPhoto => 'Tap to add photo';
  @override
  String get addBookGoogleSearchHint => 'e.g. Book title or author';
  @override
  String get addBookTitleHint => 'As shown on the cover';
  @override
  String get addBookAuthorHint => 'Author name';
  @override
  String get addBookDescriptionHint => 'Short description';
  @override
  String get addBookCityNameLabel => 'City name';
  @override
  String get addBookCityNameHint => 'e.g. Mansoura, Tanta';
  @override
  String get addBookGenreNameLabel => 'Genre name';
  @override
  String get addBookGenreNameHint => 'e.g. Children\'s books, cookbooks';
  @override
  String get addBookLanguageNameLabel => 'Language name';
  @override
  String get addBookLanguageNameHint => 'e.g. French, Spanish';
  @override
  String addBookGenreSummary(String name) => 'Genre: $name';
  @override
  String addBookLanguageSummary(String name) => 'Language: $name';
  @override
  String addBookCitySummary(String name) => 'City: $name';
  @override
  String addBookNeighborhoodSummary(String name) => 'Neighborhood: $name';
  @override
  String get addBookTitleRequired => 'Title is required';
  @override
  String get addBookAuthorRequired => 'Author is required';
  @override
  String get addBookGenreRequired => 'Genre is required';
  @override
  String get addBookBookLanguageRequired => 'Language is required';
  @override
  String get addBookConditionRequired => 'Condition is required';
  @override
  String get addBookCityRequired => 'City is required';
  @override
  String get addBookNeighborhoodRequired => 'Neighborhood is required';
  @override
  String get addBookPleaseEnterGenreName => 'Please enter a genre name';
  @override
  String get addBookPleaseEnterLanguageName => 'Please enter a language name';
  @override
  String get addBookPleaseEnterCityName => 'Please enter a city name';
  @override
  String get addBookPleaseEnterNeighborhoodName =>
      'Please enter a neighborhood name';
  @override
  String get imagePickerGallery => 'Gallery';
  @override
  String get imagePickerCamera => 'Camera';
  @override
  String get googleBooksNoResults => 'No results';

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
  String get noBooksAvailableAddYours => 'No books available. Add yours!';
  @override
  String get locationLabel => 'Location';
  @override
  String get requestSwap => 'Request Swap';
  @override
  String get descriptionLabel => 'Description';
  @override
  String get yourListing => 'Your listing';
  @override
  String get acceptSwapRequest => 'Accept swap request';
  @override
  String get noBooksToOfferForSwap =>
      'You have no books listed to offer. Add books in My Books first.';
  @override
  String get selectBookToOffer => 'Select your book to offer';
  @override
  String get swapMessageHint =>
      'Introduce yourself, suggest a meetup location (optional)';
  @override
  String get sendRequest => 'Send request';
  @override
  String get requestSent => 'Request sent!';
  @override
  String get requests => 'Requests';
  @override
  String get received => 'Received';
  @override
  String get sent => 'Sent';
  @override
  String get history => 'History';
  @override
  String get requestsYouReceived => 'Requests you received';
  @override
  String get requestsYouSent => 'Requests you sent';
  @override
  String get requestsHistory => 'Accepted, declined, completed';
  @override
  String get statusPending => 'Pending';
  @override
  String get statusAccepted => 'Accepted';
  @override
  String get statusDeclined => 'Declined';
  @override
  String get statusCompleted => 'Completed';
  @override
  String get statusCancelled => 'Cancelled';
  @override
  String get accept => 'Accept';
  @override
  String get decline => 'Decline';
  @override
  String get declineReason => 'Reason (optional)';
  @override
  String get declineReasonLocation => 'Location is too far';
  @override
  String get declineReasonBookPreference => 'Book preference';
  @override
  String get declineReasonAlreadySwapped => 'Already swapped';
  @override
  String get swapAcceptedOpenChat => 'Swap accepted! Chat opened to coordinate.';
  @override
  String get swapAcceptedWithCheck => 'Swap accepted! ✅';
  @override
  String get markAsComplete => 'Mark as complete';
  @override
  String get cancelSwap => 'Cancel swap';
  @override
  String get cancelSwapConfirm => 'Are you sure you want to cancel this swap?';
  @override
  String get swapCancelledMessage => 'Swap cancelled.';
  @override
  String swapRequestDistanceKm(int km) => '${km.toStringAsFixed(0)} km';
  @override
  String get youHaveConfirmed => 'You\'ve confirmed';
  @override
  String waitingForToConfirm(String name) => 'Waiting for $name to confirm';
  @override
  String get swapCompletedMessage => 'Swap completed! Books marked as swapped.';
  @override
  String get openChat => 'Open chat';
  @override
  String get requestSwapToMessage => 'Request a swap to message this user.';
  @override
  String get swapRequestDetails => 'Request details';
  @override
  String get requestedBookLabel => 'Requested book';
  @override
  String get offeredBookLabel => 'Offered book';
  @override
  String get swapRequestNoteHeading => 'Note';
  @override
  String get swapRequestedOn => 'Requested on';
  @override
  String get swapRequestNotFound => 'This request could not be found.';
  @override
  String get swapRequestAccessDenied => 'You don\'t have access to this request.';
  @override
  String get noReceivedRequests => 'No requests received';
  @override
  String get noSentRequests => 'No requests sent';
  @override
  String get noRequestHistory => 'No request history';
  @override
  String get coordinateMeetupMessage => 'Great! Let\'s coordinate when and where to meet.';
  @override
  String coordinateMeetupWithBooksEn(String requestedTitle, String offeredTitle) =>
      'Great! Let\'s coordinate when and where to meet. Swapping your «$requestedTitle» for my «$offeredTitle».';
  @override
  String coordinateMeetupWithBooksAr(String requestedTitle, String offeredTitle) =>
      'رائع! دعنا ننسق وقت ومكان اللقاء. تبديل كتابك «$requestedTitle» مع كتابي «$offeredTitle».';
  @override
  String youAndPerson(String name) => 'You & $name';

  // My Books Screen
  @override
  String get myBooks => 'My Books';
  @override
  String get myClubs => 'My Clubs';
  @override
  String get members => 'Members';
  @override
  String membersCount(int count) => '$count members';
  @override
  String get messages => 'Messages';
  @override
  String get noMessagesYet => 'No messages yet';
  @override
  String get chatDateToday => 'Today';
  @override
  String get chatDateYesterday => 'Yesterday';
  @override
  String get chatInputHint => 'Type a message…';
  @override
  String get chatSendTooltip => 'Send message';
  @override
  String get chatScreenTitle => 'Chat';
  @override
  String get chatErrorLoadingConversation =>
      'Error loading conversation';
  @override
  String get chatConversationNotFound => 'Conversation not found';
  @override
  String get chatErrorLoadingMessages => 'Error loading messages';
  @override
  String get chatMessageSendingSlow =>
      'Message is taking longer than expected…';
  @override
  String get chatMessageSendFailed => 'Failed to send message';
  @override
  String get chatSwapAcceptedSnack => 'Swap request accepted';
  @override
  String get chatSwapAcceptFailed => 'Failed to accept swap request';
  @override
  String get startConversation => 'Start a conversation!';
  @override
  String get noClubsYet => 'No clubs yet';
  @override
  String get joinFirstBookClub => 'Join your first book club!';
  @override
  String get browseBooks => 'Browse Books';
  @override
  String get exploreClubs => 'Explore Clubs';
  @override
  String get clubsJoined => 'Joined';
  @override
  String get clubsCreated => 'Created';
  @override
  String get searchClubs => 'Search clubs…';
  @override
  String get noClubsAvailable => 'No clubs available';
  @override
  String get imageUploadFailedRetry => 'Image upload failed. Tap to retry.';
  @override
  String get noMyBooks => 'You haven\'t listed any books yet';
  @override
  String get listYourFirstBook => 'List your first book!';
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
  String get navTabHome => 'Home';
  @override
  String get navTabClubs => 'Book clubs';
  @override
  String get createClubAppBar => 'Create';
  @override
  String get createClubScreenTitle => 'Create book club';
  @override
  String get createClubFormClubNameLabel => 'Club name';
  @override
  String get createClubFormDescriptionLabel => 'Description';
  @override
  String get createClubFormBookTitleLabel => 'Book title';
  @override
  String get createClubFormClubFocusLabel => 'Club focus';
  @override
  String get createClubFocusGenreBased => 'Genre-based';
  @override
  String get createClubFocusBookSpecific => 'Book-specific';
  @override
  String get createClubPrivateLabel => 'Private club';
  @override
  String get createClubPrivateSubtitle => 'Only invited members can join';
  @override
  String get createClubPublicSubtitle => 'Anyone can find and join this club';
  @override
  String get createClubCoverHelper => 'Cover image (optional)';
  @override
  String get createClubHintClubName => 'e.g., Mystery Lovers Club';
  @override
  String get createClubHintDescription =>
      'Tell members what this club is about…';
  @override
  String get createClubHintBookTitle => 'e.g., Harry Potter';
  @override
  String get createClubSubmitLabel => 'Create club';
  @override
  String get clubDetails => 'Club details';
  @override
  String get joinClub => 'Join club';
  @override
  String get leaveClub => 'Leave club';
  @override
  String get kickMember => 'Remove member';
  @override
  String get kickMemberTitle => 'Remove member?';
  @override
  String kickMemberConfirm(String memberName) =>
      'Remove $memberName from this club? They can rejoin with an invite if the club is public.';
  @override
  String get memberKicked => 'Member removed';
  @override
  String get makeClubPrivate => 'Make club private';
  @override
  String get makeClubPublic => 'Make club public';
  @override
  String get clubPrivacyNowPrivate => 'Club is now private';
  @override
  String get clubPrivacyNowPublic => 'Club is now public';
  @override
  String get clubOwnerBadge => 'Owner';
  @override
  String get shareClubInvite => 'Share invite';
  @override
  String get clubInviteShareSubject => 'Join my book club on Ketabna';
  @override
  String clubInviteShareMessage(String clubName, String inviteLink) =>
      'Join "$clubName" on Ketabna!\n$inviteLink';
  @override
  String get delete => 'Delete';
  @override
  String get deleteDiscussionTitle => 'Delete discussion';
  @override
  String get deleteDiscussionConfirm =>
      'Are you sure you want to delete this discussion?';
  @override
  String get discussionDeleted => 'Discussion deleted';
  @override
  String discussionReplies(int count) =>
      count == 1 ? '1 reply' : '$count replies';
  @override
  String get deleteReplyTitle => 'Delete reply';
  @override
  String get deleteReplyConfirm =>
      'Are you sure you want to delete this reply?';
  @override
  String get replyDeleted => 'Reply deleted';
  @override
  String get discussionScreenTitle => 'Discussion';
  @override
  String get discussionNotFound => 'Discussion not found';
  @override
  String get discussionReplyTakingLong => 'Reply is taking longer than expected...';
  @override
  String get discussionReplyPostFailed => 'Failed to post reply';
  @override
  String get discussionNoRepliesYet => 'No replies yet';
  @override
  String get discussionBeFirstToReply => 'Be the first to reply!';
  @override
  String get discussionErrorLoadingReplies => 'Error loading replies';
  @override
  String get discussionWriteReplyHint => 'Write a reply...';
  @override
  String get discussionErrorLoading => 'Error loading discussion';
  @override
  String get discussionFailedDelete => 'Could not delete the discussion.';
  @override
  String get replyFailedDelete => 'Could not delete the reply.';
  @override
  String get clubDiscussionsTitle => 'Discussions';
  @override
  String get clubNoDiscussionsYet => 'No discussions yet';
  @override
  String get clubBeFirstDiscussion => 'Be the first to start a discussion!';
  @override
  String get clubDiscussionsLoadError => 'Error loading discussions';
  @override
  String get clubDiscussionInputHint => 'Share your thoughts...';
  @override
  String get clubDiscussionPostTakingLong =>
      'Discussion is taking longer than expected...';
  @override
  String get clubDiscussionPostFailed => 'Failed to post discussion';
  @override
  String get clubLanguageFieldLabel => 'Club language';
  @override
  String get navTabProfile => 'Profile';
  @override
  String get home => 'Home';
  @override
  String get bookClubs => 'Book clubs';
  @override
  String get notifications => 'Notifications';
  @override
  String get globalSearchHint => 'Search books by title or author';
  @override
  String get notificationsComingSoon => 'Notifications coming soon';
  @override
  String get notificationsEmpty => 'No notifications yet';
  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get reportUser => 'Report user';
  @override
  String get blockUser => 'Block user';
  @override
  String get unblockUser => 'Unblock';
  @override
  String reportUserTitle(String name) => 'Report $name';
  @override
  String get reportUserSubtitle =>
      'Tell us what happened. We review reports to keep Ketabna safe.';
  @override
  String get reportReasonHarassment => 'Harassment or bullying';
  @override
  String get reportReasonSpam => 'Spam';
  @override
  String get reportReasonInappropriate => 'Inappropriate content';
  @override
  String get reportReasonScam => 'Scam or fraud';
  @override
  String get reportReasonOther => 'Other';
  @override
  String get reportDetailsHint => 'Add more details (optional)';
  @override
  String get reportDetailsOptional => 'Details';
  @override
  String get submitReport => 'Submit report';
  @override
  String get reportSubmitted => 'Report submitted. Thank you.';
  @override
  String blockUserConfirm(String name) =>
      'Block $name? They won\'t be able to message you and you won\'t see their books or requests.';
  @override
  String get userBlocked => 'User blocked';
  @override
  String get userUnblocked => 'User unblocked';
  @override
  String get userAlreadyBlocked => 'Already blocked';
  @override
  String get blockedUsers => 'Blocked users';
  @override
  String get blockedUsersEmpty => 'You haven\'t blocked anyone yet';
  @override
  String get defaultUserDisplayName => 'User';
  @override
  String get cannotMessageBlockedUser =>
      'You blocked this user. Unblock them from Profile → Blocked users to message again.';

  @override
  String get premiumUpgradeTitle => 'Upgrade to Premium';
  @override
  String get premiumBenefitsUnlimitedBooks => 'Unlimited books';
  @override
  String get premiumBenefitsUnlimitedClubs => 'Unlimited clubs';
  @override
  String get premiumBenefitsUnlimitedChats => 'Unlimited chats';
  @override
  String get premiumBenefitsCreateClubs => 'Create your own clubs';
  @override
  String get premiumBenefitsVerifiedBadge => 'Verified badge';
  @override
  String get premiumPriceMonthly => 'LE 45/month';
  @override
  String get premiumPriceYearly => 'LE 450/year';
  @override
  String get upgradeNow => 'Upgrade Now';
  @override
  String get maybeLater => 'Maybe Later';
  @override
  String get premiumBadge => 'Premium';
  @override
  String get subscription => 'Subscription';
  @override
  String get planFree => 'Free';
  @override
  String get manageSubscription => 'Manage Subscription';
  @override
  String get premiumExpiresOn => 'Expires on';
  @override
  String get upgradeToPremiumCardTitle => 'Upgrade to Premium';
  @override
  String get freeUserBookLimitMessage =>
      'Free users can list up to 5 books. Upgrade to Premium for unlimited books!';
  @override
  String get freeUserClubLimitMessage =>
      'Free users can join up to 3 clubs. Upgrade to Premium to join unlimited clubs!';
  @override
  String get freeUserChatLimitMessage =>
      'Free users can start up to 10 new conversations per month. Upgrade to Premium for unlimited messaging!';
  @override
  String get premiumBenefitsSection => 'Benefits:';
  @override
  String get premiumPricingSection => 'Pricing:';
  @override
  String get softLaunchGiftTitle => 'Soft Launch Gift!';
  @override
  String get softLaunchGiftSubtitle => 'Get 1 Month FREE Premium';
  @override
  String get softLaunchFreeNoPayment => 'Free for 30 days - No payment needed';
  @override
  String get softLaunchLaterPricing => 'Later: LE 45/month or LE 450/year';
  @override
  String get activateFreeTrial => 'Activate Free Trial';
  @override
  String get premiumActivatedTitle => 'Premium Activated!';
  @override
  String premiumActivatedBody(String endDate) =>
      'You now have unlimited access for 30 days.\n\nTrial ends: $endDate\n\nEnjoy all premium features!';
  @override
  String get startExploring => 'Start Exploring';
  @override
  String get trialEndedTitle => 'Your Premium Trial Has Ended';
  @override
  String trialEndedBody(int books, int clubs, int messages) =>
      'Thanks for trying Premium!\n\nYou used:\n- $books books listed\n- $clubs clubs joined\n- $messages messages sent\n\nJoin waitlist for launch discount and early access.';
  @override
  String get joinWaitlist => 'Join Waitlist';
  @override
  String get continueFree => 'Continue Free';
  @override
  String get premiumBenefitPriorityFeed => 'Priority in swap feed';
  @override
  String get premiumTrialBadgeLabel => 'Premium (Trial)';
  @override
  String trialDaysLeftLabel(int days) => 'Trial • $days days left';
  @override
  String trialEndsInDaysBanner(int days) => 'Premium trial ends in $days days';
  @override
  String get trialEndsTomorrowBanner =>
      'Trial ends tomorrow! Join waitlist for launch discount';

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

  @override
  String clubLanguageOptionLabel(String key) {
    switch (key) {
      case 'English':
        return 'English';
      case 'Arabic':
        return 'Arabic';
      case 'Both':
        return 'English & Arabic';
      default:
        return key;
    }
  }
}

class _AppStringsAr extends AppStrings {
  @override
  String get appTitle => 'SwaPook';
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
  String get welcome => 'مرحباً بك في SwaPook!';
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
  String get profileMenuTitle => 'القائمة';
  @override
  String get profileFavoriteGenresSection => 'أنواعي المفضلة من الكتب';
  @override
  String get profileMyCollectionSection => 'كتبي';
  @override
  String get profileAddNewBook => 'إضافة كتاب';
  @override
  String get homeSwapRecommendationsSection => 'توصيات التبديل';
  @override
  String get homeBannerSlide1Title => 'بدّل الكتب قربك';
  @override
  String get homeBannerSlide1Body =>
      'اكتشف القرّاء في منطقتك وتبادل كتابك القادم.';
  @override
  String get homeBannerSlide2Title => 'انضم لنوادي الكتب';
  @override
  String get homeBannerSlide2Body =>
      'التقِ بالقرّاء وناقشوا معًا الكتب التي تحبونها.';
  @override
  String get homeBannerSlide3Title => 'اعرض كتبك';
  @override
  String get homeBannerSlide3Body =>
      'أضف كتبًا إلى رفّك وابدأ التبديل مع الآخرين.';
  @override
  String get couldNotOpenLink => 'تعذر فتح الرابط';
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
  String get checkConnection => 'تحقق من اتصالك';
  @override
  String get offline => 'غير متصل';
  @override
  String get logout => 'تسجيل الخروج';
  @override
  String get pleaseSignInAgain => 'يرجى تسجيل الدخول مرة أخرى';
  @override
  String get language => 'اللغة';
  @override
  String get languageEn => 'EN';
  @override
  String get languageAr => 'ع';
  @override
  String get languagePillSwitchToArabic => 'عربي';
  @override
  String get languagePillSwitchToEnglish => 'ENG english';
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
  String get mobileNumber => 'رقم الجوال';
  @override
  String get phoneAuthHeadline => 'سجّل الدخول أو أنشئ حسابًا';
  @override
  String get phoneAuthOtpNotice =>
      'سنرسل لك رمز تحقق عبر الرسائل للتحقق من رقمك';
  @override
  String get phonePrivacyAgreementLead => 'بالمتابعة، أنت توافق على ';
  @override
  String get phonePrivacyPolicyLabel => 'سياسة الخصوصية';
  @override
  String get phoneDigitsHint => '01xxxxxxxxx';
  @override
  String get countryEgyptWithCode => 'مصر ‎+20‎';
  @override
  String get phoneNumberInvalid =>
      'أدخل رقمًا مصريًا صحيحًا مكوّنًا من 11 رقمًا (مثال: 01xxxxxxxxx)';
  @override
  String get enterPhoneNumber => 'أدخل رقم هاتفك';
  @override
  String get verifyPhoneNumber => 'التحقق من رقم الهاتف';
  @override
  String get enterOtp => 'أدخل رمز التحقق';
  @override
  String get otpVerificationTitle => 'التحقق برمز OTP';
  @override
  String get otpEnterCodeSentToLead => 'أدخل رمز التحقق المرسل إلى';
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
  String get otpCodeRequired => 'يرجى إدخال رمز التحقق.';
  @override
  String get otpCodeMustBeSixDigits => 'أدخل الستة أرقام.';
  @override
  String get continueButton => 'متابعة';
  @override
  String get orContinueWith => 'أو متابعة عبر';
  @override
  String get landingTagline => 'بدل كتبك مع القراء من حولك';

  @override
  String get onboardingSlide1Title => 'بدّل كتبك مع قارئين حواليك';
  @override
  String get onboardingSlide1Subtitle =>
      'اعرض كتبك، اكتشف العروض، وتبادل نسخ ورقية بسهولة.';
  @override
  String get onboardingSlide2Title => 'انضم لنوادي الكتاب';
  @override
  String get onboardingSlide2Subtitle =>
      'دور على مجموعات تناسب ذوقك، واقرأوا سوا بطريقتكم.';
  @override
  String get onboardingSlide3Title => 'راسِل القرّاء بسهولة';
  @override
  String get onboardingSlide3Subtitle =>
      'نسّق التبديل واللقاءات، وخليك على تواصل مع ناديك.';
  @override
  String get onboardingNext => 'التالي';
  @override
  String get onboardingGetStarted => 'ابدأ';
  @override
  String get onboardingSkip => 'تخطي';

  // Add Book
  @override
  String get addBook => 'إضافة كتاب';
  @override
  String get bookTitle => 'عنوان الكتاب';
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
  @override
  String get addBookSectionBookCover => 'غلاف الكتاب';
  @override
  String get addBookSectionBookDetails => 'تفاصيل الكتاب';
  @override
  String get addBookSectionClassification => 'التصنيف';
  @override
  String get addBookSectionDescription => 'الوصف';
  @override
  String get addBookSectionLocation => 'الموقع';
  @override
  String get addBookTapToAddPhoto => 'اضغط لإضافة صورة';
  @override
  String get addBookGoogleSearchHint => 'مثال: عنوان الكتاب أو المؤلف';
  @override
  String get addBookTitleHint => 'كما يظهر على الغلاف';
  @override
  String get addBookAuthorHint => 'اسم المؤلف';
  @override
  String get addBookDescriptionHint => 'وصف قصير';
  @override
  String get addBookCityNameLabel => 'اسم المدينة';
  @override
  String get addBookCityNameHint => 'مثال: المنصورة، طنطا';
  @override
  String get addBookGenreNameLabel => 'اسم النوع';
  @override
  String get addBookGenreNameHint => 'مثال: أطفال، طبخ';
  @override
  String get addBookLanguageNameLabel => 'اسم اللغة';
  @override
  String get addBookLanguageNameHint => 'مثال: فرنسي، إسباني';
  @override
  String addBookGenreSummary(String name) => 'النوع: $name';
  @override
  String addBookLanguageSummary(String name) => 'اللغة: $name';
  @override
  String addBookCitySummary(String name) => 'المدينة: $name';
  @override
  String addBookNeighborhoodSummary(String name) => 'المنطقة: $name';
  @override
  String get addBookTitleRequired => 'العنوان مطلوب';
  @override
  String get addBookAuthorRequired => 'المؤلف مطلوب';
  @override
  String get addBookGenreRequired => 'النوع مطلوب';
  @override
  String get addBookBookLanguageRequired => 'لغة الكتاب مطلوبة';
  @override
  String get addBookConditionRequired => 'الحالة مطلوبة';
  @override
  String get addBookCityRequired => 'المدينة مطلوبة';
  @override
  String get addBookNeighborhoodRequired => 'المنطقة مطلوبة';
  @override
  String get addBookPleaseEnterGenreName => 'يرجى إدخال اسم النوع';
  @override
  String get addBookPleaseEnterLanguageName => 'يرجى إدخال اسم اللغة';
  @override
  String get addBookPleaseEnterCityName => 'يرجى إدخال اسم المدينة';
  @override
  String get addBookPleaseEnterNeighborhoodName =>
      'يرجى إدخال اسم المنطقة';
  @override
  String get imagePickerGallery => 'المعرض';
  @override
  String get imagePickerCamera => 'الكاميرا';
  @override
  String get googleBooksNoResults => 'لا توجد نتائج';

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
  String get noBooksAvailableAddYours => 'لا توجد كتب متاحة. أضف كتبك!';
  @override
  String get locationLabel => 'الموقع';
  @override
  String get requestSwap => 'طلب التبديل';
  @override
  String get descriptionLabel => 'الوصف';
  @override
  String get yourListing => 'إعلانك';
  @override
  String get acceptSwapRequest => 'قبول طلب التبديل';
  @override
  String get noBooksToOfferForSwap =>
      'ليس لديك كتب معروضة للتبديل. أضف كتباً من كتبي أولاً.';
  @override
  String get selectBookToOffer => 'اختر كتابك للعرض';
  @override
  String get swapMessageHint =>
      'عرّف بنفسك، اقترح مكاناً للقاء (اختياري)';
  @override
  String get sendRequest => 'إرسال الطلب';
  @override
  String get requestSent => 'تم إرسال الطلب!';
  @override
  String get requests => 'الطلبات';
  @override
  String get received => 'الواردة';
  @override
  String get sent => 'المرسلة';
  @override
  String get history => 'السجل';
  @override
  String get requestsYouReceived => 'الطلبات الواردة إليك';
  @override
  String get requestsYouSent => 'الطلبات التي أرسلتها';
  @override
  String get requestsHistory => 'مقبولة، مرفوضة، مكتملة';
  @override
  String get statusPending => 'قيد الانتظار';
  @override
  String get statusAccepted => 'مقبول';
  @override
  String get statusDeclined => 'مرفوض';
  @override
  String get statusCompleted => 'مكتمل';
  @override
  String get statusCancelled => 'ملغى';
  @override
  String get accept => 'قبول';
  @override
  String get decline => 'رفض';
  @override
  String get declineReason => 'السبب (اختياري)';
  @override
  String get declineReasonLocation => 'الموقع بعيد جداً';
  @override
  String get declineReasonBookPreference => 'تفضيل الكتاب';
  @override
  String get declineReasonAlreadySwapped => 'تم التبديل مسبقاً';
  @override
  String get swapAcceptedOpenChat => 'تم قبول التبديل! تم فتح المحادثة للتنسيق.';
  @override
  String get swapAcceptedWithCheck => 'تم قبول التبديل! ✅';
  @override
  String get markAsComplete => 'تعيين كمكتمل';
  @override
  String get cancelSwap => 'إلغاء التبديل';
  @override
  String get cancelSwapConfirm => 'هل أنت متأكد من إلغاء هذا التبديل؟';
  @override
  String get swapCancelledMessage => 'تم إلغاء التبديل.';
  @override
  String swapRequestDistanceKm(int km) => '${km.toStringAsFixed(0)} كم';
  @override
  String get youHaveConfirmed => 'لقد أكدت';
  @override
  String waitingForToConfirm(String name) => 'في انتظار تأكيد $name';
  @override
  String get swapCompletedMessage => 'تم التبديل! تم تعليم الكتب كمُبدَّلة.';
  @override
  String get openChat => 'فتح المحادثة';
  @override
  String get requestSwapToMessage => 'اطلب تبديلاً لمراسلة هذا المستخدم.';
  @override
  String get swapRequestDetails => 'تفاصيل الطلب';
  @override
  String get requestedBookLabel => 'الكتاب المطلوب';
  @override
  String get offeredBookLabel => 'الكتاب المعروض';
  @override
  String get swapRequestNoteHeading => 'ملاحظة';
  @override
  String get swapRequestedOn => 'تاريخ الطلب';
  @override
  String get swapRequestNotFound => 'تعذر العثور على هذا الطلب.';
  @override
  String get swapRequestAccessDenied => 'ليس لديك صلاحية لعرض هذا الطلب.';
  @override
  String get noReceivedRequests => 'لا توجد طلبات واردة';
  @override
  String get noSentRequests => 'لا توجد طلبات مرسلة';
  @override
  String get noRequestHistory => 'لا يوجد سجل طلبات';
  @override
  String get coordinateMeetupMessage => 'رائع! دعنا ننسق وقت ومكان اللقاء.';
  @override
  String coordinateMeetupWithBooksEn(String requestedTitle, String offeredTitle) =>
      'Great! Let\'s coordinate when and where to meet. Swapping your «$requestedTitle» for my «$offeredTitle».';
  @override
  String coordinateMeetupWithBooksAr(String requestedTitle, String offeredTitle) =>
      'رائع! دعنا ننسق وقت ومكان اللقاء. تبديل كتابك «$requestedTitle» مع كتابي «$offeredTitle».';
  @override
  String youAndPerson(String name) => 'أنت و$name';

  // My Books Screen
  @override
  String get myBooks => 'كتبي';
  @override
  String get myClubs => 'نواديي';
  @override
  String get members => 'الأعضاء';
  @override
  String membersCount(int count) => '$count عضو';
  @override
  String get messages => 'الرسائل';
  @override
  String get noMessagesYet => 'لا توجد رسائل بعد';
  @override
  String get chatDateToday => 'اليوم';
  @override
  String get chatDateYesterday => 'أمس';
  @override
  String get chatInputHint => 'اكتب رسالة…';
  @override
  String get chatSendTooltip => 'إرسال الرسالة';
  @override
  String get chatScreenTitle => 'محادثة';
  @override
  String get chatErrorLoadingConversation => 'تعذر تحميل المحادثة';
  @override
  String get chatConversationNotFound => 'لم يُعثر على المحادثة';
  @override
  String get chatErrorLoadingMessages => 'تعذر تحميل الرسائل';
  @override
  String get chatMessageSendingSlow =>
      'الرسالة تستغرق وقتاً أطول من المتوقع…';
  @override
  String get chatMessageSendFailed => 'فشل إرسال الرسالة';
  @override
  String get chatSwapAcceptedSnack => 'تم قبول طلب التبديل';
  @override
  String get chatSwapAcceptFailed => 'تعذر قبول طلب التبديل';
  @override
  String get startConversation => 'ابدأ محادثة!';
  @override
  String get noClubsYet => 'لا توجد نوادٍ بعد';
  @override
  String get joinFirstBookClub => 'انضم إلى أول نادي كتاب!';
  @override
  String get browseBooks => 'تصفح الكتب';
  @override
  String get exploreClubs => 'استكشف النوادي';
  @override
  String get clubsJoined => 'منضم إليها';
  @override
  String get clubsCreated => 'أنشأتها';
  @override
  String get searchClubs => 'ابحث عن النوادي…';
  @override
  String get noClubsAvailable => 'لا توجد نوادٍ متاحة';
  @override
  String get imageUploadFailedRetry => 'فشل رفع الصورة. انقر لإعادة المحاولة.';
  @override
  String get noMyBooks => 'لم تقم بإضافة أي كتب بعد';
  @override
  String get listYourFirstBook => 'أضف أول كتاب لك!';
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

  @override
  String get navTabHome => 'الرئيسية';
  @override
  String get navTabClubs => 'أندية الكتب';
  @override
  String get createClubAppBar => 'إنشاء';
  @override
  String get createClubScreenTitle => 'إنشاء نادي كتاب';
  @override
  String get createClubFormClubNameLabel => 'اسم النادي';
  @override
  String get createClubFormDescriptionLabel => 'الوصف';
  @override
  String get createClubFormBookTitleLabel => 'عنوان الكتاب';
  @override
  String get createClubFormClubFocusLabel => 'تركيز النادي';
  @override
  String get createClubFocusGenreBased => 'حسب النوع الأدبي';
  @override
  String get createClubFocusBookSpecific => 'حسب الكتاب المحدد';
  @override
  String get createClubPrivateLabel => 'نادي خاص';
  @override
  String get createClubPrivateSubtitle => 'يمكن للأعضاء المدعوين فقط الانضمام';
  @override
  String get createClubPublicSubtitle =>
      'يمكن لأي شخص العثور على النادي والانضمام إليه';
  @override
  String get createClubCoverHelper => 'صورة الغلاف (اختياري)';
  @override
  String get createClubHintClubName => 'مثال: نادي عشاق الغموض';
  @override
  String get createClubHintDescription =>
      'صف للأعضاء عن ماذا يتحدث هذا النادي…';
  @override
  String get createClubHintBookTitle => 'مثال: هاري بوتر';
  @override
  String get createClubSubmitLabel => 'إنشاء النادي';
  @override
  String get clubDetails => 'تفاصيل النادي';
  @override
  String get joinClub => 'انضم للنادي';
  @override
  String get leaveClub => 'مغادرة النادي';
  @override
  String get kickMember => 'إزالة عضو';
  @override
  String get kickMemberTitle => 'إزالة العضو؟';
  @override
  String kickMemberConfirm(String memberName) =>
      'إزالة $memberName من هذا النادي؟ يمكنه الانضمام مجدداً عبر دعوة إذا كان النادي عاماً.';
  @override
  String get memberKicked => 'تمت إزالة العضو';
  @override
  String get makeClubPrivate => 'جعل النادي خاصاً';
  @override
  String get makeClubPublic => 'جعل النادي عاماً';
  @override
  String get clubPrivacyNowPrivate => 'النادي أصبح خاصاً';
  @override
  String get clubPrivacyNowPublic => 'النادي أصبح عاماً';
  @override
  String get clubOwnerBadge => 'المالك';
  @override
  String get shareClubInvite => 'مشاركة الدعوة';
  @override
  String get clubInviteShareSubject => 'انضم إلى نادي الكتاب على كتابنا';
  @override
  String clubInviteShareMessage(String clubName, String inviteLink) =>
      'انضم إلى "$clubName" على كتابنا!\n$inviteLink';
  @override
  String get delete => 'حذف';
  @override
  String get deleteDiscussionTitle => 'حذف النقاش';
  @override
  String get deleteDiscussionConfirm => 'هل أنت متأكد أنك تريد حذف هذا النقاش؟';
  @override
  String get discussionDeleted => 'تم حذف النقاش';
  @override
  String discussionReplies(int count) {
    if (count == 0) return 'لا ردود';
    if (count == 1) return 'رد واحد';
    return '$count ردود';
  }
  @override
  String get deleteReplyTitle => 'حذف الرد';
  @override
  String get deleteReplyConfirm => 'هل أنت متأكد أنك تريد حذف هذا الرد؟';
  @override
  String get replyDeleted => 'تم حذف الرد';
  @override
  String get discussionScreenTitle => 'النقاش';
  @override
  String get discussionNotFound => 'لم يُعثر على النقاش';
  @override
  String get discussionReplyTakingLong => 'الرد يستغرق وقتاً أطول من المتوقع...';
  @override
  String get discussionReplyPostFailed => 'تعذر إرسال الرد';
  @override
  String get discussionNoRepliesYet => 'لا توجد ردود بعد';
  @override
  String get discussionBeFirstToReply => 'كن أول من يرد!';
  @override
  String get discussionErrorLoadingReplies => 'تعذر تحميل الردود';
  @override
  String get discussionWriteReplyHint => 'اكتب رداً...';
  @override
  String get discussionErrorLoading => 'تعذر تحميل النقاش';
  @override
  String get discussionFailedDelete => 'تعذر حذف النقاش.';
  @override
  String get replyFailedDelete => 'تعذر حذف الرد.';
  @override
  String get clubDiscussionsTitle => 'النقاشات';
  @override
  String get clubNoDiscussionsYet => 'لا توجد نقاشات بعد';
  @override
  String get clubBeFirstDiscussion => 'كن أول من يبدأ نقاشاً!';
  @override
  String get clubDiscussionsLoadError => 'تعذر تحميل النقاشات';
  @override
  String get clubDiscussionInputHint => 'شارك أفكارك...';
  @override
  String get clubDiscussionPostTakingLong =>
      'إرسال النقاش يستغرق وقتاً أطول من المتوقع...';
  @override
  String get clubDiscussionPostFailed => 'تعذر نشر النقاش';
  @override
  String get clubLanguageFieldLabel => 'لغة النادي';
  @override
  String get navTabProfile => 'الملف';
  @override
  String get home => 'الرئيسية';
  @override
  String get bookClubs => 'أندية الكتب';
  @override
  String get notifications => 'الإشعارات';
  @override
  String get globalSearchHint => 'البحث بالعنوان أو المؤلف';
  @override
  String get notificationsComingSoon => 'الإشعارات قريباً';
  @override
  String get notificationsEmpty => 'لا توجد إشعارات بعد';
  @override
  String get notificationsMarkAllRead => 'تحديد الكل كمقروء';

  @override
  String get reportUser => 'إبلاغ عن مستخدم';
  @override
  String get blockUser => 'حظر المستخدم';
  @override
  String get unblockUser => 'إلغاء الحظر';
  @override
  String reportUserTitle(String name) => 'إبلاغ عن $name';
  @override
  String get reportUserSubtitle =>
      'أخبرنا بما حدث. نراجع البلاغات للحفاظ على أمان كتابنا.';
  @override
  String get reportReasonHarassment => 'تحرش أو تنمر';
  @override
  String get reportReasonSpam => 'رسائل مزعجة';
  @override
  String get reportReasonInappropriate => 'محتوى غير لائق';
  @override
  String get reportReasonScam => 'احتيال';
  @override
  String get reportReasonOther => 'سبب آخر';
  @override
  String get reportDetailsHint => 'أضف تفاصيل (اختياري)';
  @override
  String get reportDetailsOptional => 'التفاصيل';
  @override
  String get submitReport => 'إرسال البلاغ';
  @override
  String get reportSubmitted => 'تم إرسال البلاغ. شكراً لك.';
  @override
  String blockUserConfirm(String name) =>
      'حظر $name؟ لن يتمكن من مراسلتك ولن ترى كتبه أو طلباته.';
  @override
  String get userBlocked => 'تم حظر المستخدم';
  @override
  String get userUnblocked => 'تم إلغاء الحظر';
  @override
  String get userAlreadyBlocked => 'محظور مسبقاً';
  @override
  String get blockedUsers => 'المستخدمون المحظورون';
  @override
  String get blockedUsersEmpty => 'لم تحظر أحداً بعد';
  @override
  String get defaultUserDisplayName => 'مستخدم';
  @override
  String get cannotMessageBlockedUser =>
      'لقد حظرت هذا المستخدم. ألغِ الحظر من الملف → المستخدمون المحظورون للمراسلة مجدداً.';

  @override
  String get premiumUpgradeTitle => 'ترقية إلى Premium';
  @override
  String get premiumBenefitsUnlimitedBooks => 'كتب غير محدودة';
  @override
  String get premiumBenefitsUnlimitedClubs => 'نوادي غير محدودة';
  @override
  String get premiumBenefitsUnlimitedChats => 'محادثات غير محدودة';
  @override
  String get premiumBenefitsCreateClubs => 'إنشاء نواديك الخاصة';
  @override
  String get premiumBenefitsVerifiedBadge => 'شارة التحقق';
  @override
  String get premiumPriceMonthly => '٤٥ ج.م/شهر';
  @override
  String get premiumPriceYearly => '٤٥٠ ج.م/سنة';
  @override
  String get upgradeNow => 'ترقية الآن';
  @override
  String get maybeLater => 'لاحقاً';
  @override
  String get premiumBadge => 'مميّز';
  @override
  String get subscription => 'الاشتراك';
  @override
  String get planFree => 'مجاني';
  @override
  String get manageSubscription => 'إدارة الاشتراك';
  @override
  String get premiumExpiresOn => 'ينتهي في';
  @override
  String get upgradeToPremiumCardTitle => 'ترقية إلى Premium';
  @override
  String get freeUserBookLimitMessage =>
      'المستخدمون المجانيون يمكنهم إضافة حتى 5 كتب. ترقّ إلى Premium لكتب غير محدودة!';
  @override
  String get freeUserClubLimitMessage =>
      'المستخدمون المجانيون يمكنهم الانضمام حتى 3 نوادي. ترقّ إلى Premium للانضمام دون حد!';
  @override
  String get freeUserChatLimitMessage =>
      'المستخدمون المجانيون يمكنهم بدء حتى 10 محادثات جديدة شهرياً. ترقّ إلى Premium لمراسلة غير محدودة!';
  @override
  String get premiumBenefitsSection => 'المميزات:';
  @override
  String get premiumPricingSection => 'الأسعار:';
  @override
  String get softLaunchGiftTitle => 'هدية الإطلاق التجريبي!';
  @override
  String get softLaunchGiftSubtitle => 'احصل على شهر Premium مجانًا';
  @override
  String get softLaunchFreeNoPayment => 'مجاني لمدة 30 يوم - بدون دفع';
  @override
  String get softLaunchLaterPricing => 'لاحقًا: 45 ج.م/شهر أو 450 ج.م/سنة';
  @override
  String get activateFreeTrial => 'تفعيل التجربة المجانية';
  @override
  String get premiumActivatedTitle => 'تم تفعيل Premium!';
  @override
  String premiumActivatedBody(String endDate) =>
      'لديك الآن وصول غير محدود لمدة 30 يومًا.\n\nتنتهي التجربة: $endDate\n\nاستمتع بكل الميزات!';
  @override
  String get startExploring => 'ابدأ الاستكشاف';
  @override
  String get trialEndedTitle => 'انتهت تجربة Premium';
  @override
  String trialEndedBody(int books, int clubs, int messages) =>
      'شكرًا لتجربة Premium!\n\nاستخدامك:\n- $books كتب مضافة\n- $clubs نوادٍ منضم إليها\n- $messages رسائل مرسلة\n\nانضم لقائمة الانتظار للحصول على خصم الإطلاق والدخول المبكر.';
  @override
  String get joinWaitlist => 'انضم لقائمة الانتظار';
  @override
  String get continueFree => 'المتابعة بالخطة المجانية';
  @override
  String get premiumBenefitPriorityFeed => 'أولوية في موجز التبديل';
  @override
  String get premiumTrialBadgeLabel => 'مميّز (تجريبي)';
  @override
  String trialDaysLeftLabel(int days) => 'تجريبي • متبقي $days يوم';
  @override
  String trialEndsInDaysBanner(int days) => 'تنتهي تجربة Premium خلال $days أيام';
  @override
  String get trialEndsTomorrowBanner =>
      'تنتهي التجربة غدًا! انضم لقائمة الانتظار لخصم الإطلاق';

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

  @override
  String clubLanguageOptionLabel(String key) {
    switch (key) {
      case 'English':
        return 'الإنجليزية';
      case 'Arabic':
        return 'العربية';
      case 'Both':
        return 'عربي وإنجليزي';
      default:
        return key;
    }
  }
}

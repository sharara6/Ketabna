import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_router.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';

/// Phone Verification Screen - Firebase Phone Auth Implementation
///
/// FLOW:
/// 1. User enters phone number (+20 pre-filled)
/// 2. Request OTP via SMS
/// 3. Receive verification ID from Firebase
/// 4. Display OTP input field
/// 5. User manually enters 6-digit code
/// 6. Sign in with verificationId + code
/// 7. Navigate to Home (if returning user) or Onboarding (if new user)
///
/// STATES:
/// - _showOtpInput = false: Phone number entry screen
/// - _showOtpInput = true: OTP code entry screen
/// - _isLoading: Block UI during network requests
/// - _verificationId: Temporary token from Firebase (max ~15 min validity)
///
/// SECURITY NOTES:
/// - Phone number always formatted with country code (+20)
/// - OTP code is 6 digits, numeric only
/// - VerificationId is temporary; codes expire ~15 minutes
/// - No hardcoded credentials; all via Firebase Auth
/// - App Check (Play Integrity) enabled in main.dart
///
/// ERROR HANDLING:
/// - Phone errors: "invalid-phone-number", "too-many-requests", "device-blocked"
/// - OTP errors: "invalid-verification-code", "code-expired"
/// - Network errors: Caught and displayed to user
/// - Non-fatal errors: User can retry immediately

class PhoneVerificationScreen extends ConsumerStatefulWidget {
  final String? initialPhoneNumber;

  const PhoneVerificationScreen({
    super.key,
    this.initialPhoneNumber,
  });

  @override
  ConsumerState<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState
    extends ConsumerState<PhoneVerificationScreen>
    with SingleTickerProviderStateMixin {
  final _phoneFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _phoneFocusNode = FocusNode();

  bool _isLoading = false;
  String? _verificationId;
  bool _showOtpInput = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 1, vsync: this);
    if (widget.initialPhoneNumber != null) {
      _phoneController.text = widget.initialPhoneNumber!;
    } else {
      // Pre-fill with +20 for Egypt
      _phoneController.text = '+20';
    }
    // Focus phone field when screen loads so user can type immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_showOtpInput) _phoneFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _phoneFocusNode.dispose();
    _tabController.dispose();
    super.dispose();
  }

  /// STEP 1: Request SMS code
  ///
  /// 1. Validate phone number format
  /// 2. Ensure country code is present
  /// 3. Call Firebase verifyPhoneNumber()
  /// 4. Receive verificationId (temporary token)
  /// 5. Show OTP input screen if successful
  ///
  /// ERROR CODES:
  /// - invalid-phone-number: Bad format or not Egyptian
  /// - too-many-requests: Rate-limited; wait 15-30 min
  /// - device-blocked: Too many failed attempts; try different device
  /// - network-request-failed: Check internet connection
  Future<void> _handlePhoneSubmit() async {
    if (!_phoneFormKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authRepository = ref.read(authRepositoryProvider);
      String phoneNumber = _phoneController.text.trim();

      // Ensure phone number starts with +
      if (!phoneNumber.startsWith('+')) {
        phoneNumber = '+$phoneNumber';
      }

      await authRepository.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        onCodeSent: (credential) {
          if (mounted) {
            setState(() {
              _showOtpInput = true;
              _verificationId = credential.verificationId;
            });

            final t = AppStrings.get(ref.read(localeProvider));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(t.otpCodeSent),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        onError: (error) {
          if (mounted) {
            final t = AppStrings.get(ref.read(localeProvider));
            String errorMsg = _formatFirebaseError(error.code);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${t.phoneVerificationFailed}: $errorMsg'),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        onCodeAutoRetrievalTimeout: (credential) {
          if (mounted) {
            setState(() {
              _verificationId = credential.verificationId;
            });
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// STEP 2: Submit OTP code
  ///
  /// 1. Validate 6-digit code format
  /// 2. Create PhoneAuthCredential with verificationId + code
  /// 3. Sign in user
  /// 4. Create Firestore user document
  /// 5. Navigate based on onboarding status
  ///
  /// ERROR CODES:
  /// - invalid-verification-code: Wrong code entered
  /// - code-expired: Too long since SMS sent (~15 min limit)
  /// - too-many-requests: Too many failed code attempts
  /// - invalid-verification-id: Session expired; request new code

  /// Convert Firebase error codes to user-friendly messages
  String _formatFirebaseError(String code) {
    switch (code) {
      case 'too-many-requests':
        return 'Too many attempts. Please try again in 15-30 minutes.';
      case 'invalid-phone-number':
        return 'Invalid phone number format. Use +20XXXXXXXXXX';
      case 'missing-phone-number':
        return 'Please enter a phone number';
      case 'app-not-verified':
        return 'App verification failed. Try again or restart app.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      case 'invalid-verification-code':
        return 'Wrong code. Please check and try again.';
      case 'code-expired':
        return 'Code expired. Request a new one.';
      case 'user-not-found':
        return 'Email not found. Please sign up.';
      case 'wrong-password':
        return 'Wrong password. Please try again.';
      case 'invalid-email':
        return 'Invalid email format.';
      default:
        return 'An error occurred. Please try again.';
    }
  }

  Future<void> _handleOtpSubmit() async {
    if (!_otpFormKey.currentState!.validate()) {
      return;
    }

    if (_verificationId == null) {
      final t = AppStrings.get(ref.read(localeProvider));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.phoneVerificationFailed),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authRepository = ref.read(authRepositoryProvider);
      final credential = await authRepository.signInWithPhoneNumber(
        verificationId: _verificationId!,
        smsCode: _otpController.text.trim(),
      );

      if (mounted) {
        final t = AppStrings.get(ref.read(localeProvider));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.signUpSuccessful),
            backgroundColor: Colors.green,
          ),
        );
        // Update auth notifier immediately so router redirect runs and sends
        // the user to onboarding (new user) or home (returning user).
        final user = credential.user;
        if (user != null) {
          ref.read(authRefreshNotifierProvider).setUser(user);
        }
      }
    } catch (e) {
      if (mounted) {
        String errorMsg = _formatFirebaseError(e.toString());
        if (e.toString().contains('too-many-requests')) {
          errorMsg = 'Too many attempts. Please try again later.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);

    if (_showOtpInput) {
      final colorScheme = Theme.of(context).colorScheme;
      return Scaffold(
        appBar: AppBar(
          title: Text(t.enterOtp),
          actions: const [LanguageSwitcher()],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _otpFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  Text(
                    t.otpCodeSent,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          letterSpacing: 8,
                          fontWeight: FontWeight.w600,
                        ),
                    decoration: InputDecoration(
                      labelText: t.enterOtp,
                      prefixIcon: Icon(
                        Icons.sms_outlined,
                        color: colorScheme.primary.withValues(alpha: 0.8),
                      ),
                      counterText: '',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'OTP is required';
                      }
                      if (value.length != 6) {
                        return 'OTP must be 6 digits';
                      }
                      return null;
                    },
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _handleOtpSubmit(),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleOtpSubmit,
                    child: SizedBox(
                      height: 22,
                      child: _isLoading
                          ? CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  colorScheme.onPrimary),
                            )
                          : Text(t.continueButton),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            setState(() => _showOtpInput = false);
                            _otpController.clear();
                          },
                    child: Text(t.phoneNumber),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    final primary = colorScheme.primary;

    return DefaultTabController(
      length: 1,
      initialIndex: 0,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                primary.withValues(alpha: 0.08),
                colorScheme.surface,
                colorScheme.surfaceContainerHighest,
              ],
              stops: const [0.0, 0.35, 1.0],
            ),
          ),
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: const [LanguageSwitcher(forAppBar: false)],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 32),
                        Icon(
                          Icons.menu_book_rounded,
                          size: 64,
                          color: primary.withValues(alpha: 0.9),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          t.appTitle,
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(
                                color: primary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          t.appSubtitle,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          t.landingTagline,
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: colorScheme.onSurfaceVariant
                                        .withValues(alpha: 0.9),
                                    height: 1.4,
                                  ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 40),
                        Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: colorScheme.outline.withValues(alpha: 0.2),
                              width: 1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TabBar(
                                  controller: _tabController,
                                  tabs: [
                                    Tab(text: t.phoneNumber),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  height: 240,
                                  child: TabBarView(
                                    controller: _tabController,
                                    children: [
                                      // Phone Sign In Tab
                                      Form(
                                        key: _phoneFormKey,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              t.enterPhoneNumber,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    color:
                                                        colorScheme.onSurface,
                                                  ),
                                            ),
                                            const SizedBox(height: 16),
                                            TextFormField(
                                              controller: _phoneController,
                                              focusNode: _phoneFocusNode,
                                              keyboardType: TextInputType.phone,
                                              enabled: !_isLoading,
                                              autofocus: true,
                                              decoration: InputDecoration(
                                                labelText: t.phoneNumber,
                                                prefixIcon: Icon(
                                                  Icons.phone_android_rounded,
                                                  color: primary.withValues(
                                                      alpha: 0.8),
                                                ),
                                                hintText: '+201XXXXXXXXX',
                                              ),
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return '${t.phoneNumber} is required';
                                                }
                                                final digits = value.replaceAll(
                                                    RegExp(r'\D'), '');
                                                if (digits.length < 10) {
                                                  return 'Please enter a valid phone number';
                                                }
                                                return null;
                                              },
                                              textInputAction:
                                                  TextInputAction.done,
                                              onFieldSubmitted: (_) =>
                                                  _handlePhoneSubmit(),
                                            ),
                                            const SizedBox(height: 24),
                                            ElevatedButton(
                                              onPressed: _isLoading
                                                  ? null
                                                  : _handlePhoneSubmit,
                                              child: SizedBox(
                                                height: 22,
                                                child: _isLoading
                                                    ? CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        valueColor:
                                                            AlwaysStoppedAnimation<
                                                                    Color>(
                                                                colorScheme
                                                                    .onPrimary),
                                                      )
                                                    : Text(t.continueButton),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

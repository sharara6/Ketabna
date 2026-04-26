import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/router/app_router.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';

/// Phone Verification Screen - Firebase Phone Auth Implementation
///
/// FLOW:
/// 1. User enters 11-digit Egyptian mobile (e.g. 01xxxxxxxxx), sent as +20…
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

/// Validation message + error border for fields on this screen.
const Color _phoneFieldErrorColor = Color(0xFFF34747);

/// Phone auth description line (login subtitle).
const Color _phoneAuthDescriptionColor = Color(0xFF898989);

/// OTP digit box idle border.
const Color _otpBoxBorderColor = Color(0xFFE0E0E0);

const int _otpCodeLength = 6;
const double _otpBoxHeight = 50;
const double _otpBoxGap = 10;
/// Horizontal inset from screen edges for OTP screen content (scroll + footer).
const double _otpContentHorizontalPadding = 24;

const double _primaryButtonHeight = 54;
const double _primaryButtonRadius = 30;

/// Explicit style so pill shape is never overridden by global theme merge.
ButtonStyle _phoneVerificationPrimaryButtonStyle() {
  return ElevatedButton.styleFrom(
    elevation: 0,
    shadowColor: Colors.transparent,
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    backgroundColor: AppTheme.primaryColor,
    foregroundColor: Colors.white,
    disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
    disabledBackgroundColor: AppTheme.primaryColor.withValues(alpha: 0.45),
    minimumSize: const Size(0, _primaryButtonHeight),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_primaryButtonRadius),
    ),
  );
}

ThemeData _phoneVerificationScreenTheme(ThemeData base) {
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: AppTheme.primaryColor,
      onPrimary: Colors.white,
    ),
    appBarTheme: base.appBarTheme.copyWith(
      foregroundColor: AppTheme.primaryColor,
      iconTheme: const IconThemeData(color: AppTheme.primaryColor),
    ),
    iconTheme: const IconThemeData(color: AppTheme.primaryColor),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppTheme.primaryColor)
          .merge(base.textButtonTheme.style),
    ),
  );
}

class _PhoneVerificationScreenState
    extends ConsumerState<PhoneVerificationScreen> {
  static const int _mobileDigitCount = 11;
  static const String _dialCode = '+20';

  final _phoneFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _mobilePhoneController = TextEditingController();
  final _phoneFocusNode = FocusNode();

  /// Initialized at declaration so hot reload never leaves these uninitialized
  /// (late + initState-only init breaks after reload on a living State).
  final List<TextEditingController> _otpDigitControllers =
      List.generate(_otpCodeLength, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes =
      List.generate(_otpCodeLength, (_) => FocusNode());

  bool _isLoading = false;
  String? _verificationId;
  bool _showOtpInput = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPhoneNumber != null) {
      _applyInitialMobileDigits(widget.initialPhoneNumber!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_showOtpInput) _phoneFocusNode.requestFocus();
    });
  }

  /// Normalizes stored digits to 11-char local form (0 + 10 national) when possible.
  void _applyInitialMobileDigits(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('20') && digits.length >= 12) {
      digits = digits.substring(2);
    }
    if (digits.length == 10 && digits.startsWith('1')) {
      _mobilePhoneController.text = '0$digits';
    } else if (digits.length <= _mobileDigitCount) {
      _mobilePhoneController.text = digits;
    }
  }

  @override
  void dispose() {
    _mobilePhoneController.dispose();
    for (final c in _otpDigitControllers) {
      c.dispose();
    }
    for (final n in _otpFocusNodes) {
      n.dispose();
    }
    _phoneFocusNode.dispose();
    super.dispose();
  }

  String _otpCombinedCode() =>
      _otpDigitControllers.map((c) => c.text).join();

  void _clearOtpDigits() {
    for (final c in _otpDigitControllers) {
      c.clear();
    }
  }

  void _syncOtpDigit(int index, String raw, FormFieldState<String> field) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 1) {
      for (var i = 0; i < _otpCodeLength; i++) {
        _otpDigitControllers[i].clear();
      }
      for (var k = 0; k < digits.length && k < _otpCodeLength; k++) {
        _otpDigitControllers[k].text = digits[k];
      }
      field.didChange(_otpCombinedCode());
      final nextFocus = digits.length >= _otpCodeLength
          ? _otpCodeLength - 1
          : digits.length;
      _otpFocusNodes[nextFocus].requestFocus();
      return;
    }
    final ch = digits;
    _otpDigitControllers[index].value = TextEditingValue(
      text: ch,
      selection: TextSelection.collapsed(offset: ch.length),
    );
    field.didChange(_otpCombinedCode());
    if (ch.isNotEmpty && index < _otpCodeLength - 1) {
      _otpFocusNodes[index + 1].requestFocus();
    }
  }

  KeyEventResult _onOtpKey(
    FocusNode node,
    KeyEvent event,
    int index,
    FormFieldState<String> field,
  ) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey != LogicalKeyboardKey.backspace) {
      return KeyEventResult.ignored;
    }
    if (_otpDigitControllers[index].text.isNotEmpty) {
      return KeyEventResult.ignored;
    }
    if (index <= 0) return KeyEventResult.ignored;
    _otpDigitControllers[index - 1].clear();
    field.didChange(_otpCombinedCode());
    _otpFocusNodes[index - 1].requestFocus();
    return KeyEventResult.handled;
  }

  Widget _otpDigitBox(int index, FormFieldState<String> field) {
    final radius = BorderRadius.circular(AppSpacing.radiusSm);
    return SizedBox(
      width: double.infinity,
      height: _otpBoxHeight,
      child: Focus(
        onKeyEvent: (node, event) => _onOtpKey(node, event, index, field),
        child: ListenableBuilder(
          listenable: _otpFocusNodes[index],
          builder: (context, _) {
            final focused = _otpFocusNodes[index].hasFocus && !_isLoading;
            final borderColor =
                focused ? AppTheme.primaryColor : _otpBoxBorderColor;
            final borderWidth = focused ? 2.0 : 1.5;
            return DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: radius,
                border: Border.all(color: borderColor, width: borderWidth),
              ),
              child: Center(
                child: TextField(
                  controller: _otpDigitControllers[index],
                  focusNode: _otpFocusNodes[index],
                  enabled: !_isLoading,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  textAlignVertical: TextAlignVertical.center,
                  maxLines: 1,
                  maxLength: 1,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        fontSize: 22,
                        height: 1.0,
                      ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    filled: false,
                    counterText: '',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 4),
                  ),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (v) => _syncOtpDigit(index, v, field),
                  onSubmitted: (_) {
                    if (index == _otpCodeLength - 1) {
                      _handleOtpSubmit();
                    }
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _mobileDigitsOnly() =>
      _mobilePhoneController.text.replaceAll(RegExp(r'\D'), '');

  bool _isValidEgMobile11(String digits) {
    if (digits.length != _mobileDigitCount) return false;
    // Egyptian mobile: 010 / 011 / 012 / 015 + 8 digits
    return RegExp(r'^01[0125]\d{8}$').hasMatch(digits);
  }

  /// E.164 for Firebase: +20 + 10 digits (strip leading 0 from local 11-digit).
  String _fullPhoneNumber() {
    final d = _mobileDigitsOnly();
    if (d.length == _mobileDigitCount && d.startsWith('0')) {
      return '$_dialCode${d.substring(1)}';
    }
    return '$_dialCode$d';
  }

  /// E.164 Egyptian mobile with middle digits hidden, e.g. +2011 **** 6789
  String _maskedDisplayPhone() {
    final d = _fullPhoneNumber().replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('20') && d.length == 12) {
      final n = d.substring(2);
      if (n.length == 10) {
        return '+20${n.substring(0, 2)} **** ${n.substring(6)}';
      }
    }
    if (d.length >= 8) {
      final last4 = d.substring(d.length - 4);
      final keep = d.length - 6;
      if (keep >= 1 && keep < d.length - 4) {
        return '+${d.substring(0, keep)} **** $last4';
      }
    }
    return _fullPhoneNumber();
  }

  void _goBackToPhoneEntry() {
    if (_isLoading) return;
    setState(() => _showOtpInput = false);
    _clearOtpDigits();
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
      final phoneNumber = _fullPhoneNumber();

      await authRepository.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        onCodeSent: (credential) {
          if (mounted) {
            setState(() {
              _showOtpInput = true;
              _verificationId = credential.verificationId;
            });
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _otpFocusNodes.isNotEmpty) {
                _otpFocusNodes[0].requestFocus();
              }
            });

            final t = AppStrings.get(ref.read(localeProvider));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(t.otpCodeSent),
                backgroundColor: Theme.of(context).colorScheme.tertiary,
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
        smsCode: _otpCombinedCode(),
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

  OutlineInputBorder _fieldOutlineBorder(
    ColorScheme colorScheme, {
    bool focused = false,
    bool error = false,
  }) {
    final color = error
        ? _phoneFieldErrorColor
        : focused
            ? colorScheme.primary
            : colorScheme.outline;
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      borderSide: BorderSide(
        color: color,
        width: focused || error ? 1.2 : 1,
      ),
    );
  }

  Widget _buildOtpView() {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final colorScheme = Theme.of(context).colorScheme;

    final maskedPhone = _maskedDisplayPhone();

    return Scaffold(
      key: const ValueKey(true),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: _otpContentHorizontalPadding,
                ),
                child: Form(
                  key: _otpFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 48),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: IconButton(
                          onPressed: _goBackToPhoneEntry,
                          iconSize: 44,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: 48,
                            height: 48,
                          ),
                          style: IconButton.styleFrom(
                            foregroundColor: colorScheme.onSurface,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ),
                          icon: const Icon(Icons.chevron_left),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        t.otpVerificationTitle,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                              color: colorScheme.onSurface,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                        textAlign: TextAlign.start,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        t.otpEnterCodeSentToLead,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(
                              color: _phoneAuthDescriptionColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              height: 1.4,
                            ),
                        textAlign: TextAlign.start,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        maskedPhone,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(
                              color: _phoneAuthDescriptionColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                        textAlign: TextAlign.start,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      FormField<String>(
                        initialValue: '',
                        builder: (field) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: SizedBox(
                                height: _otpBoxHeight,
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (var i = 0; i < _otpCodeLength; i++) ...[
                                      if (i > 0)
                                        const SizedBox(width: _otpBoxGap),
                                      Expanded(
                                        child: _otpDigitBox(i, field),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            if (field.hasError)
                              Padding(
                                padding: const EdgeInsets.only(top: AppSpacing.sm),
                                child: Text(
                                  field.errorText ?? '',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: _phoneFieldErrorColor,
                                        height: 1.25,
                                      ),
                                ),
                              ),
                          ],
                        ),
                        validator: (_) {
                          final s = _otpCombinedCode();
                          if (s.isEmpty) {
                            return t.otpCodeRequired;
                          }
                          if (s.length != _otpCodeLength ||
                              !RegExp(r'^\d{6}$').hasMatch(s)) {
                            return t.otpCodeMustBeSixDigits;
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                _otpContentHorizontalPadding,
                0,
                _otpContentHorizontalPadding,
                32,
              ),
              child: SizedBox(
                width: double.infinity,
                height: _primaryButtonHeight,
                child: ElevatedButton(
                  style: _phoneVerificationPrimaryButtonStyle(),
                  onPressed: _isLoading ? null : _handleOtpSubmit,
                  child: _isLoading
                      ? SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colorScheme.onPrimary,
                            ),
                          ),
                        )
                      : Text(t.continueButton),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneView() {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      key: const ValueKey(false),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xl,
                          48,
                          AppSpacing.xl,
                          0,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  t.appTitle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineLarge
                                      ?.copyWith(
                                        color: AppTheme.primaryColor,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 32,
                                        letterSpacing: -0.6,
                                        height: 1.15,
                                      ),
                                ),
                              ),
                            ),
                            const LanguageSwitcher(forAppBar: false),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 44),
                            Text(
                              t.phoneAuthHeadline,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: colorScheme.onSurface,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    height: 1.25,
                                  ),
                              textAlign: TextAlign.start,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              t.phoneAuthOtpNotice,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    color: _phoneAuthDescriptionColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    height: 1.4,
                                  ),
                              textAlign: TextAlign.start,
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                            Form(
                              key: _phoneFormKey,
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    t.mobileNumber,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: colorScheme.onSurface,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: TextFormField(
                                      controller: _mobilePhoneController,
                                      focusNode: _phoneFocusNode,
                                      keyboardType: TextInputType.phone,
                                      enabled: !_isLoading,
                                      autofocus: true,
                                      maxLines: 1,
                                      minLines: 1,
                                      autovalidateMode:
                                          AutovalidateMode.onUserInteraction,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(
                                          _mobileDigitCount,
                                        ),
                                      ],
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            color: colorScheme.onSurface,
                                          ),
                                      decoration: InputDecoration(
                                        hintText: t.phoneDigitsHint,
                                        isDense: true,
                                        filled: true,
                                        fillColor: colorScheme.surface,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.md,
                                          vertical: 14,
                                        ),
                                        errorStyle: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: _phoneFieldErrorColor,
                                              height: 1.25,
                                            ),
                                        border: _fieldOutlineBorder(
                                          colorScheme,
                                        ),
                                        enabledBorder: _fieldOutlineBorder(
                                          colorScheme,
                                        ),
                                        focusedBorder: _fieldOutlineBorder(
                                          colorScheme,
                                          focused: true,
                                        ),
                                        errorBorder: _fieldOutlineBorder(
                                          colorScheme,
                                          error: true,
                                        ),
                                        focusedErrorBorder:
                                            _fieldOutlineBorder(
                                          colorScheme,
                                          focused: true,
                                          error: true,
                                        ),
                                      ),
                                      validator: (value) {
                                        final digits = (value ?? '')
                                            .replaceAll(RegExp(r'\D'), '');
                                        if (digits.isEmpty) {
                                          return '${t.phoneNumber} is required';
                                        }
                                        if (!_isValidEgMobile11(digits)) {
                                          return t.phoneNumberInvalid;
                                        }
                                        return null;
                                      },
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) =>
                                          _handlePhoneSubmit(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  0,
                  AppSpacing.xl,
                  32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              height: 1.35,
                            ),
                        children: [
                          TextSpan(text: t.phonePrivacyAgreementLead),
                          TextSpan(
                            text: t.phonePrivacyPolicyLabel,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: _primaryButtonHeight,
                      child: ElevatedButton(
                        style: _phoneVerificationPrimaryButtonStyle(),
                        onPressed:
                            _isLoading ? null : _handlePhoneSubmit,
                        child: _isLoading
                            ? SizedBox(
                                width: 26,
                                height: 26,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    colorScheme.onPrimary,
                                  ),
                                ),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _phoneVerificationScreenTheme(Theme.of(context)),
      child: _showOtpInput ? _buildOtpView() : _buildPhoneView(),
    );
  }
}

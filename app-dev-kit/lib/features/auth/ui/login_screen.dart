// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/env.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_notification.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _googleLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final strings = AppLocalizations.of(context);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = strings.loginMissingCredentials);
      return;
    }

    ref.read(authLoadingProvider.notifier).setLoading(true);
    setState(() => _error = null);
    try {
      await ref
          .read(authRepositoryProvider)
          .signIn(email: email, password: password);
    } on AuthException catch (error) {
      if (mounted) {
        final detail = error.message.trim();
        setState(
          () => _error = detail.isEmpty
              ? strings.loginFailed
              : '${strings.loginFailed}\n$detail',
        );
      }
    } on Exception {
      if (mounted) setState(() => _error = strings.loginFailed);
    } finally {
      if (mounted) {
        ref.read(authLoadingProvider.notifier).setLoading(false);
      }
    }
  }

  Future<void> _resetPassword() async {
    final strings = AppLocalizations.of(context);
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _error = strings.loginResetNeedsEmail);
      return;
    }

    ref.read(authLoadingProvider.notifier).setLoading(true);
    setState(() => _error = null);
    try {
      await ref.read(authRepositoryProvider).resetPassword(email: email);
      if (!mounted) return;
      AppNotification.show(
        context,
        strings.loginResetSent,
        type: AppNotificationType.success,
      );
    } on AuthException catch (error) {
      if (mounted) {
        final detail = error.message.trim();
        setState(
          () => _error = detail.isEmpty
              ? strings.loginResetFailed
              : '${strings.loginResetFailed}\n$detail',
        );
      }
    } finally {
      if (mounted) {
        ref.read(authLoadingProvider.notifier).setLoading(false);
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    final strings = AppLocalizations.of(context);
    final clientId = Env.googleWebClientId.trim();
    if (clientId.isEmpty || clientId.startsWith('YOUR-')) {
      setState(() => _error = strings.loginGoogleNotConfigured);
      return;
    }

    ref.read(authLoadingProvider.notifier).setLoading(true);
    setState(() {
      _error = null;
      _googleLoading = true;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .signInWithGoogle(serverClientId: clientId);
    } on GoogleSignInException catch (error) {
      if (error.code != GoogleSignInExceptionCode.canceled && mounted) {
        setState(() => _error = strings.loginGoogleFailed);
      }
    } on AuthException catch (error) {
      if (mounted) {
        final detail = error.message.trim();
        setState(
          () => _error = detail.isEmpty
              ? strings.loginGoogleFailed
              : '${strings.loginGoogleFailed}\n$detail',
        );
      }
    } on Exception {
      if (mounted) setState(() => _error = strings.loginGoogleFailed);
    } finally {
      if (mounted) {
        setState(() => _googleLoading = false);
        ref.read(authLoadingProvider.notifier).setLoading(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final isLoading = ref.watch(authLoadingProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Directionality(
        textDirection: TextDirection.ltr,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _LoginHeader(strings: strings),
                      const SizedBox(height: 20),
                      _LoginFormCard(
                        strings: strings,
                        emailController: _emailController,
                        passwordController: _passwordController,
                        obscurePassword: _obscurePassword,
                        isLoading: isLoading,
                        googleLoading: _googleLoading,
                        error: _error,
                        onPasswordVisibilityChanged: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        onForgotPassword: _resetPassword,
                        onLogin: _signIn,
                        onGoogleSignIn: _signInWithGoogle,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        strings.loginCopyright,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.inkMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader({required this.strings});

  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            strings.loginVersion,
            style: const TextStyle(
              color: AppColors.navyDeep,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      const SizedBox(height: 18),
      Text(
        strings.loginTitle,
        textDirection: TextDirection.ltr,
        style: const TextStyle(
          color: AppColors.loginNavy,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 18),
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.navyDeep,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x4D141A26),
                    blurRadius: 24,
                    offset: Offset(0, 12),
                    spreadRadius: -8,
                  ),
                  BoxShadow(
                    color: Color(0x24141426),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.menu_book_outlined,
                color: AppColors.loginAmber,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.loginBrandEnglish,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.loginNavy,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    strings.loginBrandUrdu,
                    textDirection: TextDirection.rtl,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.amberDark,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _LoginFormCard extends StatelessWidget {
  const _LoginFormCard({
    required this.strings,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.isLoading,
    required this.googleLoading,
    required this.error,
    required this.onPasswordVisibilityChanged,
    required this.onForgotPassword,
    required this.onLogin,
    required this.onGoogleSignIn,
  });

  final AppLocalizations strings;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isLoading;
  final bool googleLoading;
  final String? error;
  final VoidCallback onPasswordVisibilityChanged;
  final VoidCallback onForgotPassword;
  final VoidCallback onLogin;
  final VoidCallback onGoogleSignIn;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('loginCard'),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A1F2329),
          blurRadius: 24,
          offset: Offset(0, 10),
          spreadRadius: -8,
        ),
        BoxShadow(
          color: Color(0xCCFFFFFF),
          blurRadius: 3,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Theme(
      data: Theme.of(context).copyWith(
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surfaceSoft,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          prefixIconColor: AppColors.loginIconMuted,
          suffixIconColor: AppColors.loginIconMuted,
          hintStyle: const TextStyle(
            color: AppColors.loginIconMuted,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: AppColors.loginNavy,
              width: 1.5,
            ),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (error != null) ...[
            _ErrorBanner(message: error!),
            const SizedBox(height: 14),
          ],
          SizedBox(
            height: 48,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  hintText: strings.loginEmailLabel,
                  prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 48,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => isLoading ? null : onLogin(),
                decoration: InputDecoration(
                  hintText: strings.loginPasswordHint,
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    onPressed: onPasswordVisibilityChanged,
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 16),
            child: SizedBox(
              height: 22,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _ForgotPasswordButton(
                          text: strings.loginForgotPassword,
                          textDirection: TextDirection.ltr,
                          onPressed: isLoading ? null : onForgotPassword,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _ForgotPasswordButton(
                          text: strings.loginForgotPasswordUrdu,
                          textDirection: TextDirection.rtl,
                          onPressed: isLoading ? null : onForgotPassword,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              key: const ValueKey('loginButton'),
              onPressed: isLoading ? null : onLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.loginNavy,
                foregroundColor: Colors.white,
                elevation: 0,
                shadowColor: AppColors.navyDeep.withValues(alpha: 0.36),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: isLoading && !googleLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: strings.loginButtonEnglish,
                            style: const TextStyle(color: Colors.white),
                          ),
                          const TextSpan(text: '  '),
                          TextSpan(
                            text: strings.loginButtonUrdu,
                            style: const TextStyle(color: AppColors.loginAmber),
                          ),
                        ],
                      ),
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: Divider(height: 1, color: Color(0xFFEAE6DC)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  strings.loginDivider,
                  style: const TextStyle(
                    color: AppColors.loginIconMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Expanded(
                child: Divider(height: 1, color: Color(0xFFEAE6DC)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading ? null : onGoogleSignIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.surfaceSoft,
                foregroundColor: AppColors.loginNavy,
                elevation: 3,
                shadowColor: const Color(0x1F1F2329),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: googleLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/icons/google.svg',
                            width: 20,
                            height: 20,
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              strings.loginGoogle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            strings.loginPrivacyPolicy,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.loginNavy,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ForgotPasswordButton extends StatelessWidget {
  const _ForgotPasswordButton({
    required this.text,
    required this.textDirection,
    required this.onPressed,
  });

  final String text;
  final TextDirection textDirection;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: textDirection == TextDirection.ltr
          ? AppColors.loginNavy
          : AppColors.amberDark,
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    ),
    child: Text(
      text,
      textDirection: textDirection,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
    ),
  );
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.terracottaClay,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline, size: 18, color: AppColors.terracotta),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.terracotta,
            ),
          ),
        ),
      ],
    ),
  );
}

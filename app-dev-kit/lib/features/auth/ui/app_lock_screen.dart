// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../providers/app_lock_provider.dart';
import '../providers/auth_providers.dart';

class AppLockScreen extends ConsumerStatefulWidget {
  const AppLockScreen({super.key, this.setup = false, this.onUnlocked});

  final bool setup;
  final VoidCallback? onUnlocked;

  @override
  ConsumerState<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends ConsumerState<AppLockScreen> {
  String _pin = '';
  String _firstPin = '';
  bool _confirming = false;
  bool _error = false;
  bool _lockedAttempts = false;
  int _attempts = 0;

  Future<void> _handleDigit(String digit) async {
    if (_lockedAttempts || _pin.length >= 4) return;

    setState(() {
      _error = false;
      _pin += digit;
    });

    if (_pin.length != 4) return;

    final service = ref.read(appLockServiceProvider);
    if (widget.setup) {
      if (!_confirming) {
        setState(() {
          _firstPin = _pin;
          _pin = '';
          _confirming = true;
        });
        return;
      }

      if (_pin != _firstPin) {
        setState(() {
          _error = true;
          _pin = '';
          _confirming = false;
          _firstPin = '';
        });
        return;
      }

      await service.setPin(_pin);
      if (!mounted) return;
      widget.onUnlocked?.call();
      context.go('/home');
      return;
    }

    final valid = await service.verifyPin(_pin);
    if (!mounted) return;
    if (valid) {
      widget.onUnlocked?.call();
      return;
    }

    setState(() {
      _attempts += 1;
      _error = true;
      _pin = '';
    });

    if (_attempts >= 5) {
      setState(() => _lockedAttempts = true);
      await Future<void>.delayed(const Duration(seconds: 30));
      if (!mounted) return;
      setState(() {
        _lockedAttempts = false;
        _attempts = 0;
        _error = false;
      });
    }
  }

  Future<void> _unlockWithBiometric() async {
    final service = ref.read(appLockServiceProvider);
    final available = await service.isBiometricAvailable();
    if (!available) {
      setState(() => _error = true);
      return;
    }
    final authenticated = await service.authenticateBiometric();
    if (!mounted || !authenticated) return;
    widget.onUnlocked?.call();
  }

  Future<void> _forgotPin() async {
    widget.onUnlocked?.call();
    await ref.read(appLockServiceProvider).clearPin();
    await ref.read(authRepositoryProvider).signOut();
    if (!mounted) return;
    context.go('/login');
  }

  Future<void> _switchAccount() async {
    widget.onUnlocked?.call();
    await ref.read(authRepositoryProvider).signOut();
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.setup
        ? (_confirming ? 'پن دوبارہ درج کریں' : 'نیا 4 عددی پن بنائیں')
        : 'Enter your Pin to login';
    final subtitle = widget.setup
        ? (_confirming
              ? 'Confirmation PIN'
              : 'اپنے 4 عددی پن کو دوبارہ یاد رکھیں')
        : 'اپنا 4 عددی پن کوڈ درج کریں';

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 42,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.navyDeep,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_outline_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A1F2329),
                            blurRadius: 22,
                            offset: Offset(0, 10),
                            spreadRadius: -8,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!widget.setup) ...[
                            const CircleAvatar(
                              radius: 26,
                              backgroundColor: AppColors.navyMid,
                              child: Text(
                                'SA',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Syed Ahmed',
                              style: TextStyle(
                                color: AppColors.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              color: AppColors.inkMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(4, (index) {
                              final active = index < _pin.length;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                ),
                                width: active ? 16 : 12,
                                height: active ? 16 : 12,
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.terracotta
                                      : AppColors.surfaceSoft,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: active
                                        ? AppColors.terracotta
                                        : AppColors.inkMuted.withValues(
                                            alpha: 0.35,
                                          ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 22,
                            child: _error
                                ? Text(
                                    _lockedAttempts
                                        ? '5 غلط attempts — 30 seconds انتظار کریں'
                                        : (widget.setup
                                              ? 'PIN میل نہیں کھایا'
                                              : 'غلط PIN دوبارہ کوشش کریں'),
                                    textDirection: TextDirection.rtl,
                                    style: const TextStyle(
                                      color: AppColors.terracotta,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  )
                                : null,
                          ),
                          _PinKeypad(
                            onDigit: _handleDigit,
                            onBackspace: _pin.isEmpty
                                ? null
                                : () => setState(
                                    () => _pin = _pin.substring(
                                      0,
                                      _pin.length - 1,
                                    ),
                                  ),
                          ),
                          if (!widget.setup) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: OutlinedButton.icon(
                                onPressed: _unlockWithBiometric,
                                icon: const Icon(Icons.fingerprint_rounded),
                                label: const Text('Fingerprint / Face unlock'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.navyDeep,
                                  side: const BorderSide(
                                    color: AppColors.navyDeep,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 18,
                              children: [
                                TextButton(
                                  onPressed: _forgotPin,
                                  child: const Text('Forgot PIN?'),
                                ),
                                TextButton(
                                  onPressed: _switchAccount,
                                  child: const Text('Switch Account'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Sadaqat Material Suppliers',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        color: AppColors.inkMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinKeypad extends StatelessWidget {
  const _PinKeypad({required this.onDigit, required this.onBackspace});

  final ValueChanged<String> onDigit;
  final VoidCallback? onBackspace;

  @override
  Widget build(BuildContext context) {
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'back'];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: keys.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.7,
      ),
      itemBuilder: (context, index) {
        final key = keys[index];
        if (key.isEmpty) return const SizedBox.shrink();
        if (key == 'back') {
          return _KeyButton(
            onPressed: onBackspace,
            child: const Icon(Icons.backspace_outlined, size: 20),
          );
        }
        return _KeyButton(
          onPressed: onBackspace == null && key == '0'
              ? () => onDigit(key)
              : () => onDigit(key),
          child: Text(
            key,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        );
      },
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({required this.onPressed, required this.child});

  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.surfaceCard,
        foregroundColor: AppColors.ink,
        elevation: 1,
        shadowColor: const Color(0x1F1F2329),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: child,
    ),
  );
}

import 'dart:async';

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';

/// 01 Sign in — phone number + 6-digit one-time code. Numbers that belong to
/// another role (station / service staff) are refused after verification.
class SignInPage extends StatelessWidget {
  const SignInPage({super.key, required this.repository});
  final AuthRepository repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OtpSignInCubit(repository, allowedRoles: riderRoles),
    child: const _SignInView(),
  );
}

class _SignInView extends StatefulWidget {
  const _SignInView();
  @override
  State<_SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<_SignInView> {
  final _phone = TextEditingController();
  String _code = '';
  Timer? _resendTimer;
  int _resendIn = 0;
  var _otpKey = UniqueKey();

  @override
  void dispose() {
    _phone.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer(Duration d) {
    _resendTimer?.cancel();
    setState(() => _resendIn = d.inSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _resendIn = (_resendIn - 1).clamp(0, 999));
      if (_resendIn == 0) t.cancel();
    });
  }

  Future<void> _onState(BuildContext context, OtpSignInState s) async {
    if (s.step == OtpStep.enterCode && s.challenge != null && _resendTimer == null) {
      _startResendTimer(s.challenge!.resendAfter);
    }
    if (s.step == OtpStep.done && s.session != null) {
      await context.read<AuthCubit>().signedIn(s.session!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocConsumer<OtpSignInCubit, OtpSignInState>(
      listener: _onState,
      builder: (context, s) {
        final cubit = context.read<OtpSignInCubit>();
        final codeStep = s.step == OtpStep.enterCode || s.step == OtpStep.verifying || s.step == OtpStep.done;
        final phoneValid = OtpSignInCubit.validatePhone(_phone.text) == null;
        return Scaffold(
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FadeUp(
                          child: Row(
                            children: [
                              RiderBackButton(onTap: () => context.go(Routes.welcome)),
                              const Spacer(),
                              _HelpPill(onTap: () => _showHelp(context)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const SizedBox(height: 230, child: _BatteryIllustration()),
                        const SizedBox(height: 24),
                        FadeUp(
                          step: 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text.rich(
                                  const TextSpan(
                                    children: [
                                      TextSpan(text: 'Sign in to\n'),
                                      TextSpan(
                                        text: 'start riding.',
                                        style: TextStyle(fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ),
                                  style: TextStyle(
                                    fontSize: 34,
                                    height: 1.05,
                                    letterSpacing: -0.68,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w800,
                                    color: t.text,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Sign in with your phone number. We’ll send a one-time code.',
                                style: TextStyle(fontSize: 15, height: 1.5, color: t.mute),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        FadeUp(
                          step: 2,
                          child: _PhoneField(
                            controller: _phone,
                            enabled: !codeStep && !s.busy,
                            valid: phoneValid,
                            onChanged: (v) {
                              cubit.phoneChanged(v);
                              setState(() {});
                            },
                            onEdit: codeStep
                                ? () {
                                    _resendTimer?.cancel();
                                    _resendTimer = null;
                                    setState(() => _code = '');
                                    cubit.useAnotherNumber();
                                  }
                                : null,
                          ),
                        ),
                        if (codeStep) ...[
                          const SizedBox(height: 24),
                          FadeUp(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    const _Label('One-time code'),
                                    const Spacer(),
                                    if (_resendIn > 0)
                                      Text(
                                        'Resend in 0:${_resendIn.toString().padLeft(2, '0')}',
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: t.mute),
                                      )
                                    else
                                      Semantics(
                                        button: true,
                                        child: GestureDetector(
                                          onTap: () async {
                                            _resendTimer = null;
                                            setState(() {
                                              _code = '';
                                              _otpKey = UniqueKey();
                                            });
                                            await cubit.sendOtp();
                                          },
                                          child: Text(
                                            'Resend code',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: t.accText,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                BmsOtpField(
                                  key: _otpKey,
                                  length: s.challenge?.length ?? 6,
                                  error: s.error != null,
                                  onChanged: (v) => setState(() => _code = v),
                                  onCompleted: cubit.verify,
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (s.step == OtpStep.refused) ...[
                          const SizedBox(height: 20),
                          _RefusedBanner(
                            message: s.error ?? '',
                            onRetry: () {
                              _phone.clear();
                              _resendTimer?.cancel();
                              _resendTimer = null;
                              setState(() => _code = '');
                              cubit
                                ..useAnotherNumber()
                                ..phoneChanged('');
                            },
                          ),
                        ] else if (s.error != null) ...[
                          const SizedBox(height: 12),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              s.error!,
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: t.bad),
                            ),
                          ),
                        ],
                        const Spacer(),
                        const SizedBox(height: 24),
                        FadeUp(
                          step: 4,
                          child: codeStep
                              ? BmsButton(
                                  label: 'Verify & continue',
                                  trailingIcon: RiderIcons.arrowRight,
                                  height: 58,
                                  radius: 20,
                                  loading: s.step == OtpStep.verifying || s.step == OtpStep.done,
                                  onPressed: _code.length == (s.challenge?.length ?? 6)
                                      ? () => cubit.verify(_code)
                                      : null,
                                )
                              : BmsButton(
                                  label: 'Send code',
                                  trailingIcon: RiderIcons.arrowRight,
                                  height: 58,
                                  radius: 20,
                                  loading: s.step == OtpStep.sendingOtp,
                                  onPressed: s.step == OtpStep.refused || !phoneValid ? null : cubit.sendOtp,
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showHelp(BuildContext context) => showRiderSheet<void>(
    context,
    builder: (ctx) {
      final t = ctx.bms;
      const tips = [
        'Use the mobile number you registered with SnapGo.',
        'Codes arrive by SMS within a minute and work for 10 minutes.',
        'Station or service staff? Use the SnapGo Station or Service app instead.',
        'Still stuck? Any SnapGo station manager can help you on site.',
      ];
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Need help signing in?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: t.text),
            ),
            const SizedBox(height: 12),
            for (final tip in tips)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: BmsIcon(RiderIcons.check, size: 16, color: t.accText, strokeWidth: 2.4),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(tip, style: TextStyle(fontSize: 14, height: 1.4, color: t.text)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            BmsButton(label: 'Got it', height: 52, onPressed: () => Navigator.of(ctx).pop()),
          ],
        ),
      );
    },
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.72, color: context.bms.mute),
  );
}

class _HelpPill extends StatelessWidget {
  const _HelpPill({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox(
      height: 44,
      child: BmsTap(
        onTap: onTap,
        radius: 14,
        color: t.surf,
        border: Border.all(color: t.line),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        semanticLabel: 'Need help?',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BmsIcon(RiderIcons.headsetSmall, size: 16, color: t.accText),
            const SizedBox(width: 6),
            Text(
              'Need help?',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.text),
            ),
          ],
        ),
      ),
    );
  }
}

/// "+91 | 98470 12345 ✓" phone field.
class _PhoneField extends StatelessWidget {
  const _PhoneField({
    required this.controller,
    required this.enabled,
    required this.valid,
    required this.onChanged,
    this.onEdit,
  });

  final TextEditingController controller;
  final bool enabled;
  final bool valid;
  final ValueChanged<String> onChanged;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Label('Phone number'),
        const SizedBox(height: 8),
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: t.surf,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: t.line),
          ),
          child: Row(
            children: [
              Text(
                '+91',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: t.text),
              ),
              const SizedBox(width: 12),
              Container(width: 1, height: 22, color: t.line),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  enabled: enabled,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                    _PhoneFormatter(),
                  ],
                  onChanged: onChanged,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.64, color: t.text),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    hintText: '98470 12345',
                    hintStyle: TextStyle(fontSize: 16, color: t.mute),
                    semanticCounterText: '',
                  ),
                ),
              ),
              if (onEdit != null)
                Semantics(
                  button: true,
                  label: 'Change number',
                  child: GestureDetector(
                    onTap: onEdit,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: BmsIcon(RiderIcons.pencil, size: 18, color: t.mute),
                    ),
                  ),
                )
              else if (valid)
                BmsIcon(RiderIcons.check, size: 20, color: t.accText, strokeWidth: 2.2),
            ],
          ),
        ),
      ],
    );
  }
}

/// Groups 10 digits as "98470 12345".
class _PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final d = newValue.text.replaceAll(RegExp(r'\D'), '');
    final text = d.length > 5 ? '${d.substring(0, 5)} ${d.substring(5)}' : d;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _RefusedBanner extends StatelessWidget {
  const _RefusedBanner({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: t.badBg, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: t.bad, borderRadius: BorderRadius.circular(10)),
                  alignment: Alignment.center,
                  child: const BmsIcon(RiderIcons.lock, size: 16, color: RiderColors.white, strokeWidth: 2.6),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This app is for SnapGo riders',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.bad),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '$message Sign in with your rider number, or use the SnapGo app for your role.',
              style: TextStyle(fontSize: 13, height: 1.4, color: t.mute),
            ),
            const SizedBox(height: 12),
            BmsButton.secondary(label: 'Use another number', height: 46, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}

/// Floating battery with expanding halos and pulsing cells.
class _BatteryIllustration extends StatelessWidget {
  const _BatteryIllustration();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    return ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        children: [
          _Halo(color: t.acc, delay: 0),
          _Halo(color: t.acc, delay: 0.5),
          LoopAnimation(
            duration: const Duration(milliseconds: 2500),
            reverse: true,
            curve: Curves.easeInOut,
            builder: (_, v, child) => Transform.translate(
              offset: Offset(0, -8 * v),
              child: Transform.rotate(angle: -0.035 * v, child: child),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 116,
                  height: 188,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: t.surf,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: t.line),
                    boxShadow: [BoxShadow(color: r.glow, offset: const Offset(0, 30), blurRadius: 60)],
                  ),
                  child: LoopAnimation(
                    duration: const Duration(milliseconds: 1600),
                    still: 1,
                    builder: (_, v, _) => Column(
                      verticalDirection: VerticalDirection.up,
                      children: [
                        for (var i = 0; i < 5; i++) ...[
                          if (i > 0) const SizedBox(height: 7),
                          Expanded(
                            child: Opacity(
                              opacity: 0.25 + 0.75 * (1 - ((v - i * 0.125) % 1 - 0.5).abs() * 2).clamp(0.0, 1.0),
                              child: Container(
                                decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(7)),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: -9,
                  left: 38,
                  child: Container(
                    width: 40,
                    height: 10,
                    decoration: BoxDecoration(
                      color: t.surf2,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.color, required this.delay});
  final Color color;
  final double delay;

  @override
  Widget build(BuildContext context) => LoopAnimation(
    duration: const Duration(milliseconds: 2600),
    still: 1,
    builder: (_, v, _) {
      final p = (v + delay) % 1;
      return Opacity(
        opacity: reduceMotion(context) ? 0 : 0.6 * (1 - p),
        child: Transform.scale(
          scale: 0.8 + 0.8 * p,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color),
            ),
          ),
        ),
      );
    },
  );
}

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/widgets/widgets.dart';

/// 00 Sign in. One sign-in for both roles; the account decides the landing
/// screen (Service Manager → Home, Service Engineer → My jobs).
class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OtpSignInCubit(di<AuthRepository>(), allowedRoles: serviceRoles),
    child: BlocListener<OtpSignInCubit, OtpSignInState>(
      listenWhen: (a, b) => a.step != b.step && b.step == OtpStep.done,
      listener: (_, s) => di<AuthCubit>().signedIn(s.session!),
      child: const _SignInView(),
    ),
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

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _submit(OtpSignInCubit c, OtpSignInState s) {
    if (s.challenge == null || s.step == OtpStep.enterPhone) {
      c.sendOtp();
    } else if (_code.length == s.challenge!.length) {
      c.verify(_code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<OtpSignInCubit, OtpSignInState>(
      builder: (context, s) {
        final c = context.read<OtpSignInCubit>();
        final codeStep = s.challenge != null && s.step != OtpStep.enterPhone;
        return Scaffold(
          backgroundColor: t.bg,
          body: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 360,
                child: IgnorePointer(child: CustomPaint(painter: _DotGrid(t.mute.withValues(alpha: 0.16)))),
              ),
              Positioned(
                left: -60,
                top: -80,
                child: IgnorePointer(
                  child: Container(
                    width: 320,
                    height: 320,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [t.glow, t.glow.withValues(alpha: 0)]),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -120,
                bottom: 120,
                child: IgnorePointer(
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFC8F560).withValues(alpha: 0.22),
                          const Color(0xFFC8F560).withValues(alpha: 0.08),
                          const Color(0xFFC8F560).withValues(alpha: 0),
                        ],
                        stops: const [0, 0.6, 1],
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 56, 24, 32),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight - 80),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _Brand(),
                            const SizedBox(height: 28),
                            if (s.step == OtpStep.refused)
                              _Refused(message: s.error ?? '', onRetry: c.useAnotherNumber)
                            else ...[
                              _PhoneField(controller: _phone, enabled: !codeStep, onChanged: c.phoneChanged),
                              if (codeStep) ...[
                                const SizedBox(height: 14),
                                _CodeField(
                                  state: s,
                                  onChanged: (v) => setState(() => _code = v),
                                  onCompleted: (v) {
                                    _code = v;
                                    c.verify(v);
                                  },
                                  onChangeNumber: () {
                                    setState(() => _code = '');
                                    c.useAnotherNumber();
                                  },
                                ),
                              ],
                              if (s.error != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  s.error!,
                                  style: SvcText.s(13, color: t.bad, weight: FontWeight.w600),
                                ),
                              ],
                            ],
                            const Spacer(),
                            const SizedBox(height: 28),
                            if (s.step != OtpStep.refused)
                              BmsButton(
                                label: codeStep ? 'Sign in' : 'Send code',
                                trailingIcon: SvcIcons.arrowRight,
                                loading: s.busy,
                                height: 56,
                                radius: 18,
                                onPressed: () => _submit(c, s),
                              ),
                            const SizedBox(height: 14),
                            Text(
                              'Managers land on Home, engineers on My jobs.\nYour account decides which.',
                              textAlign: TextAlign.center,
                              style: SvcText.s(12, color: t.mute, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFDDFF8A), Color(0xFFB4E640)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8CBE1E).withValues(alpha: 0.5),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                    spreadRadius: -10,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: CustomPaint(size: const Size.square(22), painter: _FilledBolt(const Color(0xFF0A0C0F))),
            ),
            const SizedBox(width: 10),
            Text.rich(
              TextSpan(
                text: 'ICE ',
                style: SvcText.s(18, color: t.text, weight: FontWeight.w800),
                children: [
                  TextSpan(
                    text: 'Service',
                    style: TextStyle(color: t.accText),
                  ),
                ],
              ),
            ),
            const Spacer(),
            const _PackIllustration(),
          ],
        ),
        const SizedBox(height: 22),
        Semantics(
          header: true,
          child: Text('Keep every bay\nswapping.', style: SvcText.h1(40, t.text).copyWith(height: 1.02)),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 3,
                decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text('Sign in with your work phone number.', style: SvcText.s(15, color: t.mute)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Four battery-pack bars (100/80/55/30%) in a pill, top-right of the lockup.
class _PackIllustration extends StatelessWidget {
  const _PackIllustration();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    const levels = [
      (1.0, Color(0xFFC8F560)),
      (0.8, Color(0xFFC8F560)),
      (0.55, Color(0xFFC8F560)),
      (0.3, Color(0xFFFFB547)),
    ];
    return ExcludeSemantics(
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: t.surf,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: t.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < levels.length; i++) ...[
              if (i > 0) const SizedBox(width: 5),
              Container(
                width: 10,
                height: 24,
                decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(4)),
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: levels[i].$1,
                  widthFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: levels[i].$2, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DotGrid extends CustomPainter {
  _DotGrid(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [color, color.withValues(alpha: 0)],
    ).createShader(Offset.zero & size);
    final paint = Paint()..shader = shader;
    for (double y = 9; y < size.height; y += 18) {
      for (double x = 9; x < size.width; x += 18) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGrid old) => old.color != color;
}

/// `I.bolt` drawn filled (sign-in logo).
class _FilledBolt extends CustomPainter {
  _FilledBolt(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final p = Path()
      ..moveTo(13 * s, 2 * s)
      ..lineTo(4 * s, 14 * s)
      ..lineTo(11 * s, 14 * s)
      ..lineTo(10 * s, 22 * s)
      ..lineTo(19 * s, 10 * s)
      ..lineTo(12 * s, 10 * s)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_FilledBolt old) => old.color != color;
}

class _PhoneField extends StatelessWidget {
  const _PhoneField({required this.controller, required this.enabled, required this.onChanged});
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = BorderRadius.circular(16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Work phone number',
          style: SvcText.s(13, color: t.mute, weight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('sign-in-phone'),
          controller: controller,
          enabled: enabled,
          onChanged: onChanged,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]'))],
          style: SvcText.s(16, color: t.text),
          cursorColor: t.accText,
          decoration: InputDecoration(
            hintText: '+91 98470 00000',
            hintStyle: SvcText.s(16, color: t.mute),
            filled: true,
            fillColor: t.surf,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
            border: OutlineInputBorder(
              borderRadius: r,
              borderSide: BorderSide(color: t.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: r,
              borderSide: BorderSide(color: t.line),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: r,
              borderSide: BorderSide(color: t.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: r,
              borderSide: BorderSide(color: t.accText, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _CodeField extends StatelessWidget {
  const _CodeField({
    required this.state,
    required this.onChanged,
    required this.onCompleted,
    required this.onChangeNumber,
  });

  final OtpSignInState state;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onCompleted;
  final VoidCallback onChangeNumber;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final ch = state.challenge!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${ch.length}-digit code sent to your phone',
          style: SvcText.s(13, color: t.mute, weight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        BmsOtpField(
          key: const Key('sign-in-otp'),
          length: ch.length,
          error: state.error != null,
          onChanged: onChanged,
          onCompleted: onCompleted,
        ),
        if (ch.demoCode != null) ...[
          const SizedBox(height: 8),
          Text('Demo code ${ch.demoCode} · mock mode', style: SvcText.s(12, color: t.mute)),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                'Didn’t get it? Resend in 0:${ch.resendAfter.inSeconds.toString().padLeft(2, '0')}',
                style: SvcText.s(13, color: t.mute),
              ),
            ),
            SvcSoftButton(
              label: 'Change number',
              onPressed: onChangeNumber,
              fontSize: 13,
              color: t.accText,
              background: Colors.transparent,
            ),
          ],
        ),
      ],
    );
  }
}

class _Refused extends StatelessWidget {
  const _Refused({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SvcStatusStrip(
        title: message,
        subtitle: 'BMS Service is for Service Managers and Service Engineers.',
        icon: BmsIcons.alert,
        tone: BmsTone.bad,
      ),
      const SizedBox(height: 14),
      BmsButton.secondary(label: 'Use another number', height: 48, radius: 14, onPressed: onRetry),
    ],
  );
}

import 'dart:async';

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_type.dart';
import '../widgets/otp_boxes.dart';

/// 02 Verify OTP — 4-digit code, role gate (Station Managers only).
class VerifyOtpPage extends StatefulWidget {
  const VerifyOtpPage({super.key});

  @override
  State<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage> {
  final _boxes = GlobalKey<OtpBoxesState>();

  void _back(BuildContext context) {
    context.read<OtpSignInCubit>().useAnotherNumber();
    context.go(Routes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocConsumer<OtpSignInCubit, OtpSignInState>(
      listenWhen: (a, b) => a.step != b.step,
      listener: (context, s) {
        if (s.step == OtpStep.enterCode && s.error != null) _boxes.currentState?.clear();
        if (s.step == OtpStep.enterPhone) context.go(Routes.signIn);
      },
      builder: (context, s) {
        final cubit = context.read<OtpSignInCubit>();
        final phone = SmFormat.phone(s.challenge?.phone ?? s.phone);
        return Scaffold(
          backgroundColor: t.bg,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight - 44),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 22,
                      children: [
                        FadeUp(
                          child: Row(
                            children: [
                              SmBackButton(label: 'Back to sign in', onPressed: () => _back(context)),
                              const Spacer(),
                              Text(
                                'Step 2 of 2',
                                style: BmsType.bodySm.copyWith(color: t.mute, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        const FadeUp(index: 1, child: _Illustration()),
                        FadeUp(
                          index: 2,
                          child: Column(
                            spacing: 6,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  'Enter your code',
                                  style: SmType.page.copyWith(color: t.text),
                                ),
                              ),
                              Text('Sent to $phone', style: BmsType.bodySm.copyWith(color: t.mute)),
                            ],
                          ),
                        ),
                        FadeUp(
                          index: 3,
                          child: Column(
                            spacing: 10,
                            children: [
                              OtpBoxes(
                                key: _boxes,
                                length: s.challenge?.length ?? 4,
                                error: s.error != null && s.step == OtpStep.enterCode,
                                enabled: s.step == OtpStep.enterCode || s.step == OtpStep.verifying,
                                onCompleted: (code) => unawaited(cubit.verify(code)),
                              ),
                              if (s.step == OtpStep.verifying)
                                Text('Checking…', style: BmsType.caption.copyWith(color: t.mute))
                              else if (s.step == OtpStep.enterCode && s.error != null)
                                Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    s.error!,
                                    textAlign: TextAlign.center,
                                    style: BmsType.caption.copyWith(color: t.bad),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        FadeUp(index: 5, child: _ResultArea(state: s)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return ExcludeSemantics(
      child: SizedBox(
        height: 180,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [t.glow, t.glow.withValues(alpha: 0)]),
              ),
            ),
            Container(
              width: 104,
              height: 150,
              decoration: BoxDecoration(
                color: t.surf,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: t.line),
                boxShadow: const [BoxShadow(color: Color(0x1A0A0C0F), offset: Offset(0, 20), blurRadius: 40)],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 10,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(16)),
                    child: BmsIcon(BmsIcons.msg, size: 26, color: t.onAcc),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      for (var i = 0; i < 4; i++)
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(color: t.accText, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultArea extends StatelessWidget {
  const _ResultArea({required this.state});
  final OtpSignInState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<OtpSignInCubit>();
    switch (state.step) {
      case OtpStep.refused:
        return Column(
          spacing: 12,
          children: [
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: t.badBg, borderRadius: BorderRadius.circular(18)),
                child: Row(
                  spacing: 12,
                  children: [
                    SmIconTile(
                      icon: BmsIcons.lock,
                      size: 40,
                      radius: 12,
                      iconSize: 20,
                      background: t.surf,
                      foreground: t.bad,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            'This app is for Station Managers only',
                            style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            state.error ?? 'This number can’t sign in here.',
                            style: BmsType.meta.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SmSecondaryButton(
              label: 'Use another number',
              onPressed: () {
                cubit.useAnotherNumber();
                context.go(Routes.signIn);
              },
            ),
          ],
        );
      case OtpStep.done:
        final session = state.session!;
        final user = session.user;
        return Column(
          spacing: 12,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: t.surf,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.line),
              ),
              child: Row(
                spacing: 12,
                children: [
                  const SmIconTile(icon: BmsIcons.shield, tone: BmsTone.ok, size: 36, radius: 12, iconSize: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          '${user.role.label} · ${user.name}',
                          style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                        ),
                        if (user.organisation != null)
                          Text(
                            user.organisation!,
                            style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SmPrimaryButton(
              label: 'Continue',
              trailingIcon: SmIcons.arrowRight,
              height: 56,
              radius: 18,
              onPressed: () => unawaited(context.read<AuthCubit>().signedIn(session)),
            ),
          ],
        );
      case OtpStep.enterPhone || OtpStep.sendingOtp || OtpStep.enterCode || OtpStep.verifying:
        return const SizedBox.shrink();
    }
  }
}

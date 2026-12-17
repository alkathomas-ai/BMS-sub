import 'dart:async';

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_type.dart';
import '../widgets/sign_in_hero.dart';

/// 01 Sign in — phone number, "Send OTP".
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  late final TextEditingController _phone = TextEditingController(text: context.read<OtpSignInCubit>().state.phone);

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocConsumer<OtpSignInCubit, OtpSignInState>(
      listenWhen: (a, b) => a.step != b.step && b.step == OtpStep.enterCode,
      listener: (context, s) => context.go(Routes.verify),
      builder: (context, s) {
        final cubit = context.read<OtpSignInCubit>();
        return Scaffold(
          backgroundColor: t.bg,
          resizeToAvoidBottomInset: true,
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
                        const FadeUp(child: SignInHero()),
                        const FadeUp(index: 1, child: _Brand()),
                        const FadeUp(index: 2, child: _FeatureTiles()),
                        FadeUp(
                          index: 3,
                          child: _PhoneField(
                            controller: _phone,
                            error: s.error,
                            onChanged: cubit.phoneChanged,
                            onSubmitted: () => unawaited(cubit.sendOtp()),
                          ),
                        ),
                        const Spacer(),
                        FadeUp(
                          index: 4,
                          child: Column(
                            spacing: 12,
                            children: [
                              SmPrimaryButton(
                                label: 'Send OTP',
                                icon: BmsIcons.msg,
                                height: 56,
                                radius: 18,
                                loading: s.step == OtpStep.sendingOtp,
                                onPressed: s.busy ? null : () => unawaited(cubit.sendOtp()),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: 6,
                                children: [
                                  BmsIcon(BmsIcons.shield, size: 14, color: t.mute, strokeWidth: 1.9),
                                  Flexible(
                                    child: Text(
                                      'Only Station Managers can sign in',
                                      style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ],
                              ),
                            ],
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
      spacing: 8,
      children: [
        Row(
          spacing: 8,
          children: [
            BmsIcon(BmsIcons.cabinet, size: 14, color: t.accText, strokeWidth: 2.2),
            Text('ICE STATION MANAGER', style: BmsType.overline.copyWith(color: t.accText)),
          ],
        ),
        Semantics(
          header: true,
          child: Text(
            'Run your stations, bay by bay.',
            style: SmType.page.copyWith(color: t.text, fontSize: 30, height: 1.1),
          ),
        ),
      ],
    );
  }
}

class _FeatureTiles extends StatelessWidget {
  const _FeatureTiles();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget tile(String label, String icon, BmsTone tone) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: t.surf,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: t.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            SmIconTile(icon: icon, tone: tone, size: 32, radius: 10, iconSize: 17, stroke: 2),
            Text(
              label,
              style: BmsType.caption.copyWith(color: t.text, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
    return Row(
      spacing: 8,
      children: [
        tile('Live bays', BmsIcons.battery, BmsTone.ok),
        tile('Alerts', BmsIcons.bell, BmsTone.bad),
        tile('Inventory', BmsIcons.box, BmsTone.info),
      ],
    );
  }
}

class _PhoneField extends StatelessWidget {
  const _PhoneField({required this.controller, required this.onChanged, required this.onSubmitted, this.error});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        TextField(
          key: const Key('phone-input'),
          controller: controller,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.send,
          autofillHints: const [AutofillHints.telephoneNumber],
          onChanged: onChanged,
          onSubmitted: (_) => onSubmitted(),
          cursorColor: t.accText,
          style: BmsType.body.copyWith(color: t.text, fontSize: 16),
          decoration: InputDecoration(
            labelText: 'Phone number or customer ID',
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelStyle: BmsType.body.copyWith(color: t.mute, fontSize: 16),
            contentPadding: const EdgeInsets.fromLTRB(0, 18, 16, 18),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 16, right: 12),
              child: BmsIcon(BmsIcons.phone, size: 20, color: t.mute, strokeWidth: 1.9),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 48),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: error == null ? t.line : t.bad),
            ),
          ),
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(error!, style: BmsType.caption.copyWith(color: t.bad)),
          ),
      ],
    );
  }
}

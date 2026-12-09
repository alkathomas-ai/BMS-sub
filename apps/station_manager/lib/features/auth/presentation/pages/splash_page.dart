import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

/// Shown while the stored session is restored.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Scaffold(
      backgroundColor: t.bg,
      body: Center(
        child: Semantics(
          label: 'Loading ICE Station Manager',
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(22)),
            child: BmsIcon(BmsIcons.cabinet, size: 30, color: t.onAcc, strokeWidth: 2),
          ),
        ),
      ),
    );
  }
}

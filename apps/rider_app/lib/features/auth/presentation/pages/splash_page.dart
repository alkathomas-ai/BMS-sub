import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/scooter_art.dart';

/// Shown only while the stored session is being restored.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.bms.bg,
    body: Center(
      child: Semantics(label: 'Loading SnapGo', child: const SnapGoLogo(size: 64)),
    ),
  );
}

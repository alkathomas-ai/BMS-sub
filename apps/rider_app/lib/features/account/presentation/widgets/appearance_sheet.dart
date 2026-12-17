import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';

/// 11b Appearance sheet: Dark / Light / System, applied immediately.
Future<void> showAppearanceSheet(BuildContext context) {
  final cubit = context.read<AppearanceCubit>();
  return showRiderSheet<void>(
    context,
    scrollable: false,
    builder: (_) => BlocProvider.value(value: cubit, child: const AppearanceSheet()),
  );
}

class AppearanceSheet extends StatelessWidget {
  const AppearanceSheet({super.key});

  static const _options = [
    (ThemeMode.dark, 'Dark', Color(0xFF0E1013), Color(0xFF0E1013), 0.0, Color(0xFF2A2F37)),
    (ThemeMode.light, 'Light', Color(0xFFF3F5F6), Color(0xFFF3F5F6), 0.0, Color(0xFFC9CED3)),
    (ThemeMode.system, 'System', Color(0xFFF3F5F6), Color(0xFF0E1013), 0.5, Color(0xFF7A828C)),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final mode = context.watch<AppearanceCubit>().state;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Appearance',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: t.text),
                    ),
                    const SizedBox(height: 4),
                    Text('Choose how SnapGo looks on this phone.', style: TextStyle(fontSize: 13, color: t.mute)),
                  ],
                ),
              ),
              RiderSquareButton(
                icon: RiderIcons.close,
                label: 'Close',
                size: 36,
                radius: 12,
                iconSize: 16,
                bordered: false,
                background: t.surf2,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Semantics(
            label: 'Theme',
            container: true,
            child: Row(
              children: [
                for (var i = 0; i < _options.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: _option(context, _options[i], selected: _options[i].$1 == mode)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              BmsIcon(RiderIcons.info, size: 14, color: t.mute),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'System follows your phone’s dark mode setting.',
                  style: TextStyle(fontSize: 12, color: t.mute),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          BmsButton(label: 'Done', height: 54, radius: 18, onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }

  Widget _option(
    BuildContext context,
    (ThemeMode, String, Color, Color, double, Color) o, {
    required bool selected,
  }) {
    final t = context.bms;
    final (mode, label, left, right, split, bezel) = o;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: '$label theme',
      excludeSemantics: true,
      child: BmsPressable(
        key: ValueKey(mode),
        onTap: () => context.read<AppearanceCubit>().set(mode),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
          decoration: BoxDecoration(
            color: t.surf,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? t.accText : t.line, width: 1.5),
          ),
          child: Column(
            children: [
              _Thumb(left: left, right: right, split: split, bezel: bezel),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Radio(selected: selected),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.left, required this.right, required this.split, required this.bezel});
  final Color left;
  final Color right;
  final double split;
  final Color bezel;

  @override
  Widget build(BuildContext context) {
    const grey = Color(0x40808080);
    return Container(
      width: 74,
      height: 120,
      decoration: BoxDecoration(
        color: left,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: bezel, width: 3),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (split > 0)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 68 * split,
              child: ColoredBox(color: right),
            ),
          Positioned(
            left: 8,
            top: 12,
            right: 8,
            child: Container(
              height: 34,
              decoration: BoxDecoration(color: grey, borderRadius: BorderRadius.circular(8)),
            ),
          ),
          Positioned(
            left: 8,
            top: 52,
            child: Container(
              width: 30,
              height: 18,
              decoration: BoxDecoration(color: RiderColors.lime, borderRadius: BorderRadius.circular(6)),
            ),
          ),
          Positioned(
            left: 8,
            top: 76,
            right: 20,
            child: Container(
              height: 10,
              decoration: BoxDecoration(color: grey, borderRadius: BorderRadius.circular(5)),
            ),
          ),
          Positioned(
            left: 8,
            right: 8,
            bottom: 8,
            child: Container(
              height: 14,
              decoration: BoxDecoration(color: const Color(0x4D808080), borderRadius: BorderRadius.circular(7)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final dot = Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? t.acc : Colors.transparent,
        border: Border.all(color: selected ? t.acc : t.mute, width: 2),
      ),
      alignment: Alignment.center,
      child: selected
          ? Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(color: RiderColors.ink, shape: BoxShape.circle),
            )
          : null,
    );
    if (!selected) return dot;
    return SizedBox.square(
      dimension: 18,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          PulseHalo(
            size: 18,
            color: RiderColors.lime.withValues(alpha: 0.4),
            duration: const Duration(milliseconds: 1800),
            from: 1,
            to: 2.2,
          ),
          dot,
        ],
      ),
    );
  }
}

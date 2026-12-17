import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'bms_button.dart';
import 'bms_icon.dart';
import 'bms_icons.dart';
import 'bms_tap.dart';

/// "Dark" / "Light" / "System".
String bmsAppearanceLabel(ThemeMode mode) => switch (mode) {
  ThemeMode.dark => 'Dark',
  ThemeMode.light => 'Light',
  ThemeMode.system => 'System',
};

const _moon = 'M12 3a9 9 0 1 0 9 9 7 7 0 0 1-9-9z';
const _info = 'M12 11v5M12 8v.5M3 12a9 9 0 1 0 18 0a9 9 0 1 0-18 0';

/// Opens [builder] (normally a [BmsAppearanceSheet] rebuilt from the app's
/// appearance state) as a bottom sheet above the tab bar.
Future<void> showBmsAppearanceSheet(BuildContext context, {required WidgetBuilder builder}) {
  final t = context.bms;
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    // The surface is painted inside the sheet (not fixed at open time), so it
    // follows the theme live when the user switches Light / Dark here.
    backgroundColor: Colors.transparent,
    barrierColor: t.scrim,
    builder: (ctx) => _LiveSurface(child: builder(ctx)),
  );
}

class _LiveSurface extends StatelessWidget {
  const _LiveSurface({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: BmsMotion.fast,
    decoration: BoxDecoration(
      color: context.bms.surf,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
    ),
    child: child,
  );
}

/// Account row: moon icon, "Appearance", the current mode and a chevron.
/// Opens the appearance sheet (same pattern as the Rider app).
class BmsAppearanceRow extends StatelessWidget {
  const BmsAppearanceRow({super.key, required this.mode, required this.onTap});
  final ThemeMode mode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsTap(
      onTap: onTap,
      radius: 18,
      color: t.surf,
      border: Border.all(color: t.line),
      semanticLabel: 'Appearance, ${bmsAppearanceLabel(mode)}',
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: SizedBox(
        height: 60,
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(11)),
              child: BmsIcon(_moon, size: 18, color: t.text, strokeWidth: 1.9),
            ),
            Expanded(
              child: Text(
                'Appearance',
                style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              bmsAppearanceLabel(mode),
              style: BmsType.meta.copyWith(color: t.mute, fontWeight: FontWeight.w600),
            ),
            BmsIcon(BmsIcons.chevron, size: 16, color: t.mute, strokeWidth: 2.2),
          ],
        ),
      ),
    );
  }
}

/// Appearance sheet content (Rider 11b): title, three phone previews with
/// radios (Dark / Light / System, applied immediately), a note and Done.
class BmsAppearanceSheet extends StatelessWidget {
  const BmsAppearanceSheet({
    super.key,
    required this.mode,
    required this.onChanged,
    this.appName = 'the app',
  });

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  /// Used in "Choose how [appName] looks on this phone."
  final String appName;

  static const _options = [
    (ThemeMode.dark, Color(0xFF0E1013), Color(0xFF0E1013), 0.0, Color(0xFF2A2F37)),
    (ThemeMode.light, Color(0xFFF3F5F6), Color(0xFFF3F5F6), 0.0, Color(0xFFC9CED3)),
    (ThemeMode.system, Color(0xFFF3F5F6), Color(0xFF0E1013), 0.5, Color(0xFF7A828C)),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(3)),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Appearance',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: t.text),
                      ),
                    ),
                    Text(
                      'Choose how $appName looks on this phone.',
                      style: TextStyle(fontSize: 13, color: t.mute),
                    ),
                  ],
                ),
              ),
              BmsTap(
                onTap: () => Navigator.of(context).pop(),
                radius: 12,
                color: t.surf2,
                semanticLabel: 'Close',
                child: SizedBox.square(
                  dimension: 36,
                  child: Center(child: BmsIcon(BmsIcons.close, size: 16, color: t.text, strokeWidth: 2.2)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Semantics(
            label: 'Theme',
            container: true,
            child: Row(
              spacing: 10,
              children: [
                for (final o in _options)
                  Expanded(
                    child: _Option(
                      mode: o.$1,
                      left: o.$2,
                      right: o.$3,
                      split: o.$4,
                      bezel: o.$5,
                      selected: o.$1 == mode,
                      onTap: () => onChanged(o.$1),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            spacing: 6,
            children: [
              BmsIcon(_info, size: 14, color: t.mute),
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
}

class _Option extends StatelessWidget {
  const _Option({
    required this.mode,
    required this.left,
    required this.right,
    required this.split,
    required this.bezel,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final Color left;
  final Color right;
  final double split;
  final Color bezel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final label = bmsAppearanceLabel(mode);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: '$label theme',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: BmsMotion.fast,
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
          decoration: BoxDecoration(
            color: t.surf,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? t.accText : t.line, width: 1.5),
          ),
          child: Column(
            spacing: 10,
            children: [
              _Thumb(left: left, right: right, split: split, bezel: bezel),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  _Radio(selected: selected),
                  Text(
                    label,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.text),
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

/// A tiny phone: screen colour(s), a card, a lime button, a line, a nav bar.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.left, required this.right, required this.split, required this.bezel});
  final Color left;
  final Color right;
  final double split;
  final Color bezel;

  static const _grey = Color(0x40808080);
  static const _lime = Color(0xFFC8F560);

  @override
  Widget build(BuildContext context) => Container(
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
            decoration: BoxDecoration(color: _grey, borderRadius: BorderRadius.circular(8)),
          ),
        ),
        Positioned(
          left: 8,
          top: 52,
          child: Container(
            width: 30,
            height: 18,
            decoration: BoxDecoration(color: _lime, borderRadius: BorderRadius.circular(6)),
          ),
        ),
        Positioned(
          left: 8,
          top: 76,
          right: 20,
          child: Container(
            height: 10,
            decoration: BoxDecoration(color: _grey, borderRadius: BorderRadius.circular(5)),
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

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return AnimatedContainer(
      duration: BmsMotion.fast,
      width: 18,
      height: 18,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? t.acc : Colors.transparent,
        border: Border.all(color: selected ? t.acc : t.mute, width: 2),
      ),
      child: selected
          ? Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: t.onAcc, shape: BoxShape.circle),
            )
          : null,
    );
  }
}

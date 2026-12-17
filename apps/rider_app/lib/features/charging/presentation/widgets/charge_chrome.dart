import 'dart:ui' as ui;

import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import 'charge_flow_scope.dart';

/// The artifact's `soft` fill (fact tiles, summary lines): between `surf`
/// and `surf2`.
Color chargeSoft(BuildContext context) {
  final t = context.bms;
  return Color.lerp(t.surf, t.surf2, 0.45)!;
}

/// Layout of the step screens 13c → 13i: header ("Charge at Kaloor Hub",
/// "Step 2 of 5"), the 5-segment progress, title block, content and the
/// bottom actions.
class ChargeStepPage extends StatelessWidget {
  const ChargeStepPage({
    super.key,
    required this.header,
    required this.body,
    this.title,
    this.subtitle,
    this.step,
    this.bottom,
    this.fill,
    this.gap = 14,
    this.showBack = true,
  });

  final String header;

  /// 1–5; null hides "Step n of 5" and the progress bar (13h, 13i).
  final int? step;
  final String? title;
  final String? subtitle;
  final List<Widget> body;
  final Widget? bottom;

  /// Index into [body] of the widget that takes the free height.
  final int? fill;
  final double gap;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    var i = 0;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 34),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FadeUp(
                      child: ChargeStepHeader(header: header, step: step, showBack: showBack),
                    ),
                    if (step != null) ...[
                      SizedBox(height: gap),
                      FadeUp(
                        step: ++i,
                        child: ChargeProgress(step: step!),
                      ),
                    ],
                    if (title != null) ...[
                      SizedBox(height: gap),
                      FadeUp(
                        step: ++i,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                title!,
                                style: TextStyle(
                                  fontSize: 26,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.52,
                                  color: t.text,
                                ),
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 4),
                              RichCopy(subtitle!, style: TextStyle(fontSize: 14, height: 1.45, color: t.mute)),
                            ],
                          ],
                        ),
                      ),
                    ],
                    for (var b = 0; b < body.length; b++) ...[
                      SizedBox(height: gap),
                      if (b == fill)
                        Expanded(
                          child: FadeUp(step: ++i, child: body[b]),
                        )
                      else
                        FadeUp(step: ++i, child: body[b]),
                    ],
                    if (bottom != null) ...[
                      if (fill == null) const Spacer(),
                      SizedBox(height: gap),
                      FadeUp(step: ++i, child: bottom!),
                    ],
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

/// Back · centred title · "Step n of 5" (44 high).
class ChargeStepHeader extends StatelessWidget {
  const ChargeStepHeader({super.key, required this.header, this.step, this.showBack = true});
  final String header;
  final int? step;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          if (showBack) RiderBackButton(onTap: () => ChargeFlowScope.back(context)) else const SizedBox(width: 44),
          Expanded(
            child: Text(
              header,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: t.text),
            ),
          ),
          SizedBox(
            width: 52,
            child: step == null
                ? null
                : Text(
                    'Step $step of 5',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.mute),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Five 5-high segments, the first [step] in lime.
class ChargeProgress extends StatelessWidget {
  const ChargeProgress({super.key, required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: 'Step $step of 5',
      child: Row(
        spacing: 5,
        children: [
          for (var i = 0; i < 5; i++)
            Expanded(
              child: AnimatedContainer(
                duration: BmsMotion.medium,
                height: 5,
                decoration: BoxDecoration(
                  color: i < step ? t.acc : t.surf2,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Primary charge CTA (56 high, radius 18, lime).
class ChargeButton extends StatelessWidget {
  const ChargeButton({super.key, required this.label, this.icon, this.onPressed, this.loading = false});
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) =>
      BmsButton(label: label, icon: icon, onPressed: onPressed, loading: loading, height: 56, radius: 18);
}

/// Outlined secondary action on `surf` ([height] 48 / radius 16 by default).
class ChargeGhostButton extends StatelessWidget {
  const ChargeGhostButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.height = 48,
    this.radius = 16,
    this.fontSize = 14,
  });

  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  final double height;
  final double radius;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox(
      height: height,
      child: BmsTap(
        onTap: onPressed,
        radius: radius,
        color: t.surf,
        border: Border.all(color: t.line),
        semanticLabel: label,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[BmsIcon(icon!, size: 16, color: t.text, strokeWidth: 2.2), const SizedBox(width: 8)],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600, color: t.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Selectable row card: tinted icon tile, title + sub line, trailing info.
/// The selected one has a 1.5 accent border (13a list, 13a2 chargers, 13h).
class ChargeOptionTile extends StatelessWidget {
  const ChargeOptionTile({
    super.key,
    required this.title,
    required this.sub,
    required this.leading,
    required this.semanticLabel,
    this.trailing,
    this.selected = false,
    this.enabled = true,
    this.onTap,
    this.padding = 12,
  });

  final String title;
  final String sub;
  final Widget leading;
  final Widget? trailing;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;
  final String semanticLabel;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: BmsTap(
          onTap: enabled ? onTap : null,
          radius: 18,
          color: t.surf,
          border: Border.all(color: selected ? t.accText : t.line, width: 1.5),
          semanticLabel: semanticLabel,
          padding: EdgeInsets.all(padding),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                    ),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: t.mute),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Rounded-square icon tile in a tint (AC lime chip / DC info blue / amber).
class ChargeIconTile extends StatelessWidget {
  const ChargeIconTile({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
    this.size = 42,
    this.label,
  });

  final String icon;
  final Color background;
  final Color foreground;
  final double size;

  /// Small caption under the icon ("AC", "DC").
  final String? label;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(size * 0.31)),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BmsIcon(icon, size: label == null ? 20 : 16, color: foreground, strokeWidth: 2),
        if (label != null)
          Text(
            label!,
            style: TextStyle(fontSize: 11, height: 1.1, fontWeight: FontWeight.w800, color: foreground),
          ),
      ],
    ),
  );
}

/// Right-aligned price + status pair of a charger row.
class ChargePriceTag extends StatelessWidget {
  const ChargePriceTag({super.key, required this.price, required this.status, required this.statusColor});
  final String price;
  final String status;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 2,
      children: [
        Text(
          price,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.text),
        ),
        Text(
          status,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor),
        ),
      ],
    );
  }
}

/// Floating 44-high bar over a map: back square + a title pill.
class ChargeMapTopBar extends StatelessWidget {
  const ChargeMapTopBar({super.key, required this.child, required this.onBack});
  final Widget child;
  final VoidCallback onBack;

  static const _shadow = [BoxShadow(color: Color(0x29000000), offset: Offset(0, 6), blurRadius: 16)];

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      spacing: 10,
      children: [
        Semantics(
          button: true,
          label: 'Back',
          excludeSemantics: true,
          child: BmsTap(
            onTap: onBack,
            radius: 14,
            color: t.surf,
            shadow: _shadow,
            child: SizedBox.square(
              dimension: 44,
              child: Center(child: BmsIcon(RiderIcons.chevronLeft, size: 20, color: t.text, strokeWidth: 2.2)),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: t.surf, borderRadius: BorderRadius.circular(14), boxShadow: _shadow),
            child: DefaultTextStyle.merge(
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.text),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

/// Frosted bottom action bar of the map screens.
class ChargeBottomBar extends StatelessWidget {
  const ChargeBottomBar({super.key, required this.children, this.top = 12});
  final List<Widget> children;
  final double top;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: t.bar,
            border: Border(top: BorderSide(color: t.line)),
          ),
          padding: EdgeInsets.fromLTRB(20, top, 20, 12 + MediaQuery.paddingOf(context).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Grab handle at the top of the map sheets.
class ChargeSheetHandle extends StatelessWidget {
  const ChargeSheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 40,
      height: 5,
      decoration: BoxDecoration(color: context.bms.surf2, borderRadius: BorderRadius.circular(3)),
    ),
  );
}

/// Label / value rows in a card (13g summary, 13i receipt).
class ChargeFactsCard extends StatelessWidget {
  const ChargeFactsCard({super.key, required this.rows, this.footer, this.padding = 14});
  final List<(String, String)> rows;
  final Widget? footer;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 20,
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          for (final (l, v) in rows)
            MergeSemantics(
              child: Row(
                children: [
                  Text(l, style: TextStyle(fontSize: 14, color: t.mute)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      v,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                    ),
                  ),
                ],
              ),
            ),
          ?footer,
        ],
      ),
    );
  }
}

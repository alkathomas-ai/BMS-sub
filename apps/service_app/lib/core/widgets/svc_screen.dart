import 'dart:ui';

import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

/// Artifact screen scaffold: `t.bg`, scroll column with 20px sides and a
/// per-screen gap, optional bottom action bar (spec §3 "Screen scaffold").
class SvcScreen extends StatelessWidget {
  const SvcScreen({
    super.key,
    required this.children,
    this.gap = 16,
    this.bottomBar,
    this.tab = false,
    this.onRefresh,
    this.floating,
  });

  final List<Widget> children;
  final double gap;

  /// Pinned bottom action bar content (wrapped in [SvcBottomBar]).
  final Widget? bottomBar;

  /// Tab root: reserves room for the floating nav bar.
  final bool tab;
  final Future<void> Function()? onRefresh;

  /// Floating widget above the nav bar (e.g. Van stock CTA).
  final Widget? floating;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget list = ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20, 12, 20, tab ? BmsNavBar.reservedHeight + 12 + (floating != null ? 70 : 0) : 32),
      itemCount: children.length,
      separatorBuilder: (_, _) => SizedBox(height: gap),
      itemBuilder: (_, i) => children[i],
    );
    if (onRefresh != null) {
      list = RefreshIndicator(color: t.accText, backgroundColor: t.surf, onRefresh: onRefresh!, child: list);
    }
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned.fill(child: list),
            if (floating != null)
              Positioned(left: 20, right: 20, bottom: BmsNavBar.reservedHeight - 4, child: floating!),
          ],
        ),
      ),
      bottomNavigationBar: bottomBar == null ? null : SvcBottomBar(child: bottomBar!),
    );
  }
}

/// Bottom action bar: `t.bar`, top hairline, blur 18, padding `14 20 30`.
class SvcBottomBar extends StatelessWidget {
  const SvcBottomBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: t.bar,
            border: Border(top: BorderSide(color: t.line)),
          ),
          padding: EdgeInsets.fromLTRB(20, 14, 20, 16 + MediaQuery.paddingOf(context).bottom),
          child: child,
        ),
      ),
    );
  }
}

/// Header row: 44px back / close button + flexible title area + trailing chips.
class SvcHeaderRow extends StatelessWidget {
  const SvcHeaderRow({
    super.key,
    required this.title,
    this.onBack,
    this.trailing = const [],
    this.close = false,
  });

  final Widget title;
  final VoidCallback? onBack;
  final List<Widget> trailing;

  /// Shows × (aria "Cancel") instead of the back chevron.
  final bool close;

  @override
  Widget build(BuildContext context) {
    // Trailing actions are capped so the title keeps room at large text sizes.
    return LayoutBuilder(
      builder: (context, box) => Row(
        children: [
          BmsIconButton(
            icon: close ? BmsIcons.close : BmsIcons.back,
            semanticLabel: close ? 'Cancel' : 'Back',
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 12),
          Expanded(child: title),
          for (final w in trailing) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * 0.42 / trailing.length),
              child: w,
            ),
          ],
        ],
      ),
    );
  }
}

/// Large tab title: 13px muted overline + 26/700 H1.
class SvcLargeTitle extends StatelessWidget {
  const SvcLargeTitle({super.key, this.overline, required this.title, this.size = 26});
  final String? overline;
  final String title;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (overline != null)
          Text(
            overline!,
            style: SvcText.s(13, color: t.mute, weight: FontWeight.w500),
          ),
        if (overline != null) const SizedBox(height: 2),
        Semantics(header: true, child: Text(title, style: SvcText.h1(size, t.text))),
      ],
    );
  }
}

/// Text style shortcuts on the Urbanist scale.
abstract final class SvcText {
  static TextStyle s(double size, {Color? color, FontWeight weight = FontWeight.w500, double? height}) =>
      BmsType.bodySm.copyWith(fontSize: size, color: color, fontWeight: weight, height: height ?? 1.3);

  static TextStyle h1(double size, Color color) =>
      BmsType.title.copyWith(fontSize: size, color: color, height: 1.15, letterSpacing: -0.02 * size);

  static TextStyle strong(double size, Color color) => s(size, color: color, weight: FontWeight.w700);
}

/// Section header: uppercase accent overline + optional muted link ("See all ›").
class SvcSection extends StatelessWidget {
  const SvcSection({super.key, required this.label, this.trailing, this.onTrailing, this.color, this.trailingWidget});
  final String label;
  final String? trailing;
  final VoidCallback? onTrailing;
  final Color? color;
  final Widget? trailingWidget;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              label.toUpperCase(),
              style: BmsType.overline.copyWith(color: color ?? t.accText, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        ?trailingWidget,
        if (trailing != null)
          onTrailing == null
              ? Text(trailing!, style: SvcText.s(12, color: t.mute))
              : BmsPressable(
                  onTap: onTrailing,
                  borderRadius: BorderRadius.circular(8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 32),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          '$trailing ›',
                          style: SvcText.s(12, color: t.mute, weight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ),
      ],
    );
  }
}

import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'sm_type.dart';

/// Artifact scroll body (`.sc`): token background, 20px sides, column with a
/// fixed gap; bottom padding clears the nav pill (120) or a sticky bar (130).
class SmScrollPage extends StatelessWidget {
  const SmScrollPage({
    super.key,
    required this.children,
    this.gap = 16,
    this.bottomPadding = 40,
    this.bottomBar,
    this.overlay,
    this.spread = false,
    this.header,
  });

  /// Bottom padding for tab roots (clears the floating nav pill).
  static const double navPadding = BmsNavBar.reservedHeight + 12;

  final List<Widget> children;
  final double gap;
  final double bottomPadding;

  /// Sticky bottom action bar (ReportFault, Work order detail).
  final Widget? bottomBar;
  final Widget? overlay;

  /// When the content is shorter than the screen, spread it out evenly (extra
  /// space goes between the children) instead of leaving it empty at the bottom.
  /// Longer content still scrolls.
  final bool spread;

  /// Top bar kept fixed while [children] scroll beneath it.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (header != null) Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 8), child: header),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final pad = EdgeInsets.fromLTRB(
                        20,
                        header != null ? 6 : 12,
                        20,
                        bottomBar == null ? bottomPadding : 130,
                      );
                      return SingleChildScrollView(
                        padding: pad,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: spread ? box.maxHeight - pad.vertical : 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisAlignment: spread ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
                            spacing: gap,
                            children: children,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          if (bottomBar != null) Positioned(left: 0, right: 0, bottom: 0, child: SmBottomBar(child: bottomBar!)),
          ?overlay,
        ],
      ),
    );
  }
}

/// Sticky bottom action bar: translucent `t.bar`, 1px top hairline.
class SmBottomBar extends StatelessWidget {
  const SmBottomBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.bar,
        border: Border(top: BorderSide(color: t.line)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 30),
        child: Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 0), child: child),
      ),
    );
  }
}

/// 44×44 back button (radius 14, `t.surf`, hairline border).
class SmBackButton extends StatelessWidget {
  const SmBackButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => BmsIconButton(icon: BmsIcons.back, semanticLabel: label, onPressed: onPressed);
}

/// Detail-screen header: `[back] [title + subtitle] [trailing]`.
class SmDetailHeader extends StatelessWidget {
  const SmDetailHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.backLabel = 'Back',
    this.subtitle,
    this.subtitleWidget,
    this.overline,
    this.trailing,
    this.titleSize = 22,
    this.onMore,
  });

  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;

  /// Small line above the title (e.g. Work order detail ID line).
  final String? overline;
  final VoidCallback onBack;
  final String backLabel;
  final Widget? trailing;
  final double titleSize;

  /// Shows the ⋯ "More options" button (brief §2.6), which opens a sheet.
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        SmBackButton(label: backLabel, onPressed: onBack),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              if (overline != null)
                Text(
                  overline!,
                  style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w700),
                ),
              Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SmType.header.copyWith(color: t.text, fontSize: titleSize),
                ),
              ),
              if (subtitleWidget != null)
                subtitleWidget!
              else if (subtitle != null)
                Text(
                  subtitle!,
                  style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        if (onMore != null) ...[const SizedBox(width: 12), SmMoreButton(onTap: onMore!)],
      ],
    );
  }
}

/// 44×44 ⋯ "More options" button (white rounded square, hairline border).
class SmMoreButton extends StatelessWidget {
  const SmMoreButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      BmsIconButton(icon: BmsIcons.dots, semanticLabel: 'More options', onPressed: onTap);
}

/// Tab-root title: 13px muted overline + 26px headline.
class SmRootTitle extends StatelessWidget {
  const SmRootTitle({super.key, required this.title, this.overline, this.subtitle, this.subtitleWidget, this.trailing});
  final String title;
  final String? overline;

  /// Muted line under the title (Stations v2: "4 stations · GreenMile Fleet").
  final String? subtitle;

  /// Rich replacement for [subtitle] (e.g. a status dot before the text).
  final Widget? subtitleWidget;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final hasSub = subtitle != null || subtitleWidget != null;
    return Row(
      crossAxisAlignment: hasSub ? CrossAxisAlignment.center : CrossAxisAlignment.end,
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: hasSub ? 2 : 0,
            children: [
              if (overline != null)
                Text(
                  overline!,
                  style: BmsType.meta.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                ),
              Semantics(
                header: true,
                child: Text(title, style: SmType.page.copyWith(color: t.text)),
              ),
              if (subtitleWidget != null)
                subtitleWidget!
              else if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BmsType.caption.copyWith(color: t.mute, fontSize: 13),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

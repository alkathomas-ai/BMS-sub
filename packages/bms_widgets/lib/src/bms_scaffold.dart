import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'bms_nav_bar.dart';

/// Standard BMS page: token background, safe area, 20px side padding,
/// scrollable column with consistent gaps, optional pinned bottom action.
class BmsPage extends StatelessWidget {
  const BmsPage({
    super.key,
    required this.children,
    this.header,
    this.bottom,
    this.gap = 16,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 24),
    this.reserveNavBar = false,
    this.onRefresh,
    this.controller,
  });

  /// Pinned header (does not scroll).
  final Widget? header;
  final List<Widget> children;

  /// Pinned bottom action area (e.g. primary CTA).
  final Widget? bottom;
  final double gap;
  final EdgeInsets padding;

  /// Adds space so content clears the floating [BmsNavBar].
  final bool reserveNavBar;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final bottomPad = padding.bottom + (reserveNavBar ? BmsNavBar.reservedHeight : 0);
    Widget list = ListView.separated(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: EdgeInsets.fromLTRB(padding.left, header == null ? padding.top : 8, padding.right, bottomPad),
      itemCount: children.length,
      separatorBuilder: (_, _) => SizedBox(height: gap),
      itemBuilder: (_, i) => children[i],
    );
    if (onRefresh != null) {
      list = RefreshIndicator(color: t.accText, backgroundColor: t.surf, onRefresh: onRefresh!, child: list);
    }
    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: !reserveNavBar,
        child: Column(
          children: [
            if (header != null)
              Padding(padding: EdgeInsets.fromLTRB(padding.left, padding.top, padding.right, 8), child: header),
            Expanded(child: list),
            if (bottom != null)
              Container(
                padding: EdgeInsets.fromLTRB(padding.left, 12, padding.right, 16),
                decoration: BoxDecoration(
                  color: t.bg,
                  border: Border(top: BorderSide(color: t.line)),
                ),
                child: bottom,
              ),
          ],
        ),
      ),
    );
  }
}

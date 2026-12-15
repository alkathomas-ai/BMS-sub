import 'dart:async';

import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/ui/sm_controls.dart';

/// Avatar, "Good morning, Sneha" and the bell with the unread count.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.name, required this.now, required this.unread});
  final String name;
  final DateTime now;
  final int unread;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final first = name.trim().split(RegExp(r'\s+')).first;
    final greeting = SmFormat.greeting(now);
    return Row(
      spacing: 12,
      children: [
        Semantics(
          button: true,
          label: 'Your account',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => context.go(Routes.account),
            child: SmAvatar(SmFormat.initials(name), accent: true, fontSize: 15),
          ),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              first.isEmpty ? greeting : '$greeting, $first',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BmsType.subtitle.copyWith(color: t.text, fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        BmsIconButton(
          icon: BmsIcons.bell,
          semanticLabel: 'Notifications',
          badge: unread,
          onPressed: () => unawaited(context.push(Routes.notifications)),
        ),
      ],
    );
  }
}

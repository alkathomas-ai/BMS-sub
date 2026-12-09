import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/notification_display.dart';
import '../cubit/notifications_cubit.dart';

/// Marks [n] read and follows its deep link.
void openNotification(BuildContext context, AppNotification n) {
  unawaited(context.read<NotificationsCubit>().markRead(n.id));
  final target = notificationTarget(n);
  if (target == null) return;
  final (location, isTab) = target;
  if (isTab) {
    context.go(location);
  } else {
    unawaited(context.push(location));
  }
}

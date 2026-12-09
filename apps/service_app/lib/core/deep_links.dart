import 'package:bms_models/bms_models.dart';

import '../app/routes.dart';

/// Maps backend notification deep links (`/issues/IS-0042`,
/// `/work-orders/WO-1042/verify`, `/jobs/WO-1042`) to app routes for [role].
String? appRouteFor(String? deepLink, UserRole role) {
  if (deepLink == null) return null;
  final parts = deepLink.split('/').where((p) => p.isNotEmpty).toList();
  if (parts.length < 2) return null;
  final id = parts[1];
  if (role == UserRole.serviceManager) {
    return switch (parts.first) {
      'issues' => Routes.smIssue(id),
      'work-orders' when parts.length > 2 && parts[2] == 'verify' => Routes.smVerify(id),
      'work-orders' || 'jobs' => Routes.smWorkOrder(id),
      _ => null,
    };
  }
  return switch (parts.first) {
    'jobs' || 'work-orders' => Routes.seJob(id),
    _ => null,
  };
}

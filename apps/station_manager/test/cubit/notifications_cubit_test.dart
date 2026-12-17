import 'package:bloc_test/bloc_test.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:station_manager/core/view_status.dart';
import 'package:station_manager/features/notifications/domain/notification_display.dart';
import 'package:station_manager/features/notifications/presentation/cubit/notifications_cubit.dart';

import '../helpers/backend.dart';

void main() {
  late BmsMockBackend backend;
  setUp(() => backend = snehaBackend());
  tearDown(() => backend.dispose());

  blocTest<NotificationsCubit, NotificationsState>(
    'loads the inbox with an unread count',
    build: () => NotificationsCubit(backend),
    wait: const Duration(milliseconds: 20),
    verify: (c) {
      expect(c.state.status, ViewStatus.ready);
      expect(c.state.items, isNotEmpty);
      expect(c.state.unread, greaterThan(0));
    },
  );

  blocTest<NotificationsCubit, NotificationsState>(
    'filters by kind',
    build: () => NotificationsCubit(backend),
    act: (c) async {
      await flush();
      c.setFilter(NotificationFilter.inventory);
    },
    verify: (c) {
      expect(c.state.filter, NotificationFilter.inventory);
      expect(c.state.visible.every((n) => n.kind == NotificationKind.inventory), isTrue);
    },
  );

  blocTest<NotificationsCubit, NotificationsState>(
    'mark all read clears the unread count',
    build: () => NotificationsCubit(backend),
    act: (c) async {
      await flush();
      await c.markAllRead();
    },
    wait: const Duration(milliseconds: 20),
    verify: (c) => expect(c.state.unread, 0),
  );

  test('deep links map to tabs or detail screens', () {
    AppNotification n(String? link) => AppNotification(
      id: 'n',
      kind: NotificationKind.system,
      title: 't',
      body: 'b',
      createdAt: DateTime(2026),
      deepLink: link,
    );
    expect(notificationTarget(n('/inventory')), ('/inventory', true));
    expect(notificationTarget(n('/work-orders/WO-1042')), ('/work-orders/WO-1042', false));
    expect(notificationTarget(n('/stations/station1/bays/C1/4')), ('/stations/station1/bays/C1/4', false));
    expect(notificationTarget(n(null)), isNull);
  });
}

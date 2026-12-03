import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/notifications/data/local_notification_repository.dart';
import 'package:sabsudhrega_frontend/features/notifications/domain/local_notification_models.dart';
import 'package:sabsudhrega_frontend/features/notifications/presentation/notification_center_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'notification records and preferences are scoped and retryable',
    () async {
      final failed = await LocalNotificationRepository(scopeId: 'account-a')
          .add(
            category: LocalNotificationCategory.marketplace,
            title: 'Lead update',
            body: 'Saved locally',
            status: LocalDeliveryStatus.failed,
          );
      await LocalNotificationRepository(scopeId: 'account-a').retry(failed.id);
      await LocalNotificationRepository(scopeId: 'account-a')
          .setCategoryPreference(LocalNotificationCategory.marketplace, false);

      final own = await LocalNotificationRepository(scopeId: 'account-a')
          .load();
      final other = await LocalNotificationRepository(scopeId: 'account-b')
          .load();
      expect(own.single.status, LocalDeliveryStatus.pending);
      expect(own.single.attempts, 1);
      expect(other, isEmpty);
      expect(
        (await LocalNotificationRepository(
          scopeId: 'account-a',
        ).loadPreferences()).isEnabled(LocalNotificationCategory.marketplace),
        isFalse,
      );
    },
  );

  testWidgets('notification center stays usable on compact width', (
    tester,
  ) async {
    final repository = LocalNotificationRepository(scopeId: 'compact');
    await repository.add(
      category: LocalNotificationCategory.organization,
      title: 'Approval',
      body: 'A local approval needs attention.',
    );
    await tester.binding.setSurfaceSize(const Size(320, 640));
    await tester.pumpWidget(
      const MaterialApp(home: NotificationCenterScreen(scopeId: 'compact')),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Local notification center'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(null);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/app/theme/app_colors.dart';
import 'package:parallax_mobile_app/features/orders/data/order_status.dart';

void main() {
  group('OrderStatus', () {
    test('holds exactly the nine vocabulary names', () {
      expect(OrderStatus.all.keys, [
        'Pickup Rider Assigned',
        'Picked Up',
        'Confirmed',
        'Delivered',
        'Partially Delivered',
        'Cancelled',
        'Draft',
        'Rescheduled',
        'Failed To Deliver',
      ]);
      for (final MapEntry(:key, :value) in OrderStatus.all.entries) {
        expect(value.name, key);
      }
    });

    test('known statuses carry their badge tone and chip style', () {
      final expected = {
        'Pickup Rider Assigned': (StatusBadge.status1, StatusChip.neutral),
        'Picked Up': (StatusBadge.status2, StatusChip.neutral),
        'Confirmed': (StatusBadge.status3, StatusChip.confirmed),
        'Delivered': (StatusBadge.status4, StatusChip.delivered),
        'Partially Delivered': (StatusBadge.status5, StatusChip.delivered),
        'Cancelled': (StatusBadge.danger, StatusChip.cancelled),
        'Draft': (StatusBadge.status6, StatusChip.neutral),
        'Rescheduled': (StatusBadge.status8, StatusChip.neutral),
        'Failed To Deliver': (StatusBadge.status9, StatusChip.cancelled),
      };
      for (final MapEntry(:key, :value) in expected.entries) {
        final status = OrderStatus.of(key);
        expect((status.badge, status.chip), value, reason: key);
      }
    });

    test(
      'an unknown status keeps its name with a neutral chip and status7',
      () {
        final status = OrderStatus.of('Lost');

        expect(status.name, 'Lost');
        expect(status.chip, StatusChip.neutral);
        expect(status.badge, StatusBadge.status7);
      },
    );

    test('every tone and chip style resolves to a theme color', () {
      const colors = AppColors.light;
      expect(colors.badgeColor(StatusBadge.status7), colors.status7);
      expect(colors.badgeColor(StatusBadge.danger), colors.danger);
      expect(colors.chipBackground(StatusChip.neutral), colors.chipNeutralBg);
      expect(colors.chipInk(StatusChip.cancelled), colors.chipCancelledInk);
    });
  });
}

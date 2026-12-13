import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_mobile_app/core/push/status_push.dart';

void main() {
  group('StatusPush.fromData', () {
    test('reads the data block the Function sends', () {
      final push = StatusPush.fromData({
        'type': 'order_status',
        'orderId': 'CFC0060300',
        'status': 'Delivered',
        'merchantId': 'MC-0002',
      });

      expect(
        push,
        const StatusPush(
          orderId: 'CFC0060300',
          status: 'Delivered',
          merchantId: 'MC-0002',
        ),
      );
      expect(push!.title, 'Order status updated');
      expect(push.body, 'Order CFC0060300 is now Delivered.');
    });

    test('ignores other push types and missing fields', () {
      const valid = {
        'type': 'order_status',
        'orderId': 'CFC0060300',
        'status': 'Delivered',
        'merchantId': 'MC-0002',
      };
      expect(StatusPush.fromData({...valid, 'type': 'promo'}), isNull);
      expect(StatusPush.fromData({...valid, 'orderId': ''}), isNull);
      expect(StatusPush.fromData(Map.of(valid)..remove('status')), isNull);
      expect(StatusPush.fromData(const {}), isNull);
    });
  });

  test('topicFor matches the topic the Function sends to', () {
    expect(StatusPush.topicFor('MC-0002'), 'merchant-MC-0002');
  });
}

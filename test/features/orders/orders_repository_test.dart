import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_on_demand/features/booking/data/models/booking_data.dart';
import 'package:laundry_on_demand/features/services/data/models/service_model.dart';
import 'package:laundry_on_demand/features/orders/data/repositories/orders_repository.dart';

import '../../support/test_api_client.dart';

void main() {
  test('maps order history to the matching service', () async {
    final client = TestApiClient({
      'orders': [
        {
          'code': 'LW123',
          'total': 15,
          'serviceName': laundryServices.first.name
        }
      ]
    });
    final orders = await OrdersRepository(client).fetchOrders();
    expect(client.request, 'GET /orders');
    expect(orders.single.id, '#LW123');
    expect(orders.single.service, laundryServices.first);
    expect(orders.single.amount, 15.0);
  });
  test('submits the booking without an unused promo code', () async {
    final client = TestApiClient({
      'order': {'id': '123'}
    });
    final booking = BookingData(
        service: laundryServices.first, date: DateTime.utc(2027, 1, 3));
    final order = await OrdersRepository(client)
        .createOrder(booking: booking, paymentMethod: 'cash');
    expect(client.request, 'POST /orders');
    expect(client.body?['pickupDate'], booking.date.toIso8601String());
    expect(client.body?['paymentMethod'], 'cash');
    expect(client.body, isNot(contains('promoCode')));
    expect(order['id'], '123');
  });
}

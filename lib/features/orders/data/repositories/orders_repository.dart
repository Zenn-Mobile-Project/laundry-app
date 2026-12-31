import '../../../../core/network/api_client.dart';
import '../../../booking/data/models/booking_data.dart';
import '../models/order_model.dart';

class OrdersRepository {
  const OrdersRepository(this._client);
  final ApiClient _client;
  static final instance = OrdersRepository(ApiClient.instance);

  Future<Map<String, dynamic>> createOrder({
    required BookingData booking,
    required String paymentMethod,
    String? promoCode,
  }) async {
    final data = await _client.post('/orders', data: {
      'serviceName': booking.service.name,
      'quantity': booking.quantity,
      'pickupDate': booking.date.toIso8601String(),
      'pickupTimeSlot': booking.timeSlot,
      'pickupAddress': booking.pickupAddress,
      'buildingNumber': booking.buildingNumber,
      'floorApartment': booking.floorApartment,
      'instructions': booking.deliveryInstructions,
      'expressPickup': booking.expressPickup,
      'paymentMethod': paymentMethod,
      if (promoCode != null) 'promoCode': promoCode,
    });
    return (data['order'] as Map<String, dynamic>?) ?? {};
  }

  Future<List<LaundryOrder>> fetchOrders() async {
    final data = await _client.get('/orders');
    final list = (data['orders'] as List?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(LaundryOrder.fromApi)
        .toList();
  }
}

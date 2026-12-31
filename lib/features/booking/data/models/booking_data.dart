import '../../../services/data/models/service_model.dart';

/// Mutable booking state passed through schedule -> address -> summary -> payment.
class BookingData {
  BookingData({
    required this.service,
    this.quantity = 1,
    DateTime? date,
    this.timeSlot = '1:00 PM',
    this.pickupAddress = '123 Main Street, Cairo',
    this.buildingNumber = '123',
    this.floorApartment = '4 - 12',
    this.deliveryInstructions = '',
    this.expressPickup = true,
  }) : date = date ?? DateTime.now();

  final LaundryService service;
  double quantity;
  DateTime date;
  String timeSlot;
  String pickupAddress;
  String buildingNumber;
  String floorApartment;
  String deliveryInstructions;
  bool expressPickup;

  double get subtotal => service.price * quantity;
  double get deliveryFee => 2.00;
  double get expressFee => expressPickup ? 2.00 : 0;

  double totalWithDiscount(double discount) =>
      subtotal + deliveryFee + expressFee - discount;
}

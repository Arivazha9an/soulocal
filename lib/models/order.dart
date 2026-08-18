import 'cart_item.dart';

enum OrderStage {
  placed,
  confirmed,
  preparing,
  readyForDelivery,
  outForDelivery,
  delivered,
}

extension OrderStageX on OrderStage {
  String get label {
    switch (this) {
      case OrderStage.placed:
        return 'Order Placed';
      case OrderStage.confirmed:
        return 'Order Confirmed';
      case OrderStage.preparing:
        return 'Store Preparing';
      case OrderStage.readyForDelivery:
        return 'Ready for Delivery';
      case OrderStage.outForDelivery:
        return 'Out for Delivery';
      case OrderStage.delivered:
        return 'Delivered';
    }
  }

  String get notificationBody {
    switch (this) {
      case OrderStage.placed:
        return 'Your order has been placed successfully.';
      case OrderStage.confirmed:
        return 'Your order has been confirmed by the store.';
      case OrderStage.preparing:
        return 'Your order is being prepared.';
      case OrderStage.readyForDelivery:
        return 'Your order is ready for delivery.';
      case OrderStage.outForDelivery:
        return 'Your order is on the way.';
      case OrderStage.delivered:
        return 'Your order has been delivered successfully.';
    }
  }
}

class OrderModel {
  final String id;
  final List<CartItem> items;
  final double subtotal;
  final double discount;
  final double deliveryCharge;
  final double deliveryTip;
  final double total;
  final String paymentMethod;
  final String customerName;
  final String phone;
  final String address;
  final String landmark;
  final String instructions;
  final DateTime placedAt;
  OrderStage stage;

  OrderModel({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.deliveryCharge,
    required this.deliveryTip,
    required this.total,
    required this.paymentMethod,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.landmark,
    required this.instructions,
    required this.placedAt,
    this.stage = OrderStage.placed,
  });
}

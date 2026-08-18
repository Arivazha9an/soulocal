import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/cart_item.dart';

class AppNotification {
  final String title;
  final String body;
  final DateTime time;
  AppNotification({required this.title, required this.body, required this.time});
}

/// Simulates FCM push notifications locally (no backend / Firebase project
/// required for this demo). Each order stage automatically advances and
/// fires an in-app notification, mirroring what real FCM messages would
/// deliver for: Order Placed, Confirmed, Preparing, Ready for Delivery,
/// Out for Delivery, Delivered.
class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = [];
  final List<AppNotification> _notifications = [];
  Timer? _timer;

  List<OrderModel> get orders => List.unmodifiable(_orders.reversed);
  List<AppNotification> get notifications => List.unmodifiable(_notifications.reversed);
  int get unreadCount => _notifications.length;

  OrderModel placeOrder({
    required List<CartItem> items,
    required double subtotal,
    required double discount,
    required double deliveryCharge,
    required double deliveryTip,
    required double total,
    required String paymentMethod,
    required String customerName,
    required String phone,
    required String address,
    required String landmark,
    required String instructions,
  }) {
    final id = '#SL${10000 + Random().nextInt(89999)}';
    final order = OrderModel(
      id: id,
      items: items,
      subtotal: subtotal,
      discount: discount,
      deliveryCharge: deliveryCharge,
      deliveryTip: deliveryTip,
      total: total,
      paymentMethod: paymentMethod,
      customerName: customerName,
      phone: phone,
      address: address,
      landmark: landmark,
      instructions: instructions,
      placedAt: DateTime.now(),
    );
    _orders.add(order);
    _pushNotification(OrderStage.placed, order.id);
    _startProgressSimulation(order);
    notifyListeners();
    return order;
  }

  void _startProgressSimulation(OrderModel order) {
    final stages = OrderStage.values;
    int currentIndex = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 6), (t) {
      currentIndex++;
      if (currentIndex >= stages.length) {
        t.cancel();
        return;
      }
      order.stage = stages[currentIndex];
      _pushNotification(order.stage, order.id);
      notifyListeners();
    });
  }

  void _pushNotification(OrderStage stage, String orderId) {
    _notifications.add(AppNotification(
      title: stage.label,
      body: 'Order $orderId: ${stage.notificationBody}',
      time: DateTime.now(),
    ));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

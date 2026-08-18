import 'package:flutter/material.dart';
import 'package:soulocal/services/notification_service.dart';
import '../models/order.dart';
import '../theme/app_theme.dart';

class OrderTrackingScreen extends StatefulWidget {
  final OrderModel order;
  const OrderTrackingScreen({super.key, required this.order});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh UI periodically to reflect stage progression from OrderProvider timer.
    _tick();
  }

  OrderStage? _lastStage;

  void _tick() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;

      final currentStage = widget.order.stage;

      if (_lastStage != currentStage) {
        _lastStage = currentStage;
        _notifyStage(currentStage);
      }

      setState(() {});
      _tick();
    });
  }

  Future<void> _notifyStage(OrderStage stage) async {
    switch (stage) {
      case OrderStage.placed:
        await NotificationService.showOrderPlacedNotification(
          orderId: widget.order.id,
        );
        break;

      case OrderStage.confirmed:
        await NotificationService.showOrderStageNotification(
          orderId: widget.order.id,
          stage: stage,
        );
        break;

      case OrderStage.preparing:
        await NotificationService.showOrderStageNotification(
          orderId: widget.order.id,
          stage: stage,
        );
        break;

      case OrderStage.outForDelivery:
        await NotificationService.showOrderStageNotification(
          orderId: widget.order.id,
          stage: stage,
        );
        break;

      case OrderStage.delivered:
        await NotificationService.showorderDelivered(
          orderId: widget.order.id,
        );
        break;
      case OrderStage.readyForDelivery:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final stages = OrderStage.values;
    final currentIndex = stages.indexOf(order.stage);

    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Status',
                          style: Theme.of(context).textTheme.titleMedium),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(order.stage.label,
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  for (int i = 0; i < stages.length; i++)
                    _stageTile(stages[i], i, currentIndex),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order Summary',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  for (final item in order.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${item.product.name} x${item.quantity}'),
                          Text('₹${item.lineTotal.toStringAsFixed(0)}'),
                        ],
                      ),
                    ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      Text('₹${order.total.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('Deliver to: ${order.address}',
                      style: Theme.of(context).textTheme.bodySmall),
                  Text('Payment: ${order.paymentMethod}',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stageTile(OrderStage stage, int index, int currentIndex) {
    final done = index <= currentIndex;
    final isLast = index == OrderStage.values.length - 1;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: done ? AppColors.success : AppColors.bg,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: done ? AppColors.success : AppColors.border,
                      width: 2),
                ),
                child: done
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: index < currentIndex
                        ? AppColors.success
                        : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stage.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: done ? AppColors.textDark : AppColors.textMuted,
                      )),
                  const SizedBox(height: 2),
                  Text(stage.notificationBody,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

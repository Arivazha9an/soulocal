import 'package:flutter/material.dart';
import '../models/order.dart';
import '../theme/app_theme.dart';
import '../widgets/confetti_burst.dart';
import 'order_tracking_screen.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final OrderModel order;
  const OrderConfirmationScreen({super.key, required this.order});

  @override
  State<OrderConfirmationScreen> createState() => _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _checkController =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final Animation<double> _checkScale =
      CurvedAnimation(parent: _checkController, curve: Curves.elasticOut);

  @override
  void initState() {
    super.initState();
    _checkController.forward();
  }

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: ConfettiBurst()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: _checkScale,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration:
                          BoxDecoration(color: AppColors.success.withOpacity(0.12), shape: BoxShape.circle),
                      child: const Icon(Icons.check_circle, color: AppColors.success, size: 64),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Order Confirmed!',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 24)),
                  const SizedBox(height: 8),
                  Text('Order ID: ${order.id}', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _row('Payment', order.paymentMethod),
                          const Divider(height: 20),
                          _row('Total', '₹${order.total.toStringAsFixed(0)}'),
                          const Divider(height: 20),
                          _row('Expected Delivery', '30–45 mins'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => OrderTrackingScreen(order: order)),
                      ),
                      child: const Text('Track Order'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                    child: const Text('Back to Home'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

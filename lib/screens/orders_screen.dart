import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/order.dart';
import '../services/customer_api_service.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool active = true;
  final _api = CustomerApiService();
  late Future<List<CustomerOrder>> _orders;

  @override
  void initState() {
    super.initState();
    _orders = _loadOrders();
  }

  Future<List<CustomerOrder>> _loadOrders() =>
      active ? _api.orders(active: true) : _api.orders(status: 'delivered');

  void _selectTab(bool value) {
    if (active == value) return;
    setState(() {
      active = value;
      _orders = _loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 17, 16, 11),
        child: Text(
          'My orders',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Row(
          children: [
            _chip('Active', active, () => _selectTab(true)),
            const SizedBox(width: 9),
            _chip('Past', !active, () => _selectTab(false)),
          ],
        ),
      ),
      Expanded(
        child: FutureBuilder<List<CustomerOrder>>(
          future: _orders,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _LoadError(
                message: 'Orders could not be loaded. Pull down to retry.',
                onRetry: () {
                  setState(() {
                    _orders = _loadOrders();
                  });
                },
              );
            }
            final orders = snapshot.data ?? const <CustomerOrder>[];
            if (orders.isEmpty) return _EmptyOrders(active: active);
            return RefreshIndicator(
              onRefresh: () async {
                setState(() {
                  _orders = _loadOrders();
                });
                await _orders;
              },
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: orders.length,
                separatorBuilder: (_, index) => const SizedBox(height: 12),
                itemBuilder: (_, index) => _LiveOrder(order: orders[index]),
              ),
            );
          },
        ),
      ),
    ],
  );
  Widget _chip(String text, bool selected, VoidCallback tap) => Material(
    color: selected ? AppColors.brand : Colors.white,
    borderRadius: BorderRadius.circular(99),
    child: InkWell(
      onTap: tap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: 47,
        padding: const EdgeInsets.symmetric(horizontal: 21),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? AppColors.brand : AppColors.line,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(99),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.ink,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

class _LiveOrder extends StatelessWidget {
  const _LiveOrder({required this.order});
  final CustomerOrder order;

  @override
  Widget build(BuildContext context) => _ActiveOrder(
    order: order,
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)),
    ),
  );
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      active ? 'No active orders yet.' : 'No past orders yet.',
      style: const TextStyle(color: AppColors.muted),
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}

class _ActiveOrder extends StatelessWidget {
  const _ActiveOrder({required this.onTap, this.order});
  final VoidCallback onTap;
  final CustomerOrder? order;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 144,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1010214D),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  order?.raw['order_number']?.toString() ??
                      'Order #${order?.id ?? ''}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                Spacer(),
                _StatusPill(order?.status ?? 'Pickup Assigned'),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              order?.raw['summary']?.toString() ?? 'Laundry order',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            const _OrderProgress(),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  order?.raw['pickup_slot']?.toString() ??
                      'Pickup details available in order',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                Spacer(),
                Text(
                  order?.balanceDue == null ? '' : '₹${order!.balanceDue}',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.brandSoft,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.brand,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _OrderProgress extends StatelessWidget {
  const _OrderProgress();
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Expanded(child: _Bar(AppColors.teal)),
      SizedBox(width: 5),
      Expanded(child: _Bar(AppColors.brand)),
      SizedBox(width: 5),
      Expanded(child: _Bar(AppColors.line)),
      SizedBox(width: 5),
      Expanded(child: _Bar(AppColors.line)),
      SizedBox(width: 5),
      Expanded(child: _Bar(AppColors.line)),
      SizedBox(width: 5),
      Expanded(child: _Bar(AppColors.line)),
      SizedBox(width: 5),
      Expanded(child: _Bar(AppColors.line)),
    ],
  );
}

class _Bar extends StatelessWidget {
  const _Bar(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    height: 6,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

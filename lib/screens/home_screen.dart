import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/address.dart';
import '../models/order.dart';
import '../models/service.dart';
import '../services/customer_api_service.dart';
import '../widgets/ui.dart';
import 'select_clothes_screen.dart';
import 'order_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = CustomerApiService();
  late Future<_HomeData> _data;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  Future<_HomeData> _load() async {
    final addresses = await _api.addresses();
    final address =
        addresses.where((item) => item.isDefault).firstOrNull ??
        (addresses.isNotEmpty ? addresses.first : null);
    final orders = await _api.orders(active: true);
    dynamic store;
    if (address != null) {
      final response = await _api.stores(
        latitude: address.latitude,
        longitude: address.longitude,
      );
      final payload = response is Map ? response['data'] ?? response : response;
      final list = payload is Map ? payload['data'] : payload;
      if (list is List && list.isNotEmpty && list.first is Map) {
        store = Map<String, dynamic>.from(list.first as Map);
      }
    }
    return _HomeData(
      address: address,
      activeOrder: orders.firstOrNull,
      store: store,
    );
  }

  void _reload() => setState(() => _data = _load());

  void _book(BuildContext c, [LaundryService? s]) => Navigator.push(
    c,
    MaterialPageRoute(builder: (_) => SelectClothesScreen(initialService: s)),
  );
  @override
  Widget build(BuildContext context) => FutureBuilder<_HomeData>(
    future: _data,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Center(
          child: OutlinedButton(onPressed: _reload, child: const Text('Retry')),
        );
      }
      final data = snapshot.data!;
      return _content(context, data);
    },
  );

  Widget _content(BuildContext context, _HomeData data) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 5),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '⌖  Pickup from · ${data.address?.label ?? 'No saved address'}',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                  Text(
                    data.address == null
                        ? 'Add an address to find a store'
                        : '${data.address!.addressLine}, ${data.address!.city}',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: RefreshIndicator(
          onRefresh: () async {
            _reload();
            await _data;
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              _Hero(
                onBook: () => _book(context),
                storeName: data.store?['name']?.toString(),
              ),
              const SizedBox(height: 14),
              if (data.activeOrder != null)
                _ActiveOrderCard(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          OrderDetailScreen(order: data.activeOrder),
                    ),
                  ),
                ),
              const SectionTitle('Our services'),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: services.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 155,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (_, i) {
                  final s = services[i];
                  return AppCard(
                    onTap: () => _book(context, s),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SoftIcon(s.icon, color: s.color),
                        const Spacer(),
                        Text(
                          s.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          s.price == 15
                              ? 'from ₹15 / piece'
                              : '₹${s.price}/kg · min 3 kg',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SectionTitle('Offers for you'),
              const SizedBox(height: 2),
              SizedBox(
                height: 97,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    _Coupon('WELCOME50', '50% off on first order, up to ₹150'),
                    SizedBox(width: 10),
                    _Coupon('FLAT100', '₹100 off on orders above ₹800'),
                  ],
                ),
              ),
              const SectionTitle('How it works'),
              const AppCard(
                child: Column(
                  children: [
                    _HowRow(
                      Icons.calendar_month_outlined,
                      'Book a slot',
                      'Pick a time that suits you',
                      AppColors.brand,
                    ),
                    SizedBox(height: 12),
                    _HowRow(
                      Icons.local_shipping_outlined,
                      'We pick up',
                      'Rider weighs per-kg clothes at your door',
                      AppColors.teal,
                    ),
                    SizedBox(height: 12),
                    _HowRow(
                      Icons.check,
                      'Cleaned & delivered',
                      'Ready in 24–72 hours, or express in half',
                      AppColors.brand,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _HomeData {
  const _HomeData({this.address, this.activeOrder, this.store});
  final CustomerAddress? address;
  final CustomerOrder? activeOrder;
  final Map<String, dynamic>? store;
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onBook, this.storeName});
  final VoidCallback onBook;
  final String? storeName;
  @override
  Widget build(BuildContext context) => Container(
    height: 215,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.brand, Color(0xFF1B55D6), Color(0xFF0E7EB2)],
        stops: [0, .6, 1],
      ),
    ),
    child: Stack(
      children: [
        const Positioned(right: -18, bottom: -22, child: _WasherArt()),
        Positioned(
          top: 0,
          left: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0x33FFFFFF),
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Text(
                '⌂  ${storeName ?? 'Nearby store'}',
                style: TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
        ),
        const Positioned(
          top: 45,
          left: 0,
          child: SizedBox(
            width: 225,
            child: Text(
              'Fresh clothes, without leaving home',
              style: TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w700,
                height: 1.18,
              ),
            ),
          ),
        ),
        const Positioned(
          top: 103,
          left: 0,
          child: Text(
            'Free pickup & delivery above ₹499',
            style: TextStyle(color: Color(0xDFFFFFFF), fontSize: 13),
          ),
        ),
        Positioned(
          left: 0,
          bottom: 0,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onBook,
              borderRadius: BorderRadius.circular(14),
              child: const SizedBox(
                height: 42,
                width: 182,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      color: AppColors.brand,
                      size: 18,
                    ),
                    SizedBox(width: 9),
                    Flexible(
                      child: Text(
                        'Schedule pickup',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.brand,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _WasherArt extends StatelessWidget {
  const _WasherArt();
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: .22,
    child: Container(
      width: 130,
      height: 130,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 7),
        borderRadius: BorderRadius.circular(18),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 65,
        height: 65,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 8),
        ),
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.brandSoft,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.brand,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _ActiveOrderCard extends StatelessWidget {
  const _ActiveOrderCard({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 137,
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
            const Row(
              children: [
                Text(
                  'Active order',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Spacer(),
                _Pill('Pickup Assigned'),
              ],
            ),
            const SizedBox(height: 11),
            const _ProgressSegments(),
            const SizedBox(height: 13),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.tealSoft,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.local_shipping_outlined,
                    size: 22,
                    color: AppColors.teal,
                  ),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rider 11 is coming for pickup',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Today, 12:00 - 14:00 ·',
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                      Text(
                        'ORD261030K7Q2MZ',
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.ink, size: 25),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _Coupon extends StatelessWidget {
  const _Coupon(this.code, this.desc);
  final String code, desc;
  @override
  Widget build(BuildContext context) => Container(
    width: 230,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: const Border(left: BorderSide(color: AppColors.teal, width: 4)),
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [BoxShadow(color: Color(0x1010214D), blurRadius: 12)],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          code,
          style: const TextStyle(
            color: AppColors.teal,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          desc,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    ),
  );
}

class _ProgressSegments extends StatelessWidget {
  const _ProgressSegments();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 1),
    child: Row(
      children: [
        Expanded(child: _Segment(AppColors.teal)),
        SizedBox(width: 5),
        Expanded(child: _Segment(AppColors.brand)),
        SizedBox(width: 5),
        Expanded(child: _Segment(AppColors.line)),
        SizedBox(width: 5),
        Expanded(child: _Segment(AppColors.line)),
        SizedBox(width: 5),
        Expanded(child: _Segment(AppColors.line)),
        SizedBox(width: 5),
        Expanded(child: _Segment(AppColors.line)),
        SizedBox(width: 5),
        Expanded(child: _Segment(AppColors.line)),
      ],
    ),
  );
}

class _Segment extends StatelessWidget {
  const _Segment(this.color);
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

class _HowRow extends StatelessWidget {
  const _HowRow(this.icon, this.title, this.subtitle, this.color);
  final IconData icon;
  final String title, subtitle;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      SoftIcon(icon, color: color),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    ],
  );
}

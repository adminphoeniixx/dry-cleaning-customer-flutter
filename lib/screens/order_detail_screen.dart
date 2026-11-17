import 'package:flutter/material.dart';

import '../controllers/payment_controller.dart';
import '../core/app_theme.dart';
import '../models/order.dart';
import '../widgets/ui.dart';

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, this.order});
  final CustomerOrder? order;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          _OrderHeader(onBack: () => Navigator.maybePop(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                _StatusCard(),
                SizedBox(height: 12),
                _RiderCard(),
                SizedBox(height: 12),
                _ItemsCard(),
                SizedBox(height: 12),
                _BillCard(),
                SizedBox(height: 12),
                _PayOnDeliveryCard(),
                SizedBox(height: 12),
                _EstimateCard(),
                SizedBox(height: 16),
                _CancelButton(),
              ],
            ),
          ),
          _PaymentFooter(order: order),
        ],
      ),
    ),
  );
}

class _OrderHeader extends StatelessWidget {
  const _OrderHeader({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
    child: Row(
      children: [
        _SquareButton(icon: Icons.arrow_back_ios_new_rounded, onTap: onBack),
        const SizedBox(width: 20),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ORD261103K7Q2MZ',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.3,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Saket Store',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ],
          ),
        ),
        const _SquareButton(icon: Icons.phone_outlined),
      ],
    ),
  );
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({required this.icon, this.onTap});
  final IconData icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
    elevation: 1.5,
    shadowColor: const Color(0x180F1A33),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: SizedBox(width: 56, height: 56, child: Icon(icon, size: 27)),
    ),
  );
}

class _StatusCard extends StatelessWidget {
  const _StatusCard();
  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Order status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            _Pill('Pickup Assigned'),
          ],
        ),
        const SizedBox(height: 18),
        const _TimelineStep('Order placed', state: _StepState.complete),
        const _TimelineStep(
          'Rider assigned for pickup',
          subtitle: 'Pickup Tue, 3 Nov, 12:00 - 14:00',
          state: _StepState.current,
        ),
        const _TimelineStep('Clothes picked up'),
        const _TimelineStep('Cleaning in progress'),
        const _TimelineStep('Ready for delivery'),
        const _TimelineStep('Out for delivery'),
        const _TimelineStep(
          'Delivered',
          subtitle: 'Expected Fri, 6 Nov',
          last: true,
        ),
      ],
    ),
  );
}

enum _StepState { pending, complete, current }

class _TimelineStep extends StatelessWidget {
  const _TimelineStep(
    this.title, {
    this.subtitle,
    this.state = _StepState.pending,
    this.last = false,
  });
  final String title;
  final String? subtitle;
  final _StepState state;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 44,
          child: Column(
            children: [
              _dot(),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    color: state == _StepState.complete
                        ? AppColors.teal
                        : AppColors.line,
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 19, top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: state == _StepState.pending
                        ? FontWeight.w500
                        : FontWeight.w700,
                    color: state == _StepState.pending
                        ? AppColors.muted
                        : AppColors.ink,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _dot() {
    if (state == _StepState.complete) {
      return const CircleAvatar(
        radius: 15,
        backgroundColor: AppColors.teal,
        child: Icon(Icons.check, color: Colors.white, size: 20),
      );
    }
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: state == _StepState.current ? AppColors.brand : AppColors.line,
          width: state == _StepState.current ? 3 : 2,
        ),
      ),
      child: state == _StepState.current
          ? const Center(
              child: CircleAvatar(radius: 6, backgroundColor: AppColors.brand),
            )
          : null,
    );
  }
}

class _RiderCard extends StatelessWidget {
  const _RiderCard();
  @override
  Widget build(BuildContext context) => AppCard(
    child: const Row(
      children: [
        SoftIcon(Icons.person_outline),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rider 11',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 2),
              Text(
                'Pickup rider · 9000000211',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ],
          ),
        ),
        _CallButton(),
      ],
    ),
  );
}

class _CallButton extends StatelessWidget {
  const _CallButton();
  @override
  Widget build(BuildContext context) => Container(
    height: 56,
    width: 56,
    decoration: BoxDecoration(
      color: AppColors.teal,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1602A88E),
          blurRadius: 10,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: const Icon(Icons.phone_outlined, color: Colors.white, size: 27),
  );
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard();
  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Items',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Wash & Fold (per kg)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Weigh at pickup',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.amberSoft,
                borderRadius: BorderRadius.circular(99),
              ),
              child: const Text(
                'To be weighed',
                style: TextStyle(
                  color: Color(0xFFB95C00),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 18),
          child: Divider(height: 1),
        ),
        const Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dry Clean · Saree',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '× 2',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Text(
              '₹498',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ],
    ),
  );
}

class _BillCard extends StatelessWidget {
  const _BillCard();
  @override
  Widget build(BuildContext context) => AppCard(
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bill details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 13),
        _BillLine('Item total', '₹498'),
        _BillLine('Delivery Charge', '₹40'),
        _BillLine('CGST (9%)', '₹48.42'),
        _BillLine('SGST (9%)', '₹48.42'),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(height: 1, color: AppColors.line),
        ),
        _BillLine('Total', '₹634.84', total: true),
        SizedBox(height: 13),
        Text(
          'Per-kg items are weighed by the rider at pickup; the bill updates after that.',
          style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.3),
        ),
      ],
    ),
  );
}

class _BillLine extends StatelessWidget {
  const _BillLine(this.label, this.amount, {this.total = false});
  final String label, amount;
  final bool total;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: total ? 18 : 15,
            fontWeight: total ? FontWeight.w700 : FontWeight.w400,
            color: total ? AppColors.ink : const Color(0xFF425173),
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: total ? 20 : 15,
            fontWeight: total ? FontWeight.w800 : FontWeight.w500,
            color: AppColors.ink,
          ),
        ),
      ],
    ),
  );
}

class _PayOnDeliveryCard extends StatelessWidget {
  const _PayOnDeliveryCard();
  @override
  Widget build(BuildContext context) => AppCard(
    child: const Row(
      children: [
        _SoftAmberIcon(),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pay on delivery',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 2),
              Text(
                'Cash / UPI to the rider',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ],
          ),
        ),
        Text(
          '₹634.84',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}

class _SoftAmberIcon extends StatelessWidget {
  const _SoftAmberIcon();
  @override
  Widget build(BuildContext context) => Container(
    width: 56,
    height: 56,
    decoration: BoxDecoration(
      color: AppColors.amberSoft,
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Icon(
      Icons.account_balance_wallet_outlined,
      color: Color(0xFFB95C00),
    ),
  );
}

class _EstimateCard extends StatelessWidget {
  const _EstimateCard();
  @override
  Widget build(BuildContext context) => AppCard(
    child: const Row(
      children: [
        SoftIcon(Icons.description_outlined),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'View estimate',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 2),
              Text(
                'Final invoice after delivery',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ],
          ),
        ),
        Icon(Icons.chevron_right_rounded, size: 30),
      ],
    ),
  );
}

class _CancelButton extends StatelessWidget {
  const _CancelButton();
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 58,
    child: TextButton(
      onPressed: () {},
      style: TextButton.styleFrom(
        backgroundColor: const Color(0xFFFFECEA),
        foregroundColor: const Color(0xFFD92D20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: const Text(
        'Cancel order',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class _PaymentFooter extends StatefulWidget {
  const _PaymentFooter({this.order});
  final CustomerOrder? order;
  @override
  State<_PaymentFooter> createState() => _PaymentFooterState();
}

class _PaymentFooterState extends State<_PaymentFooter> {
  late final PaymentController _payment = PaymentController();
  @override
  void dispose() {
    _payment.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final order = widget.order;
    if (order == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A live order is required to start payment.'),
        ),
      );
      return;
    }
    final paidOrder = await _payment.pay(order);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          paidOrder != null
              ? 'Payment verified successfully.'
              : _payment.error ?? 'Payment was not completed.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _payment,
    builder: (_, _) => Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: SizedBox(
        height: 56,
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _payment.isProcessing ? null : _pay,
          icon: const Icon(Icons.bolt, size: 25),
          label: Text(
            _payment.isProcessing ? 'Opening payment...' : 'Pay ₹634.84 online',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.teal,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    ),
  );
}

// ignore: unused_element
void _showPaymentSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => const _PaymentSheet(),
);

class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet();

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  String method = 'UPI · Google Pay / PhonePe / Paytm';

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.line,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              const _LaundryTileMark(),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mamchandi Laundry Express',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'ORD261103K7Q2MZ',
                      style: TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const Text(
                '₹634.84',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Razorpay checkout (SDK) · demo',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 16),
          _methodTile('UPI · Google Pay / PhonePe / Paytm'),
          const SizedBox(height: 14),
          _methodTile('Card'),
          const SizedBox(height: 14),
          _methodTile('Netbanking'),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Opening secure payment checkout…'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Pay ₹634.84'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _methodTile(String label) {
    final selected = method == label;
    return Material(
      color: selected ? AppColors.brandSoft : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => setState(() => method = label),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 82,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.brand : AppColors.line,
              width: selected ? 2 : 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.brand : AppColors.line,
                    width: 3,
                  ),
                  color: selected ? AppColors.brand : Colors.white,
                ),
                child: selected
                    ? const Center(
                        child: CircleAvatar(
                          radius: 7,
                          backgroundColor: Colors.white,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 18),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LaundryTileMark extends StatelessWidget {
  const _LaundryTileMark();
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 56,
    height: 56,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: GridView.count(
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
        children: const [
          _MarkCell(
            color: AppColors.brand,
            icon: Icons.local_laundry_service_outlined,
          ),
          _MarkCell(color: AppColors.teal, icon: Icons.checkroom_outlined),
          _MarkCell(color: AppColors.teal, icon: Icons.iron_outlined),
          _MarkCell(color: AppColors.brand, icon: Icons.dry_cleaning_outlined),
        ],
      ),
    ),
  );
}

class _MarkCell extends StatelessWidget {
  const _MarkCell({required this.color, required this.icon});
  final Color color;
  final IconData icon;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: Icon(icon, color: Colors.white, size: 15),
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.brandSoft,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.brand,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

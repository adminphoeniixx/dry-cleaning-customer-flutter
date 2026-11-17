import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/service.dart';
import '../widgets/ui.dart';
import 'order_placed_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, this.initialService, this.startStep = 0});
  final LaundryService? initialService;
  final int startStep;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late LaundryService selected;
  final ScrollController _serviceTabsController = ScrollController();
  int step = 0;
  int weight = 0;
  int day = 0;
  int slot = 1;
  bool express = false;
  bool ironAdded = false;
  bool payOnline = false;
  String category = 'All';
  final Map<String, int> _pieces = {
    'Shirt': 0,
    'T-Shirt': 0,
    'Trouser': 0,
    'Jeans': 0,
    'Suit (2 pc)': 0,
    'Kurta': 0,
  };

  @override
  void initState() {
    super.initState();
    selected = widget.initialService ?? services.first;
    step = widget.startStep;
  }

  @override
  void dispose() {
    _serviceTabsController.dispose();
    super.dispose();
  }

  int get pieceCount => _pieces.values.fold(0, (sum, item) => sum + item);
  bool get _isPerKgService => selected != services[2];
  bool get _showIronAdd => selected == services[1] && !ironAdded;
  int get estimatedItems => _showIronAdd
      ? 2
      : (_isPerKgService ? (weight == 0 ? 1 : weight) : pieceCount);
  int get estimate => _showIronAdd
      ? 498
      : _isPerKgService
      ? selected.price * 3 + 261
      : _pieces.entries.fold(
          0,
          (sum, entry) => sum + entry.value * _price(entry.key),
        );

  @override
  Widget build(BuildContext context) {
    if (step == 0) return _selectClothes();
    if (step == 1) return _pickupDeliveryScreen();
    if (step == 2) return _reviewPayScreen();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review & pay'),
        leading: BackButton(onPressed: () => setState(() => step--)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(child: step == 1 ? _schedule() : _review()),
            PrimaryButton(
              label: step == 2 ? 'Place order' : 'Continue',
              onPressed: () => step == 2 ? _success() : setState(() => step++),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reviewPayScreen() => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  elevation: 1,
                  child: InkWell(
                    onTap: () => setState(() => step = 1),
                    borderRadius: BorderRadius.circular(15),
                    child: const SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(Icons.arrow_back_ios_new_rounded, size: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Review & pay',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Step 3 of 3',
                      style: TextStyle(fontSize: 14, color: AppColors.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                _reviewItemsCard(),
                const SizedBox(height: 14),
                _couponCard(),
                const SizedBox(height: 14),
                _reviewBillCard(),
                const SizedBox(height: 25),
                const Text(
                  'Payment',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                _paymentOption(false),
                const SizedBox(height: 12),
                _paymentOption(true),
              ],
            ),
          ),
          _placeOrderFooter(),
        ],
      ),
    ),
  );

  Widget _reviewItemsCard() => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SoftIcon(Icons.calendar_month_outlined),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pickup',
                    style: TextStyle(fontSize: 14, color: AppColors.muted),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Tue, 3 Nov · 12:00 - 14:00',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => setState(() => step = 1),
              child: const Text(
                'Edit',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Divider(height: 1),
        ),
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
                  SizedBox(height: 3),
                  Text(
                    'Weigh at pickup',
                    style: TextStyle(fontSize: 14, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.amberSoft,
                borderRadius: BorderRadius.circular(99),
              ),
              child: const Text(
                'At pickup',
                style: TextStyle(
                  color: Color(0xFFB95C00),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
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
                  SizedBox(height: 3),
                  Text(
                    '× 2 · ₹249',
                    style: TextStyle(fontSize: 14, color: AppColors.muted),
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
        const SizedBox(height: 18),
        TextButton.icon(
          onPressed: () => setState(() => step = 0),
          icon: const Icon(Icons.add, size: 20),
          label: const Text(
            'Add more clothes',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );

  Widget _couponCard() => AppCard(
    child: Column(
      children: [
        Row(
          children: [
            const Icon(Icons.sell_outlined),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'ENTER COUPON CODE',
                style: TextStyle(fontSize: 17, color: Color(0xFF727272)),
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Apply',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _couponChip('WELCOME50'),
            const SizedBox(width: 9),
            _couponChip('FLAT100'),
          ],
        ),
      ],
    ),
  );
  Widget _couponChip(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.line, width: 1.5),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Color(0xFF425173),
      ),
    ),
  );

  Widget _reviewBillCard() => AppCard(
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bill details',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 12),
        _ReviewLine('Item total', '₹498'),
        _ReviewLine('Delivery Charge', '₹40'),
        _ReviewLine('CGST (9%)', '₹48.42'),
        _ReviewLine('SGST (9%)', '₹48.42'),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(height: 1),
        ),
        _ReviewLine('Total', '₹634.84', total: true),
        SizedBox(height: 14),
        Text(
          'Per-kg items are weighed by the rider at pickup; the bill updates after that.',
          style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.3),
        ),
      ],
    ),
  );

  Widget _paymentOption(bool online) {
    final active = payOnline == online;
    return Material(
      color: active ? AppColors.brandSoft : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => setState(() => payOnline = online),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 96,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? AppColors.brand : AppColors.line,
              width: active ? 2 : 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? AppColors.brand : Colors.white,
                  border: Border.all(
                    color: active ? AppColors.brand : AppColors.line,
                    width: 3,
                  ),
                ),
                child: active
                    ? const Center(
                        child: CircleAvatar(
                          radius: 7,
                          backgroundColor: Colors.white,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      online ? 'Pay online' : 'Cash / UPI on delivery',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      online
                          ? 'UPI, card, netbanking via Razorpay'
                          : 'Pay the rider after final weighing',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                online
                    ? Icons.bolt_outlined
                    : Icons.account_balance_wallet_outlined,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeOrderFooter() => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: AppColors.line)),
    ),
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
    child: Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'To pay',
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              ),
              SizedBox(height: 2),
              Text(
                '₹634.84',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 58,
          width: 170,
          child: ElevatedButton(
            onPressed: _success,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brand,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
              textStyle: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Text('Place order'),
          ),
        ),
      ],
    ),
  );

  Widget _pickupDeliveryScreen() => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  elevation: 1,
                  child: InkWell(
                    onTap: () => setState(() => step = 0),
                    borderRadius: BorderRadius.circular(15),
                    child: const SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(Icons.arrow_back_ios_new_rounded, size: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pickup & delivery',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Step 2 of 3',
                      style: TextStyle(fontSize: 14, color: AppColors.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                _addressCard(),
                const SizedBox(height: 32),
                const Text(
                  'Pickup date',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                _dateTiles(),
                const SizedBox(height: 32),
                const Text(
                  'Pickup time',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                _timeSlots(),
                const SizedBox(height: 28),
                _expressCard(),
                const SizedBox(height: 14),
                _deliveryCard(),
                const SizedBox(height: 27),
                const Text(
                  'Instructions for rider (optional)',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                _instructionsField(),
              ],
            ),
          ),
          _reviewFooter(),
        ],
      ),
    ),
  );

  Widget _addressCard() => AppCard(
    child: Row(
      children: [
        const SoftIcon(Icons.location_on_outlined),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Home',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(width: 10),
                  _ServiceableTag(),
                ],
              ),
              SizedBox(height: 4),
              Text(
                'House 10, Block C, Saket, New Delhi 110017',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.muted,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () {},
          child: const Text(
            'Change',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );

  Widget _dateTiles() => SizedBox(
    height: 160,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: List.generate(5, (index) {
        final selectedDate = day == index;
        final labels = [
          ('Today', '3'),
          ('Tmrw', '4'),
          ('Thu', '5'),
          ('Fri', '6'),
          ('Sat', '7'),
        ];
        final item = labels[index];
        return Padding(
          padding: const EdgeInsets.only(right: 10),
          child: InkWell(
            onTap: () => setState(() => day = index),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 82,
              decoration: BoxDecoration(
                color: selectedDate ? AppColors.brand : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: selectedDate ? AppColors.brand : AppColors.line,
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.$1,
                    style: TextStyle(
                      fontSize: 13,
                      color: selectedDate ? Colors.white : AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.$2,
                    style: TextStyle(
                      fontSize: 30,
                      color: selectedDate ? Colors.white : AppColors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Nov',
                    style: TextStyle(
                      fontSize: 13,
                      color: selectedDate ? Colors.white : AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    ),
  );

  Widget _timeSlots() => Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      _slotCard(0, '08:00 - 10:00', 'Closed', unavailable: true),
      _slotCard(1, '12:00 - 14:00', '5 left'),
      _slotCard(2, '17:00 - 20:00', 'Full', unavailable: true),
    ],
  );

  Widget _slotCard(
    int index,
    String time,
    String caption, {
    bool unavailable = false,
  }) {
    final selectedSlot = slot == index && !unavailable;
    return InkWell(
      onTap: unavailable ? null : () => setState(() => slot = index),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        width: 154,
        height: 116,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: unavailable ? const Color(0xFFF7F8FB) : Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selectedSlot ? AppColors.brand : AppColors.line,
            width: selectedSlot ? 2 : 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              time,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: unavailable ? const Color(0xFFB7BFCE) : AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              caption,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: unavailable ? const Color(0xFFB7BFCE) : AppColors.teal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _expressCard() => AppCard(
    child: Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.amberSoft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.bolt_outlined,
            size: 31,
            color: Color(0xFFC56400),
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Express service',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 3),
              Text(
                'Ready in half the time · +50% on items',
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              ),
            ],
          ),
        ),
        Switch(
          value: express,
          onChanged: (value) => setState(() => express = value),
          activeThumbColor: AppColors.brand,
        ),
      ],
    ),
  );

  Widget _deliveryCard() => AppCard(
    child: Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.tealSoft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.local_shipping_outlined,
            color: AppColors.teal,
            size: 30,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Earliest delivery',
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              ),
              SizedBox(height: 3),
              Text(
                'Fri, 6 Nov',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F5FA),
            borderRadius: BorderRadius.circular(99),
          ),
          child: const Text(
            '3 days',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF425173),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _instructionsField() => TextField(
    maxLines: 3,
    decoration: InputDecoration(
      hintText: 'e.g. Mild detergent please, ring the bell twice',
      hintStyle: const TextStyle(color: Color(0xFF818181)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: AppColors.brand, width: 1.5),
      ),
    ),
  );

  Widget _reviewFooter() => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: AppColors.line)),
    ),
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
    child: SizedBox(
      height: 58,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => setState(() => step = 2),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brand,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        child: const Text('Review order'),
      ),
    ),
  );

  Widget _selectClothes() => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          _selectHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              children: [
                _serviceTabs(),
                if (!_isPerKgService) ...[
                  const SizedBox(height: 14),
                  _categoryTabs(),
                ],
                const SizedBox(height: 18),
                if (_showIronAdd)
                  _ironAddCard()
                else if (_isPerKgService)
                  _perKgCard()
                else
                  _pieceList(),
                const SizedBox(height: 14),
                _weightTip(),
              ],
            ),
          ),
          _selectFooter(),
        ],
      ),
    ),
  );

  Widget _selectHeader() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
    child: Row(
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          elevation: 1,
          child: InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(15),
            child: const SizedBox(
              width: 56,
              height: 56,
              child: Icon(Icons.arrow_back_ios_new_rounded, size: 22),
            ),
          ),
        ),
        const SizedBox(width: 20),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select clothes',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 2),
              Text(
                'Saket Store · prices incl. pickup',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _serviceTabs() => SizedBox(
    height: 50,
    child: ListView(
      controller: _serviceTabsController,
      scrollDirection: Axis.horizontal,
      children: services.map((service) {
        final isSelected = selected == service;
        final count = service != services[2]
            ? (service == selected && weight > 0 ? 1 : 0)
            : service == selected
            ? pieceCount
            : 0;
        return Padding(
          padding: const EdgeInsets.only(right: 9),
          child: ChoiceChip(
            label: Text('${service.name}${count > 0 ? ' · $count' : ''}'),
            selected: isSelected,
            showCheckmark: false,
            onSelected: (_) {
              final index = services.indexOf(service);
              setState(() => selected = service);
              _serviceTabsController.animateTo(
                (index * 135.0)
                    .clamp(0, _serviceTabsController.position.maxScrollExtent)
                    .toDouble(),
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOut,
              );
            },
            selectedColor: AppColors.brand,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: isSelected ? AppColors.brand : AppColors.line,
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(99),
            ),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF425173),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          ),
        );
      }).toList(),
    ),
  );

  Widget _categoryTabs() => SizedBox(
    height: 48,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: ['All', 'Men', 'Women', 'Kids', 'Household']
          .map(
            (name) => Padding(
              padding: const EdgeInsets.only(right: 9),
              child: ChoiceChip(
                label: Text(name),
                selected: category == name,
                showCheckmark: false,
                onSelected: (_) => setState(() => category = name),
                selectedColor: AppColors.brand,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: category == name ? AppColors.brand : AppColors.line,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
                labelStyle: TextStyle(
                  color: category == name
                      ? Colors.white
                      : const Color(0xFF425173),
                  fontWeight: FontWeight.w600,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 8,
                ),
              ),
            ),
          )
          .toList(),
    ),
  );

  Widget _ironAddCard() => AppCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SoftIcon(Icons.checkroom_outlined, color: AppColors.teal),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selected.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    selected.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F5FA),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '₹109 / kg',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Min 3 kg billed · ready in 2 days',
                      style: TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: () => setState(() {
                  ironAdded = true;
                  weight = 0;
                }),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(88, 48),
                  foregroundColor: AppColors.brand,
                  side: const BorderSide(color: AppColors.brand, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Add'),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _perKgCard() => AppCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SoftIcon(selected.icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selected.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    selected.description,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F5FA),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '₹${selected.price} / kg',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Min 3 kg billed · ready in 2 days',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'Approx. weight',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _weightButton(
              Icons.remove,
              () => setState(() => weight = weight > 0 ? weight - 1 : 0),
            ),
            Container(
              width: 44,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: Colors.white),
              child: Text(
                weight == 0 ? '—' : '$weight',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _weightButton(Icons.add, () => setState(() => weight++)),
            const Spacer(),
            TextButton(
              onPressed: () => setState(() => weight = 0),
              child: const Text(
                'Remove',
                style: TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Not sure? Leave it at “—”. The rider weighs your clothes at pickup and the final bill updates automatically.',
          style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.4),
        ),
      ],
    ),
  );

  Widget _weightButton(IconData icon, VoidCallback onTap) => Material(
    color: AppColors.brandSoft,
    borderRadius: BorderRadius.circular(0),
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Icon(icon, color: AppColors.brand),
      ),
    ),
  );

  Widget _pieceList() => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Column(
      children: _pieces.keys.map((name) => _pieceRow(name)).toList(),
    ),
  );

  Widget _pieceRow(String name) {
    final quantity = _pieces[name]!;
    return Container(
      height: 79,
      decoration: BoxDecoration(
        border: name == _pieces.keys.last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.tealSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.checkroom_outlined, color: AppColors.teal),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Men · ₹${_price(name)}',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ],
            ),
          ),
          quantity == 0
              ? _addButton(() => setState(() => _pieces[name] = 1))
              : _quantityControl(name, quantity),
        ],
      ),
    );
  }

  Widget _addButton(VoidCallback onTap) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(88, 48),
      foregroundColor: AppColors.brand,
      side: const BorderSide(color: AppColors.brand, width: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    ),
    child: const Text('Add'),
  );

  Widget _quantityControl(String name, int value) => Container(
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.brand, width: 1.5),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () => setState(() => _pieces[name] = value - 1),
          icon: const Icon(Icons.remove, color: AppColors.brand),
        ),
        Text('$value', style: const TextStyle(fontWeight: FontWeight.w700)),
        IconButton(
          onPressed: () => setState(() => _pieces[name] = value + 1),
          icon: const Icon(Icons.add, color: AppColors.brand),
        ),
      ],
    ),
  );

  Widget _weightTip() => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: AppColors.tealSoft,
      borderRadius: BorderRadius.circular(18),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.balance_outlined, color: AppColors.ink),
        SizedBox(width: 14),
        Expanded(
          child: Text(
            'Avg. weights: shirt 0.2 kg · jeans 0.6 kg · bedsheet 0.8 kg',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _selectFooter() => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: AppColors.line)),
    ),
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$estimatedItems ${estimatedItems == 1 ? 'item' : 'items'} · est.',
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 2),
              Text(
                '₹$estimate',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 58,
          width: 154,
          child: ElevatedButton(
            onPressed: () => setState(() => step = 1),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brand,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
              textStyle: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Continue'),
                SizedBox(width: 7),
                Icon(Icons.arrow_forward_ios_rounded, size: 18),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  int _price(String item) => switch (item) {
    'Shirt' => 99,
    'T-Shirt' => 79,
    'Trouser' => 99,
    'Jeans' => 119,
    'Suit (2 pc)' => 399,
    _ => 119,
  };

  Widget _schedule() => ListView(
    children: [
      AppCard(
        child: const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: SoftIcon(Icons.location_on_outlined),
          title: Text('Home', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('House 10, Block C, Saket, New Delhi'),
          trailing: Text('Change', style: TextStyle(color: AppColors.brand)),
        ),
      ),
      const SectionTitle('Pickup date'),
      Wrap(
        spacing: 8,
        children: List.generate(
          5,
          (i) => ChoiceChip(
            label: Text(i == 0 ? 'Today' : '${3 + i} Nov'),
            selected: day == i,
            onSelected: (_) => setState(() => day = i),
          ),
        ),
      ),
      const SectionTitle('Pickup time'),
      Wrap(
        spacing: 8,
        children: ['08:00 - 10:00', '12:00 - 14:00', '17:00 - 20:00']
            .asMap()
            .entries
            .map(
              (e) => ChoiceChip(
                label: Text(e.value),
                selected: slot == e.key,
                onSelected: (_) => setState(() => slot = e.key),
              ),
            )
            .toList(),
      ),
      const SizedBox(height: 14),
      AppCard(
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: express,
          onChanged: (v) => setState(() => express = v),
          title: const Text(
            'Express service',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: const Text('Ready in half the time · +50% on items'),
        ),
      ),
    ],
  );

  Widget _review() => ListView(
    children: [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pickup', style: TextStyle(color: AppColors.muted)),
            Text(
              'Today · ${['08:00 - 10:00', '12:00 - 14:00', '17:00 - 20:00'][slot]}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const Divider(),
            _line('${selected.name} · $estimatedItems item(s)', '₹$estimate'),
            _line('Delivery charge', '₹40'),
            _line('GST (18%)', '₹${((estimate + 40) * .18).round()}'),
            const Divider(),
            _line('Total', '₹${((estimate + 40) * 1.18).round()}', true),
          ],
        ),
      ),
      const SectionTitle('Payment'),
      AppCard(
        child: const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            Icons.account_balance_wallet_outlined,
            color: AppColors.brand,
          ),
          title: Text('Cash / UPI on delivery'),
          subtitle: Text('Pay after final weighing'),
          trailing: Icon(Icons.radio_button_checked, color: AppColors.brand),
        ),
      ),
    ],
  );

  Widget _line(String a, String b, [bool strong = false]) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          a,
          style: TextStyle(
            fontWeight: strong ? FontWeight.w700 : null,
            color: strong ? AppColors.ink : AppColors.muted,
          ),
        ),
        Text(b, style: TextStyle(fontWeight: strong ? FontWeight.w800 : null)),
      ],
    ),
  );

  void _success() => Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const OrderPlacedScreen()),
  );
}

class _ReviewLine extends StatelessWidget {
  const _ReviewLine(this.label, this.amount, {this.total = false});
  final String label;
  final String amount;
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
            fontSize: total ? 19 : 15,
            fontWeight: total ? FontWeight.w700 : null,
            color: total ? AppColors.ink : const Color(0xFF425173),
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: total ? 21 : 15,
            fontWeight: total ? FontWeight.w800 : null,
          ),
        ),
      ],
    ),
  );
}

class _ServiceableTag extends StatelessWidget {
  const _ServiceableTag();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: AppColors.tealSoft,
      borderRadius: BorderRadius.circular(99),
    ),
    child: const Text(
      '1.27 km · serviceable',
      style: TextStyle(
        color: AppColors.teal,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

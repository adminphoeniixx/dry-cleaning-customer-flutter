import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/address.dart';
import '../models/customer_user.dart';
import '../models/order_item.dart';
import '../services/auth_service.dart';
import '../services/customer_api_service.dart';
import '../widgets/ui.dart';
import '../api/app_api.dart';
import 'addresses_screen.dart';
import 'order_detail_screen.dart';

/// API-driven booking flow. Every ID sent to the backend comes from a live
/// address, store catalog, or pickup-slot response.
class LiveBookingScreen extends StatefulWidget {
  const LiveBookingScreen({super.key});

  @override
  State<LiveBookingScreen> createState() => _LiveBookingScreenState();
}

class _LiveBookingScreenState extends State<LiveBookingScreen> {
  final _api = CustomerApiService();
  final _auth = AuthService(appApiClient);
  final _weight = TextEditingController(text: '3');
  final _quantity = TextEditingController(text: '1');
  final _notes = TextEditingController();
  late Future<void> _initialLoad;
  List<CustomerAddress> _addresses = [];
  CustomerAddress? _address;
  CustomerUser? _user;
  Map<String, dynamic>? _store;
  List<_CatalogService> _services = [];
  _CatalogService? _service;
  _CatalogProduct? _product;
  List<_Slot> _slots = [];
  _Slot? _slot;
  Map<String, dynamic>? _quote;
  bool _express = false;
  bool _loadingSlots = false;
  bool _quoting = false;
  bool _placing = false;
  String? _error;
  final DateTime _date = DateTime.now().add(const Duration(days: 1));

  @override
  void initState() {
    super.initState();
    _initialLoad = _loadInitial();
  }

  @override
  void dispose() {
    _weight.dispose();
    _quantity.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    _addresses = await _api.addresses();
    _address =
        _addresses.where((item) => item.isDefault).firstOrNull ??
        (_addresses.isEmpty ? null : _addresses.first);
    _user = await _auth.getMe();
    if (_address == null) return;
    await _loadStoreAndCatalog();
  }

  Future<void> _loadStoreAndCatalog() async {
    final address = _address;
    if (address == null) return;
    final response = await _api.stores(
      latitude: address.latitude,
      longitude: address.longitude,
    );
    final stores = _listFrom(response);
    if (stores.isEmpty) {
      throw StateError("We don't serve this address yet.");
    }
    _store = stores.first;
    final storeId = _id(_store);
    if (storeId == null) throw StateError('Store response has no ID.');
    final catalog = await _api.catalog(storeId);
    _services = _catalogServices(catalog);
    if (_services.isEmpty) throw StateError('This store has no services yet.');
    _service = _services.first;
    _product = _service!.products.isEmpty ? null : _service!.products.first;
    await _loadSlots();
  }

  Future<void> _loadSlots() async {
    final storeId = _id(_store);
    if (storeId == null) return;
    setState(() => _loadingSlots = true);
    try {
      final response = await _api.slots(
        storeId,
        date: _date.toIso8601String().substring(0, 10),
        type: 'pickup',
      );
      _slots = _listFrom(response).map(_Slot.fromJson).toList();
      _slot = _slots.where((item) => item.available).firstOrNull;
    } finally {
      if (mounted) setState(() => _loadingSlots = false);
    }
  }

  List<OrderItemRequest> get _items {
    final service = _service;
    if (service == null) return const [];
    if (service.isWeight) {
      final weight = double.tryParse(_weight.text.trim()) ?? 0;
      return [OrderItemRequest(serviceId: service.id, weight: weight)];
    }
    final quantity = int.tryParse(_quantity.text.trim()) ?? 0;
    if (_product == null) return const [];
    return [
      OrderItemRequest(
        serviceId: service.id,
        productId: _product!.id,
        quantity: quantity,
      ),
    ];
  }

  Future<void> _quoteOrder() async {
    final address = _address;
    final storeId = _id(_store);
    if (address == null || storeId == null || _items.isEmpty) return;
    setState(() {
      _quoting = true;
      _error = null;
    });
    try {
      final response = await _api.quote(
        storeId: storeId,
        latitude: address.latitude,
        longitude: address.longitude,
        items: _items,
        isExpress: _express,
      );
      if (!mounted) return;
      setState(() => _quote = _mapFrom(response));
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _quoting = false);
    }
  }

  Future<void> _placeOrder() async {
    final address = _address;
    final storeId = _id(_store);
    final slot = _slot;
    final user = _user;
    if (address == null || storeId == null || slot == null || user == null) {
      return;
    }
    setState(() {
      _placing = true;
      _error = null;
    });
    try {
      final order = await _api.createOrder({
        'store_id': storeId,
        'address': [
          address.addressLine,
          address.city,
        ].where((e) => e.isNotEmpty).join(', '),
        'latitude': address.latitude,
        'longitude': address.longitude,
        'save_address': true,
        'contact_phone': user.phone,
        'pickup_date': _date.toIso8601String().substring(0, 10),
        'pickup_schedule_id': slot.id,
        'delivery_date': null,
        'delivery_schedule_id': null,
        'is_express': _express,
        'coupon_code': null,
        'payment_method': 'cod',
        'notes': _notes.text.trim(),
        'items': _items.map((item) => item.toJson()).toList(),
      });
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)),
      );
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Book pickup')),
    body: FutureBuilder<void>(
      future: _initialLoad,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          final message = snapshot.error.toString();
          if (message.contains("don't serve this address")) {
            return _notServiceableView();
          }
          return _errorView(message);
        }
        if (_address == null) return _noAddressView();
        return _form();
      },
    ),
  );

  Widget _errorView(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: AppCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Retry',
              onPressed: () => setState(() => _initialLoad = _loadInitial()),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _noAddressView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: AppCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_off_outlined,
              size: 48,
              color: AppColors.muted,
            ),
            const SizedBox(height: 14),
            const Text(
              'Add a saved address before booking.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddressesScreen()),
                );
                if (mounted) {
                  setState(() => _initialLoad = _loadInitial());
                }
              },
              icon: Icons.add_location_alt_outlined,
              label: 'Add address',
            ),
          ],
        ),
      ),
    ),
  );

  Widget _notServiceableView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: AppCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SoftIcon(Icons.location_off_outlined, color: AppColors.teal),
            const SizedBox(height: 14),
            const Text(
              'This address is outside our service area',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 7),
            const Text(
              'Choose or edit an address in a serviceable area, then try booking again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Manage addresses',
              icon: Icons.location_on_outlined,
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddressesScreen()),
                );
                if (mounted) {
                  setState(() => _initialLoad = _loadInitial());
                }
              },
            ),
          ],
        ),
      ),
    ),
  );

  Widget _form() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _heading('Pickup address'),
      AppCard(
        child: DropdownButtonFormField<CustomerAddress>(
          initialValue: _address,
          items: _addresses
              .map(
                (address) => DropdownMenuItem(
                  value: address,
                  child: Text('${address.label}: ${address.addressLine}'),
                ),
              )
              .toList(),
          onChanged: (value) async {
            if (value == null) return;
            setState(() => _address = value);
            await _loadStoreAndCatalog();
            if (mounted) setState(() {});
          },
          decoration: const InputDecoration(border: InputBorder.none),
        ),
      ),
      const SizedBox(height: 22),
      _heading('Service'),
      AppCard(child: _serviceFields()),
      const SizedBox(height: 22),
      _heading('Pickup slot'),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tomorrow · ${_date.toIso8601String().substring(0, 10)}',
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 8),
            if (_loadingSlots)
              const Center(child: CircularProgressIndicator())
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _slots
                    .map(
                      (slot) => ChoiceChip(
                        label: Text(
                          '${slot.label}${slot.available ? ' · ${slot.left} left' : ' · ${slot.reason ?? 'unavailable'}'}',
                        ),
                        selected: _slot == slot,
                        onSelected: slot.available
                            ? (_) => setState(() {
                                _slot = slot;
                                _quote = null;
                              })
                            : null,
                      ),
                    )
                    .toList(),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Express service'),
              value: _express,
              onChanged: (value) => setState(() {
                _express = value;
                _quote = null;
              }),
            ),
          ],
        ),
      ),
      TextField(
        controller: _notes,
        maxLines: 2,
        decoration: const InputDecoration(labelText: 'Instructions (optional)'),
      ),
      const SizedBox(height: 18),
      PrimaryButton(
        onPressed: _quoting ? null : _quoteOrder,
        label: _quoting ? 'Getting quote...' : 'Get live quote',
      ),
      if (_quote != null) _quoteCard(),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(_error!, style: const TextStyle(color: Colors.red)),
        ),
      const SizedBox(height: 14),
      PrimaryButton(
        onPressed: _placing || _slot == null ? null : _placeOrder,
        label: _placing ? 'Placing order...' : 'Place COD order',
      ),
    ],
  );

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
    ),
  );

  Widget _serviceFields() => Column(
    children: [
      DropdownButtonFormField<_CatalogService>(
        initialValue: _service,
        decoration: const InputDecoration(border: InputBorder.none),
        items: _services
            .map(
              (service) =>
                  DropdownMenuItem(value: service, child: Text(service.name)),
            )
            .toList(),
        onChanged: (value) => setState(() {
          _service = value;
          _product = value?.products.isEmpty == false
              ? value!.products.first
              : null;
          _quote = null;
        }),
      ),
      const SizedBox(height: 12),
      if (_service?.isWeight == true)
        TextField(
          controller: _weight,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Approx. weight (kg)',
            helperText: 'Minimum ${_service?.minWeight ?? 0} kg',
          ),
          onChanged: (_) => setState(() => _quote = null),
        )
      else ...[
        DropdownButtonFormField<_CatalogProduct>(
          initialValue: _product,
          items: (_service?.products ?? [])
              .map(
                (product) =>
                    DropdownMenuItem(value: product, child: Text(product.name)),
              )
              .toList(),
          onChanged: (value) => setState(() {
            _product = value;
            _quote = null;
          }),
          decoration: const InputDecoration(labelText: 'Item'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _quantity,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Quantity'),
          onChanged: (_) => setState(() => _quote = null),
        ),
      ],
    ],
  );

  Widget _quoteCard() {
    final quote = _quote!;
    final total = quote['total'] ?? quote['data']?['total'] ?? '-';
    final couponError = quote['coupon_error'] ?? quote['data']?['coupon_error'];
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Live quote',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text('Total: ₹$total'),
            if (couponError != null)
              Text('$couponError', style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}

int? _id(Map<String, dynamic>? value) => (value?['id'] as num?)?.toInt();

Map<String, dynamic> _mapFrom(dynamic response) =>
    response is Map ? Map<String, dynamic>.from(response) : <String, dynamic>{};

List<Map<String, dynamic>> _listFrom(dynamic response) {
  final root = response is Map ? response['data'] ?? response : response;
  final values = root is Map
      ? root['data'] ?? root['stores'] ?? root['services']
      : root;
  return values is List
      ? values
            .whereType<Map>()
            .map((value) => Map<String, dynamic>.from(value))
            .toList()
      : const [];
}

List<_CatalogService> _catalogServices(dynamic response) {
  final root = response is Map ? response['data'] ?? response : response;
  final values = root is Map ? root['services'] ?? root['data'] : root;
  return values is List
      ? values
            .whereType<Map>()
            .map(
              (value) =>
                  _CatalogService.fromJson(Map<String, dynamic>.from(value)),
            )
            .toList()
      : const [];
}

class _CatalogService {
  const _CatalogService({
    required this.id,
    required this.name,
    required this.pricingUnit,
    required this.products,
    this.minWeight,
  });
  final int id;
  final String name, pricingUnit;
  final List<_CatalogProduct> products;
  final num? minWeight;
  bool get isWeight => pricingUnit == 'weight';
  factory _CatalogService.fromJson(Map<String, dynamic> json) =>
      _CatalogService(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? 'Service',
        pricingUnit: json['pricing_unit']?.toString() ?? 'weight',
        minWeight: json['min_weight'] as num?,
        products: (json['items'] as List? ?? json['products'] as List? ?? [])
            .whereType<Map>()
            .map(
              (value) =>
                  _CatalogProduct.fromJson(Map<String, dynamic>.from(value)),
            )
            .toList(),
      );
}

class _CatalogProduct {
  const _CatalogProduct({required this.id, required this.name});
  final int id;
  final String name;
  factory _CatalogProduct.fromJson(Map<String, dynamic> json) =>
      _CatalogProduct(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name:
            json['name']?.toString() ??
            json['product_name']?.toString() ??
            'Item',
      );
}

class _Slot {
  const _Slot({
    required this.id,
    required this.label,
    required this.available,
    this.left,
    this.reason,
  });
  final int id;
  final String label;
  final bool available;
  final int? left;
  final String? reason;
  factory _Slot.fromJson(Map<String, dynamic> json) => _Slot(
    id: (json['id'] as num?)?.toInt() ?? 0,
    label: json['label']?.toString() ?? 'Slot',
    available: json['available'] == true || json['available'] == 1,
    left: (json['left'] as num?)?.toInt(),
    reason: json['reason']?.toString(),
  );
}

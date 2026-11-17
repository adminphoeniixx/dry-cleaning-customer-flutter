import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../core/app_theme.dart';
import '../models/address.dart';
import '../services/customer_api_service.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  final _api = CustomerApiService();
  late Future<List<CustomerAddress>> _addresses;

  @override
  void initState() {
    super.initState();
    _addresses = _api.addresses();
  }

  void _reload() {
    setState(() {
      _addresses = _api.addresses();
    });
  }

  Future<String?> _fillCurrentLocation(
    TextEditingController latitude,
    TextEditingController longitude,
  ) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return 'Turn on Location services and try again.';
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return 'Location permission was denied.';
    }
    if (permission == LocationPermission.deniedForever) {
      return 'Location permission is blocked. Enable it in Settings.';
    }
    final position = await Geolocator.getCurrentPosition();
    latitude.text = position.latitude.toStringAsFixed(6);
    longitude.text = position.longitude.toStringAsFixed(6);
    return null;
  }

  Future<void> _showAddressForm([CustomerAddress? existing]) async {
    final label = TextEditingController(text: existing?.label ?? 'Home');
    final line = TextEditingController(text: existing?.addressLine ?? '');
    final city = TextEditingController(text: existing?.city ?? 'New Delhi');
    final pincode = TextEditingController(text: existing?.pincode ?? '');
    final latitude = TextEditingController(
      text: existing?.latitude.toString() ?? '',
    );
    final longitude = TextEditingController(
      text: existing?.longitude.toString() ?? '',
    );
    String? error;
    var saving = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 20,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        existing == null ? 'Add address' : 'Edit address',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: saving
                          ? null
                          : () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        TextField(
                          controller: label,
                          decoration: const InputDecoration(labelText: 'Label'),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: line,
                          decoration: const InputDecoration(
                            labelText: 'Address',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: city,
                          decoration: const InputDecoration(labelText: 'City'),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: pincode,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Pincode (optional)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: latitude,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Latitude',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: longitude,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Longitude',
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: saving
                              ? null
                              : () async {
                                  setDialogState(() {
                                    saving = true;
                                    error = null;
                                  });
                                  String? locationError;
                                  try {
                                    locationError = await _fillCurrentLocation(
                                      latitude,
                                      longitude,
                                    );
                                  } catch (_) {
                                    locationError = 'Location could not be read. Restart the app and try again.';
                                  }
                                  if (dialogContext.mounted) {
                                    setDialogState(() {
                                      saving = false;
                                      error = locationError;
                                    });
                                  }
                                },
                          icon: const Icon(Icons.my_location_outlined),
                          label: const Text('Use current location'),
                        ),
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: saving
                            ? null
                            : () => Navigator.pop(dialogContext),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: saving
                            ? null
                            : () async {
                                final lat = double.tryParse(
                                  latitude.text.trim(),
                                );
                                final lng = double.tryParse(
                                  longitude.text.trim(),
                                );
                                if (line.text.trim().isEmpty ||
                                    city.text.trim().isEmpty ||
                                    lat == null ||
                                    lng == null) {
                                  setDialogState(
                                    () => error = 'Address, city, latitude and longitude are required.',
                                  );
                                  return;
                                }
                                setDialogState(() {
                                  saving = true;
                                  error = null;
                                });
                                try {
                                  await _api.saveAddress(
                                    CustomerAddress(
                                      id: existing?.id,
                                      label: label.text.trim().isEmpty
                                          ? 'Home'
                                          : label.text.trim(),
                                      addressLine: line.text.trim(),
                                      city: city.text.trim(),
                                      pincode: pincode.text.trim().isEmpty
                                          ? null
                                          : pincode.text.trim(),
                                      latitude: lat,
                                      longitude: lng,
                                      isDefault: existing?.isDefault ?? false,
                                    ),
                                  );
                                  if (dialogContext.mounted) {
                                    Navigator.pop(dialogContext);
                                  }
                                  if (mounted) {
                                    _reload();
                                  }
                                } catch (exception) {
                                  setDialogState(() {
                                    saving = false;
                                    error = '$exception';
                                  });
                                }
                              },
                        child: Text(saving ? 'Saving...' : 'Save address'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    label.dispose();
    line.dispose();
    city.dispose();
    pincode.dispose();
    latitude.dispose();
    longitude.dispose();
  }

  Future<void> _deleteAddress(CustomerAddress address) async {
    if (address.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete address?'),
        content: Text('Remove ${address.label}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _api.deleteAddress(address.id!);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Row(
              children: [
                _back(c),
                const SizedBox(width: 13),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saved addresses',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Pickup & delivery location',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<CustomerAddress>>(
              future: _addresses,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: OutlinedButton(
                      onPressed: _reload,
                      child: const Text('Retry loading addresses'),
                    ),
                  );
                }
                final addresses = snapshot.data ?? const <CustomerAddress>[];
                return RefreshIndicator(
                  onRefresh: () async {
                    _reload();
                    await _addresses;
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    children: [
                      const _Map(),
                      const SizedBox(height: 14),
                      if (addresses.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: Text('No saved addresses yet.')),
                        ),
                      OutlinedButton.icon(
                        onPressed: _showAddressForm,
                        icon: const Icon(Icons.add),
                        label: const Text('Add new address'),
                      ),
                      const SizedBox(height: 12),
                      ...addresses.expand(
                        (address) => [
                          _Address.fromModel(
                            address,
                            onEdit: () => _showAddressForm(address),
                            onDelete: () => _deleteAddress(address),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
  Widget _back(BuildContext c) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(13),
    child: InkWell(
      onTap: () => Navigator.pop(c),
      borderRadius: BorderRadius.circular(13),
      child: const SizedBox(
        width: 52,
        height: 52,
        child: Icon(Icons.arrow_back_ios_new, size: 19),
      ),
    ),
  );
}

class _Map extends StatelessWidget {
  const _Map();
  @override
  Widget build(BuildContext c) => Stack(
    children: [
      Container(
        height: 187,
        decoration: BoxDecoration(
          color: const Color(0xFFE7EDF6),
          borderRadius: BorderRadius.circular(14),
        ),
        child: SizedBox.expand(child: CustomPaint(painter: _MapPainter())),
      ),
      Positioned(
        top: 13,
        left: 13,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            'Saket, New Delhi',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ),
      ),
    ],
  );
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = Colors.white
      ..strokeWidth = 8;
    for (final x in [s.width * .2, s.width * .5, s.width * .82]) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), p);
    }
    for (final y in [s.height * .28, s.height * .78]) {
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
    final road = Paint()
      ..color = const Color(0xFFCDD9EC)
      ..strokeWidth = 20;
    final roadPath = Path()
      ..moveTo(0, s.height * .62)
      ..cubicTo(
        s.width * .25,
        s.height * .50,
        s.width * .48,
        s.height * .79,
        s.width,
        s.height * .56,
      );
    c.drawPath(roadPath, road);
    final route = Paint()
      ..color = AppColors.brand
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    final routePath = Path()
      ..moveTo(s.width * .25, s.height * .72)
      ..lineTo(s.width * .52, s.height * .43)
      ..lineTo(s.width * .7, s.height * .39);
    c.drawPath(routePath, route);
    c.drawCircle(
      Offset(s.width * .25, s.height * .72),
      13,
      Paint()..color = AppColors.brand,
    );
    c.drawCircle(
      Offset(s.width * .7, s.height * .3),
      18,
      Paint()..color = AppColors.teal,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

class _Address extends StatelessWidget {
  const _Address(this.name, this.line, this.service, this.selected)
    : onEdit = null,
      onDelete = null;
  _Address.fromModel(CustomerAddress address, {this.onEdit, this.onDelete})
    : name = address.label.isEmpty ? 'Address' : address.label,
      line = [
        address.addressLine,
        address.city,
        address.pincode,
      ].whereType<String>().where((value) => value.isNotEmpty).join(', '),
      service = address.isDefault ? 'Default address' : 'Saved address',
      selected = address.isDefault;
  final String name, line, service;
  final bool selected;
  final VoidCallback? onEdit, onDelete;
  @override
  Widget build(BuildContext c) => Container(
    constraints: const BoxConstraints(minHeight: 128),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: selected ? AppColors.brandSoft : Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: selected ? AppColors.brand : AppColors.line,
        width: selected ? 2 : 1.5,
      ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: selected ? AppColors.brand : AppColors.line,
          size: 28,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (selected)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Default',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                line,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 8),
              Text(
                service,
                style: const TextStyle(fontSize: 12, color: AppColors.teal),
              ),
              if (onEdit != null || onDelete != null)
                Row(
                  children: [
                    if (onEdit != null)
                      TextButton(
                        onPressed: onEdit,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.only(right: 14),
                        ),
                        child: const Text('Edit'),
                      ),
                    if (onDelete != null)
                      TextButton(
                        onPressed: onDelete,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: EdgeInsets.zero,
                        ),
                        child: const Text('Delete'),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

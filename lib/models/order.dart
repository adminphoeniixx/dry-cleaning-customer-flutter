class CustomerOrder {
  const CustomerOrder({
    required this.id,
    required this.status,
    this.balanceDue,
    this.invoiceUrl,
    this.raw = const {},
  });
  final int id;
  final String status;
  final num? balanceDue;
  final String? invoiceUrl;
  final Map<String, dynamic> raw;
  factory CustomerOrder.fromJson(Map<String, dynamic> json) => CustomerOrder(
    id: (json['id'] as num?)?.toInt() ?? 0,
    status: '${json['status'] ?? 'pending'}',
    balanceDue: json['balance_due'] as num?,
    invoiceUrl: json['invoice_url']?.toString(),
    raw: json,
  );
}

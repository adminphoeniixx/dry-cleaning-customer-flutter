class OrderItemRequest {
  const OrderItemRequest({
    required this.serviceId,
    this.productId,
    this.weight,
    this.quantity,
  });
  final int serviceId;
  final int? productId, quantity;
  final double? weight;
  Map<String, dynamic> toJson() => {
    'service_id': serviceId,
    if (productId != null) 'product_id': productId,
    if (weight != null) 'weight': weight,
    if (quantity != null) 'quantity': quantity,
  };
}

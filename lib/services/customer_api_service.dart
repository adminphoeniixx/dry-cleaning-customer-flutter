import '../api/api_client.dart';
import '../api/app_api.dart';
import '../models/address.dart';
import '../models/order.dart';
import '../models/order_item.dart';

class CustomerApiService {
  CustomerApiService([ApiClient? api]) : _api = api ?? appApiClient;
  final ApiClient _api;
  Future<dynamic> stores({
    required double latitude,
    required double longitude,
  }) => _api.get(
    '/stores',
    query: {
      'latitude': latitude,
      'longitude': longitude,
      'serviceable_only': 1,
    },
  );
  Future<dynamic> catalog(int storeId) => _api.get('/stores/$storeId/catalog');
  Future<dynamic> slots(
    int storeId, {
    required String date,
    required String type,
  }) => _api.get('/stores/$storeId/slots', query: {'date': date, 'type': type});
  Future<dynamic> quote({
    required int storeId,
    required double latitude,
    required double longitude,
    required List<OrderItemRequest> items,
    bool isExpress = false,
    String? couponCode,
  }) => _api.post(
    '/orders/quote',
    body: {
      'store_id': storeId,
      'latitude': latitude,
      'longitude': longitude,
      'is_express': isExpress,
      if (couponCode != null && couponCode.isNotEmpty)
        'coupon_code': couponCode,
      'items': items.map((item) => item.toJson()).toList(),
    },
  );
  Future<List<CustomerOrder>> orders({
    bool? active,
    String? status,
    int page = 1,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      if (active != null) 'active': active ? 1 : 0,
      if (status != null && status.isNotEmpty) 'status': status,
    };
    final json = Map<String, dynamic>.from(
      await _api.get('/orders', query: query) as Map,
    );
    return ((json['data'] as List?) ?? [])
        .map(
          (value) =>
              CustomerOrder.fromJson(Map<String, dynamic>.from(value as Map)),
        )
        .toList();
  }

  /// Creates a COD or online-payment order. The map uses the exact fields from
  /// the API specification (store_id, address, pickup_schedule_id, items, etc.).
  Future<CustomerOrder> createOrder(Map<String, dynamic> request) async {
    final json = Map<String, dynamic>.from(
      await _api.post('/orders', body: request) as Map,
    );
    return CustomerOrder.fromJson(
      Map<String, dynamic>.from(json['data'] as Map? ?? json),
    );
  }

  Future<Map<String, dynamic>> startOnlinePayment(int orderId) async =>
      Map<String, dynamic>.from(await _api.post('/orders/$orderId/pay') as Map);

  Future<CustomerOrder> verifyOnlinePayment(
    int orderId, {
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final json = Map<String, dynamic>.from(
      await _api.post(
        '/orders/$orderId/pay/verify',
        body: {
          'razorpay_order_id': razorpayOrderId,
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_signature': razorpaySignature,
        },
      ) as Map,
    );
    return CustomerOrder.fromJson(
      Map<String, dynamic>.from(json['data'] as Map? ?? json),
    );
  }

  Future<CustomerOrder> order(int id) async {
    final json = Map<String, dynamic>.from(
      await _api.get('/orders/$id') as Map,
    );
    return CustomerOrder.fromJson(
      Map<String, dynamic>.from(json['data'] as Map? ?? json),
    );
  }

  Future<CustomerOrder> cancelOrder(int id, String reason) async {
    final json = Map<String, dynamic>.from(
      await _api.post('/orders/$id/cancel', body: {'reason': reason}) as Map,
    );
    return CustomerOrder.fromJson(
      Map<String, dynamic>.from(json['data'] as Map? ?? json),
    );
  }

  Future<List<CustomerAddress>> addresses() async {
    final json = await _api.get('/addresses');
    final data = json is Map ? json['data'] : json;
    return ((data as List?) ?? [])
        .map(
          (value) =>
              CustomerAddress.fromJson(Map<String, dynamic>.from(value as Map)),
        )
        .toList();
  }

  Future<CustomerAddress> saveAddress(CustomerAddress address) async {
    final json = await (address.id == null
        ? _api.post('/addresses', body: address.toJson())
        : _api.put('/addresses/${address.id}', body: address.toJson()));
    final map = Map<String, dynamic>.from(json as Map);
    return CustomerAddress.fromJson(
      Map<String, dynamic>.from(map['data'] as Map? ?? map),
    );
  }

  Future<void> deleteAddress(int id) => _api.delete('/addresses/$id');
  Future<dynamic> notifications({int page = 1}) =>
      _api.get('/notifications', query: {'page': page});
  Future<int> unreadNotificationCount() async {
    final response = await _api.get('/notifications/unread-count');
    final data = response is Map ? response['data'] ?? response : response;
    if (data is num) return data.toInt();
    if (data is Map) {
      final count = data['count'] ?? data['unread_count'] ?? 0;
      return count is num ? count.toInt() : int.tryParse('$count') ?? 0;
    }
    return 0;
  }

  Future<void> markNotificationRead(int id) =>
      _api.post('/notifications/$id/read');
  Future<void> markAllNotificationsRead() =>
      _api.post('/notifications/read-all');
}

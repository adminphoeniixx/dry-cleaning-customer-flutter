import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../api/api_exception.dart';
import '../models/order.dart';
import '../services/customer_api_service.dart';

enum PaymentStatus { idle, openingCheckout, verifying, succeeded, failed }

/// Opens Razorpay only after the server has created the gateway order.
/// The checkout key and amount always come from the backend, never the app.
class PaymentController extends ChangeNotifier {
  PaymentController({CustomerApiService? customerApi})
    : _customerApi = customerApi ?? CustomerApiService() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
  }

  final CustomerApiService _customerApi;
  late final Razorpay _razorpay;
  Completer<CustomerOrder?>? _completion;
  int? _pendingOrderId;
  PaymentStatus status = PaymentStatus.idle;
  String? error;

  bool get isProcessing =>
      status == PaymentStatus.openingCheckout ||
      status == PaymentStatus.verifying;

  Future<CustomerOrder?> pay(CustomerOrder order) async {
    if (isProcessing) return null;
    error = null;
    status = PaymentStatus.openingCheckout;
    notifyListeners();
    try {
      final payload = await _customerApi.startOnlinePayment(order.id);
      final data = payload['data'] is Map
          ? Map<String, dynamic>.from(payload['data'] as Map)
          : payload;
      final key = data['key']?.toString();
      final gatewayOrderId = data['gateway_order_id']?.toString();
      final amount = data['amount'];
      if (key == null || gatewayOrderId == null || amount is! num) {
        throw const ApiException(
          'Payment setup is incomplete. Please try again.',
        );
      }
      _pendingOrderId = order.id;
      _completion = Completer<CustomerOrder?>();
      final prefill = data['prefill'] is Map
          ? Map<String, dynamic>.from(data['prefill'] as Map)
          : <String, dynamic>{};
      _razorpay.open({
        'key': key,
        'order_id': gatewayOrderId,
        'amount': amount.toInt(),
        'currency': data['currency']?.toString() ?? 'INR',
        'name': data['name']?.toString() ?? 'Mamchandi Laundry Express',
        'description':
            data['description']?.toString() ?? 'Laundry order payment',
        'prefill': prefill,
        'theme': {'color': '#103FBC'},
      });
      return await _completion!.future;
    } on ApiException catch (exception) {
      _fail(exception.message);
      return null;
    } catch (_) {
      _fail('Unable to start Razorpay. Please try again.');
      return null;
    }
  }

  Future<void> _onPaymentSuccess(PaymentSuccessResponse response) async {
    final orderId = _pendingOrderId;
    if (orderId == null ||
        response.orderId == null ||
        response.paymentId == null ||
        response.signature == null) {
      _fail('Payment details were incomplete. Please refresh the order.');
      return;
    }
    status = PaymentStatus.verifying;
    notifyListeners();
    try {
      final order = await _customerApi.verifyOnlinePayment(
        orderId,
        razorpayOrderId: response.orderId!,
        razorpayPaymentId: response.paymentId!,
        razorpaySignature: response.signature!,
      );
      status = PaymentStatus.succeeded;
      _completion?.complete(order);
      notifyListeners();
    } on ApiException catch (exception) {
      _fail(exception.message);
    } catch (_) {
      _fail(
        'Payment received but verification failed. Please refresh your order.',
      );
    }
  }

  void _onPaymentError(PaymentFailureResponse response) =>
      _fail(response.message ?? 'Payment was cancelled or failed.');

  void _onExternalWallet(ExternalWalletResponse response) {}

  void _fail(String message) {
    error = message;
    status = PaymentStatus.failed;
    if (_completion != null && !_completion!.isCompleted) {
      _completion!.complete(null);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }
}

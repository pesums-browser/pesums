import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SupportService {
  SupportService._();
  static final SupportService instance = SupportService._();

  static const String productId = 'support_pesums';
  static const String _untilKey = 'supporter_until_ms';

  // TEST VALUE. Before production, change to e.g. Duration(days: 90)
  static const Duration thanksFor = Duration(days: 101);

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  ProductDetails? _product;
  Timer? _expiryTimer;

  final ValueNotifier<bool> isSupporter = ValueNotifier(false);
  final ValueNotifier<bool> canShowButton = ValueNotifier(false);
  String get priceText => _product?.price ?? '';

  Future<void> _refreshFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final until = prefs.getInt(_untilKey) ?? 0;
    final left = until - DateTime.now().millisecondsSinceEpoch;
    _expiryTimer?.cancel();
    if (left > 0) {
      isSupporter.value = true;
      _expiryTimer =
          Timer(Duration(milliseconds: left), () => isSupporter.value = false);
    } else {
      isSupporter.value = false;
    }
  }

  Future<void> init() async {
    await _refreshFromStorage();
    try {
      _sub ??= _iap.purchaseStream.listen(_onPurchases, onError: (_) {});
      if (!await _iap.isAvailable()) return;
      final r = await _iap.queryProductDetails({productId});
      if (r.productDetails.isNotEmpty) {
        _product = r.productDetails.first;
        canShowButton.value = true;
      }
      // Frees any old purchase that is still "owned" (arrives as restored).
      await _iap.restorePurchases();
    } catch (_) {}
  }

  Future<void> buy() async {
    final p = _product;
    if (p == null) return;
    try {
      // autoConsume false: we consume ourselves in _onPurchases, every time.
      await _iap.buyConsumable(
          purchaseParam: PurchaseParam(productDetails: p),
          autoConsume: false);
    } catch (_) {}
  }

  Future<bool> _consume(PurchaseDetails d) async {
    try {
      final add =
          _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
      final res = await add.consumePurchase(d as GooglePlayPurchaseDetails);
      return res.responseCode == BillingResponse.ok;
    } catch (_) {
      return false;
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final d in list) {
      if (d.productID != productId) continue;

      if (d.status == PurchaseStatus.purchased) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(
            _untilKey,
            DateTime.now().add(thanksFor).millisecondsSinceEpoch);
        await _refreshFromStorage();
        final ok = await _consume(d);
        if (!ok && d.pendingCompletePurchase) {
          await _iap.completePurchase(d); // fallback; next app start consumes it
        }
      } else if (d.status == PurchaseStatus.restored) {
        // Old leftover purchase: free it, no reward.
        final ok = await _consume(d);
        if (!ok && d.pendingCompletePurchase) {
          await _iap.completePurchase(d);
        }
      }
    }
  }
}
// providers/purchase_provider.dart
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

const String kRemoveAdsId = 'com.iqbol.namoz'; // your product ID from store

class PurchaseNotifier extends StateNotifier<bool> {
  PurchaseNotifier() : super(false) {
    _init();
  }

  final InAppPurchase _iap = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;

  Future<void> _init() async {
    // Listen to purchase updates
    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onError: (error) => print('Purchase stream error: $error'),
    );

    // Restore previous purchases on app start
    await _iap.restorePurchases();
  }

  void _onPurchaseUpdate(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      if (purchase.productID == kRemoveAdsId) {
        if (purchase.status == PurchaseStatus.purchased ||
            purchase.status == PurchaseStatus.restored) {
          state = true; // ads removed
          if (purchase.pendingCompletePurchase) {
            _iap.completePurchase(purchase);
          }
        } else if (purchase.status == PurchaseStatus.error) {
          print('Purchase error: ${purchase.error}');
        }
      }
    }
  }

  Future<bool> buyRemoveAds() async {
    final available = await _iap.isAvailable();
    if (!available) return false;

    final response = await _iap.queryProductDetails({kRemoveAdsId});
    if (response.productDetails.isEmpty) return false;

    final purchaseParam = PurchaseParam(
      productDetails: response.productDetails.first,
    );

    return await _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> restorePurchases() async {
    await _iap.restorePurchases();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final purchaseProvider = StateNotifierProvider<PurchaseNotifier, bool>((ref) {
  return PurchaseNotifier();
});
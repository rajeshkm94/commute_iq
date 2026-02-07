import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../errors/exceptions.dart';
import 'local_storage.dart';

/// In-App Purchase product IDs
class IapProductIds {
  static const String proMonthly = 'com.commuteiq.pro.monthly';
  static const String proYearly = 'com.commuteiq.pro.yearly';

  static const List<String> all = [proMonthly, proYearly];
}

/// In-App Purchase service for managing subscriptions
class IapService {
  IapService(this._localStorage);

  final LocalStorage _localStorage;
  final InAppPurchase _iap = InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  List<ProductDetails> _products = [];
  bool _isAvailable = false;

  bool get isAvailable => _isAvailable;
  List<ProductDetails> get products => _products;

  /// Initialize IAP service
  Future<void> initialize() async {
    // Check if IAP is available on this device
    _isAvailable = await _iap.isAvailable();

    if (!_isAvailable) {
      debugPrint('❌ In-App Purchases not available on this device');
      return;
    }

    // Listen to purchase updates
    _subscription = _iap.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (Object error) {
        debugPrint('IAP Stream Error: $error');
      },
    );

    // Load products
    await loadProducts();

    // Restore previous purchases
    await restorePurchases();

    debugPrint('✅ IAP Service initialized');
  }

  /// Load available products
  Future<void> loadProducts() async {
    if (!_isAvailable) return;

    try {
      final response = await _iap.queryProductDetails(
        IapProductIds.all.toSet(),
      );

      if (response.error != null) {
        throw AppException(
          message: 'Failed to load products: ${response.error!.message}',
          code: 'E-IAP',
        );
      }

      _products = response.productDetails;

      debugPrint('Loaded ${_products.length} IAP products');
      for (final product in _products) {
        debugPrint('  - ${product.id}: ${product.price}');
      }
    } catch (e) {
      debugPrint('Error loading products: $e');
      rethrow;
    }
  }

  /// Purchase a product
  Future<bool> purchaseProduct(String productId) async {
    if (!_isAvailable) {
      throw const AppException(
        message: 'In-App Purchases not available',
        code: 'E-IAP',
      );
    }

    final product = _products.firstWhere(
      (p) => p.id == productId,
      orElse: () => throw AppException(
        message: 'Product $productId not found',
        code: 'E-IAP',
      ),
    );

    try {
      final purchaseParam = PurchaseParam(productDetails: product);

      final success = await _iap.buyNonConsumable(
        purchaseParam: purchaseParam,
      );

      debugPrint('Purchase initiated: $success');
      return success;
    } catch (e) {
      debugPrint('Purchase error: $e');
      throw AppException(
        message: 'Purchase failed: $e',
        code: 'E-IAP',
      );
    }
  }

  /// Handle purchase updates
  Future<void> _handlePurchaseUpdates(
    List<PurchaseDetails> purchases,
  ) async {
    for (final purchase in purchases) {
      debugPrint('Purchase update: ${purchase.status} - ${purchase.productID}');

      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          // Verify purchase (in production, verify with backend)
          final isValid = await _verifyPurchase(purchase);

          if (isValid) {
            // Grant pro access
            await _grantProAccess(purchase.productID);
          }

          // Complete the purchase
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
          break;

        case PurchaseStatus.error:
          debugPrint('Purchase error: ${purchase.error?.message}');
          break;

        case PurchaseStatus.pending:
          debugPrint('Purchase pending: ${purchase.productID}');
          break;

        case PurchaseStatus.canceled:
          debugPrint('Purchase canceled: ${purchase.productID}');
          break;
      }
    }
  }

  /// Verify purchase (basic client-side check)
  /// In production, this should verify with your backend server
  Future<bool> _verifyPurchase(PurchaseDetails purchase) async {
    // IMPORTANT: Implement server-side verification in production
    // For now, accept all completed purchases
    return purchase.status == PurchaseStatus.purchased ||
        purchase.status == PurchaseStatus.restored;
  }

  /// Grant pro access to user
  Future<void> _grantProAccess(String productId) async {
    await _localStorage.setIsPro(isPro: true);
    await _localStorage.setProProductId(productId);
    await _localStorage.setProPurchaseDate(DateTime.now());

    debugPrint('✅ Pro access granted: $productId');
  }

  /// Restore previous purchases
  Future<void> restorePurchases() async {
    if (!_isAvailable) return;

    try {
      await _iap.restorePurchases();
      debugPrint('Restore purchases completed');
    } catch (e) {
      debugPrint('Restore purchases error: $e');
      throw AppException(
        message: 'Failed to restore purchases: $e',
        code: 'E-IAP',
      );
    }
  }

  /// Check if user has active subscription
  Future<bool> hasActiveSubscription() async {
    // Check local storage first
    final isPro = await _localStorage.getIsPro();

    if (!isPro) return false;

    // In production, verify with backend/store
    // For now, trust local storage
    return true;
  }

  /// Cancel subscription (redirect to store)
  Future<void> cancelSubscription() async {
    // Subscriptions are managed through the app store
    // We can only provide instructions to the user
    throw const AppException(
      message:
          'To cancel your subscription, go to your device App Store settings',
      code: 'E-IAP',
    );
  }

  /// Get product details by ID
  ProductDetails? getProduct(String productId) {
    try {
      return _products.firstWhere((p) => p.id == productId);
    } catch (e) {
      return null;
    }
  }

  /// Get monthly product
  ProductDetails? get monthlyProduct => getProduct(IapProductIds.proMonthly);

  /// Get yearly product
  ProductDetails? get yearlyProduct => getProduct(IapProductIds.proYearly);

  /// Dispose
  void dispose() {
    _subscription?.cancel();
  }
}

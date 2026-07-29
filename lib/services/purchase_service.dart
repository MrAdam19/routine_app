import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gère le déblocage unique à 5$ (pas d'abonnement, un seul achat
/// non-consommable via le Play Store).
///
/// L'entitlement débloqué est mis en cache localement (SharedPreferences)
/// pour un accès instantané et hors-ligne, cohérent avec le principe
/// "stockage local uniquement". Limite acceptée pour une app à 5$ : sans
/// validation serveur du reçu, un utilisateur qui modifie manuellement le
/// stockage de l'app pourrait se débloquer sans payer. Le risque/coût de
/// développer une validation serveur pour un produit à ce prix ne le
/// justifie pas — voir README.
class PurchaseService extends ChangeNotifier {
  static const String unlockProductId = 'unlock_full_version';
  static const String _unlockedPrefsKey = 'unlocked';

  // `late` : un initialiseur non-`late` s'exécuterait pour TOUT
  // constructeur, y compris [PurchaseService.forTesting]. Or accéder à
  // `InAppPurchase.instance` enregistre aussitôt la plateforme Android et
  // démarre une vraie connexion au BillingClient — ce qui bloque
  // indéfiniment sous `flutter test`, faute d'implémentation de ce canal.
  // En `late`, ça ne s'exécute qu'au premier accès, donc jamais tant que
  // `init()`/`buy()`/`restorePurchases()` ne sont pas appelées.
  late final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  bool _isUnlocked = false;
  bool get isUnlocked => _isUnlocked;

  bool _storeAvailable = false;
  bool get storeAvailable => _storeAvailable;

  ProductDetails? _product;
  ProductDetails? get product => _product;

  String? _lastError;
  String? get lastError => _lastError;

  PurchaseService();

  /// Constructeur réservé aux tests widgets : simule l'état "débloqué" sans
  /// jamais appeler [init]. `init()` interroge le vrai canal de plateforme
  /// in_app_purchase (BillingClient côté Android), qui n'a pas
  /// d'implémentation sous `flutter test` et y reste bloqué indéfiniment
  /// au lieu d'échouer proprement — d'où l'intérêt de ce constructeur pour
  /// tester les écrans sans jamais toucher à `init()`.
  @visibleForTesting
  PurchaseService.forTesting({bool isUnlocked = false}) : _isUnlocked = isUnlocked;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isUnlocked = prefs.getBool(_unlockedPrefsKey) ?? false;

    _storeAvailable = await _iap.isAvailable();
    if (_storeAvailable) {
      _subscription = _iap.purchaseStream.listen(
        _onPurchaseUpdate,
        onError: (Object error) {
          _lastError = error.toString();
          notifyListeners();
        },
      );

      final response = await _iap.queryProductDetails({unlockProductId});
      if (response.productDetails.isNotEmpty) {
        _product = response.productDetails.first;
      }
    }
    notifyListeners();
  }

  Future<void> buy() async {
    final product = _product;
    if (product == null) return;
    final purchaseParam = PurchaseParam(productDetails: product);
    await _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> restorePurchases() async {
    if (!_storeAvailable) return;
    await _iap.restorePurchases();
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != unlockProductId) continue;

      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _persistUnlocked();
          break;
        case PurchaseStatus.error:
          _lastError = purchase.error?.message;
          break;
        case PurchaseStatus.pending:
        case PurchaseStatus.canceled:
          break;
      }

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
    notifyListeners();
  }

  Future<void> _persistUnlocked() async {
    _isUnlocked = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_unlockedPrefsKey, true);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

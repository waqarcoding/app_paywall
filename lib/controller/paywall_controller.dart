import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
class PaywallController extends GetxController {

  // Now these are normal variables, set later by the page
  List<String> productIds = [];
  String appleApiKey = '';
  String googleApiKey = '';
  String entitlementID = '';

  // Reactive state
  final RxList<dynamic> offers = <dynamic>[].obs;
  final RxBool loading = false.obs;
  final RxBool loadError = false.obs;
  final RxInt selectedPackageIndex = 0.obs;
  final RxBool isPro = false.obs;
  final RxBool isOneTimePurchase = false.obs;

  @override
  void onInit() {
  initializeRevenueCat();
  super.onInit();
  }

  @override
  void onReady() {
  fetchOffers();
  super.onReady();
  }

  void selectPackage(int index) {
    selectedPackageIndex.value = index;


    final offer = offers[index];

    if (offer is LocalStoreProduct) {
      print(offer.toJson()); // fallback product
    } else if (offer is StoreProduct) {
      print({
        "identifier": offer.identifier,
        "title": offer.title,
        "description": offer.description,
        "priceString": offer.priceString,
        "price": offer.price,
        "currencyCode": offer.currencyCode,
        "subscriptionPeriod": offer.subscriptionPeriod,
      }); // manual JSON map for StoreProduct
    }
  }
  // Hardcoded fallback offers
  final List<Map<String, String>> hardcoded = [
    {
      "id": "yearly_plan",
      "title": "Yearly Plan",
      "description": "Includes 5000 credits",
      "price": "99.99",
      "priceString": "\$99.99",
      "currencyCode": "USD",
      "period": "P1Y",
    },
    {
      "id": "monthly_plan",
      "title": "Monthly Plan",
      "description": "Includes 750 credits",
      "price": "14.99",
      "priceString": "\$14.99",
      "currencyCode": "USD",
      "period": "P1M",
    },
    {
      "id": "weekly_plan",
      "title": "Weekly Plan",
      "description": "Includes 250 credits",
      "price": "4.99",
      "priceString": "\$4.99",
      "currencyCode": "USD",
      "period": "P1W",
    },
  ];

  /// Fetch offers from RevenueCat; fallback to local JSON if failed
  Future<void> fetchOffers() async {
    loading.value = true;
    loadError.value = false;

    try {


      final products = await Purchases.getProducts( productIds  );
      if (products.isNotEmpty) {
        offers.assignAll(products);
        print("✅ Products fetched directly");
      } else {
        print("❌ Product fetch failed loading fallback offers...");
        _loadFallback();
        loadError.value = true;
      }
    } catch (e) {
      print("❌ Product fetch failed: $e");
      _loadFallback();
      loadError.value = true;
    } finally {
      loading.value = false;
    }
  }


  /// Converts hardcoded list to LocalStoreProduct
  void _loadFallback() {
    final fallback = hardcoded.map((item) {

      return LocalStoreProduct(
        identifier: item["id"]!,
        title: item["title"]!,
        description: item["description"]!,
        priceString: item["priceString"]!,
        price: double.tryParse(item["price"] ?? "0") ?? 0.0,
        currencyCode: item["currencyCode"] ?? "USD",
        subscriptionPeriod: item["period"]!,
      );
    }).toList();

    offers.assignAll(fallback);
    print("️✅ fallback offers found");

  }

  /// Handle purchase
  Future<void> handlePurchase(BuildContext context) async {
    if (offers.isEmpty) return;

    final selected = offers[selectedPackageIndex.value];

    try {
      if (selected is StoreProduct) {
        final purchaserInfo =
        await Purchases.purchaseProduct(selected.identifier);

        final hasPro =
        purchaserInfo.entitlements.active.containsKey(entitlementID);

        if (hasPro) {
          isPro.value = true;
          Get.snackbar("Success", "Pro unlocked 🎉");
        }
      } else {
        Get.snackbar(
          "Unavailable",
          "Live products not available right now",
        );
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }
  }


  /// Restore purchases
  Future<void> restorePurchases(BuildContext context) async {
    try {
      final info = await Purchases.restorePurchases();
      isPro.value = info.entitlements.active.containsKey(entitlementID);
      Get.snackbar("Restored", "Purchases restored successfully");
    } catch (e) {
      Get.snackbar("Error", "Failed to restore purchases");
    }
  }


  Future<void> initializeRevenueCat() async {
    print("init");


    await Purchases.configure(PurchasesConfiguration( Platform.isIOS?appleApiKey:googleApiKey));
    CustomerInfo customerInfo = await Purchases.getCustomerInfo();
    final hasPro = customerInfo.entitlements.active.containsKey(entitlementID);



    print("IsPro User:"+hasPro.toString());

    isPro.value=hasPro; //assign pro user or not
    print("RevenueCat Initialized Success");
    fetchOffers();



  }


}




/// A fallback structure that mimics RevenueCat's StoreProduct
class LocalStoreProduct {
  final String identifier;
  final String title;
  final String description;
  final String priceString;
  final double price;
  final String currencyCode;
  final String subscriptionPeriod;

  LocalStoreProduct({
    required this.identifier,
    required this.title,
    required this.description,
    required this.priceString,
    required this.price,
    required this.currencyCode,
    required this.subscriptionPeriod,
  });

  // ✅ Add this
  @override
  String toString() {
    return 'LocalStoreProduct{identifier: $identifier, title: $title, description: $description, priceString: $priceString, price: $price, currencyCode: $currencyCode, subscriptionPeriod: $subscriptionPeriod}';
  }

  // Optional: convert to JSON
  Map<String, dynamic> toJson() => {
    'identifier': identifier,
    'title': title,
    'description': description,
    'priceString': priceString,
    'price': price,
    'currencyCode': currencyCode,
    'subscriptionPeriod': subscriptionPeriod,
  };
}

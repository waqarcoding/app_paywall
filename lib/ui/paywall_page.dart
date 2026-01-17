import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/models/store_product_wrapper.dart';
import '../controller/paywall_controller.dart';

class PaywallPage extends StatelessWidget {
  final Color primaryColor;
  final Color surface;
  final Color onSurface;

  // RevenueCat constants
  final List<String> productIds;
  final String appleApiKey;
  final String googleApiKey;
  final String entitlementID;

  PaywallPage({
    Key? key,
    Color? primaryColor,
    Color? surface,
    Color? onSurface,
    this.productIds = const [],
    this.appleApiKey = '',
    this.googleApiKey = '',
    this.entitlementID = '',
  })  : primaryColor = primaryColor ?? Colors.blue,
        surface = surface ?? Colors.grey.shade200,
        onSurface = onSurface ?? Colors.black,
        super(key: key) {
    // Ensure controller exists
    final controller = Get.put(PaywallController());

    // Set RevenueCat constants directly in controller
    controller.productIds = productIds;
    controller.appleApiKey = appleApiKey;
    controller.googleApiKey = googleApiKey;
    controller.entitlementID = entitlementID;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PaywallController>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Obx(() {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              _topImageCard(context),
              const SizedBox(height: 20),
              controller.loadError.value
                  ? const Text(
                "⚠️ Failed to load live offers — showing fallback prices.",
                style: TextStyle(color: Colors.orangeAccent),
              )
                  : const SizedBox(),
              controller.loading.value
                  ? const Center(child: CircularProgressIndicator())
                  : _offerList(),
              const SizedBox(height: 30),
              _footerSection(),
            ],
          ),
        );
      }),
    );
  }

  Widget _topImageCard(BuildContext context) {
    return Stack(
      alignment: Alignment.topRight,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.asset(
            "assets/images/paywallimg.png",
            height: 200,
            width: double.infinity,
            fit: BoxFit.fill,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close, color: Colors.white, size: 28),
          onPressed: () => Get.back(),
        ),
      ],
    );
  }

  Widget _offerList() {
    final controller = Get.find<PaywallController>();

    return Obx(() {
      final offers = controller.offers;

      if (offers.isEmpty) {
        return controller.loading.value
            ? const Center(child: CircularProgressIndicator())
            : const SizedBox();
      }

      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: offers.length,
        itemBuilder: (context, index) {
          final offer = offers[index];

          return Obx(() {
            final isSelected = controller.selectedPackageIndex.value == index;

            final title = (offer is StoreProduct)
                ? offer.title
                : (offer as LocalStoreProduct).title;

            final description = (offer is StoreProduct)
                ? offer.description
                : (offer as LocalStoreProduct).description;

            final priceString = (offer is StoreProduct)
                ? offer.priceString
                : (offer as LocalStoreProduct).priceString;

            final period = (offer is StoreProduct)
                ? offer.subscriptionPeriod
                : (offer as LocalStoreProduct).subscriptionPeriod;

            return GestureDetector(
              onTap: () => controller.selectPackage(index),
              child: Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 60,
                    margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? primaryColor : surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? Colors.white : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              size: 20,
                              color: isSelected ? Colors.white : onSurface,
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 170,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.white : onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    description,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color:
                                      isSelected ? Colors.white70 : onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Text(
                          "$priceString ${_periodText(period!)}",
                          style: TextStyle(
                            fontSize: 14,
                            color: isSelected ? Colors.white : onSurface,
                            fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (period == "P1Y")
                    Positioned(
                      right: 24,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Save 80%',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          });
        },
      );
    });
  }

  String _periodText(String period) {
    switch (period) {
      case "P1Y":
        return "/Year";
      case "P1M":
        return "/Month";
      default:
        return "/Week";
    }
  }

  Widget _footerSection() {
    final controller = Get.find<PaywallController>();

    return Column(
      children: [
        const SizedBox(height: 16),
        AnimatedContinueButton(
          onTap: () async => await controller.handlePurchase(Get.context!),
          brand: primaryColor,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton(
              onPressed: () {},
              child: const Text("Privacy Policy"),
            ),
            TextButton(
              onPressed: () async => await controller.restorePurchases(Get.context!),
              child: const Text("Restore"),
            ),
            TextButton(
              onPressed: () {},
              child: const Text("Terms of Use"),
            ),
          ],
        ),
      ],
    );
  }
}

class AnimatedContinueButton extends StatefulWidget {
  final VoidCallback onTap;
  final Color brand;

  const AnimatedContinueButton(
      {Key? key, required this.onTap, required this.brand})
      : super(key: key);

  @override
  State<AnimatedContinueButton> createState() => _AnimatedContinueButtonState();
}

class _AnimatedContinueButtonState extends State<AnimatedContinueButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _translateAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scaleAnim = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _translateAnim = Tween<double>(begin: 0, end: -5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _translateAnim.value),
          child: Transform.scale(
            scale: _scaleAnim.value,
            child: child,
          ),
        );
      },
      child: InkWell(
        splashColor: Colors.transparent,
        onTap: widget.onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 30),
          height: 55,
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [widget.brand, widget.brand.withOpacity(0.7)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text(
                "Continue",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2),
              Text(
                "Auto Renewal, Cancel Anytime",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

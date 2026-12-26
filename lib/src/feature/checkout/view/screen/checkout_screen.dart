import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:e_commerce_elect/src/core/model/shop_product.dart';
import 'package:e_commerce_elect/src/core/network/api_error.dart';
import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/checkout/model/demo_payment.dart';
import 'package:e_commerce_elect/src/feature/checkout/view/widget/order_confirmation.dart';
import 'package:e_commerce_elect/src/feature/checkout/view/widget/outcome_icon.dart';
import 'package:e_commerce_elect/src/feature/checkout/view/widget/payment_fields.dart';
import 'package:e_commerce_elect/src/feature/checkout/view/widget/payment_option.dart';
import 'package:e_commerce_elect/src/feature/orders/model/receipt_model.dart';
import 'package:e_commerce_elect/src/feature/orders/view/widget/order_summary.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  PaymentMethod method = PaymentMethod.cash;
  String? error;
  Receipt? receipt;
  final address = GlobalKey<FormFieldState<String>>();
  var fields = GlobalKey<PaymentFieldsState>();
  final form = GlobalKey<FormState>();
  final errorAnchor = GlobalKey();
  final scroll = ScrollController();
  bool confirming = false;

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void reveal(GlobalKey? key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = key?.currentContext;
      if (mounted && target != null) {
        Scrollable.ensureVisible(
          target,
          alignment: .4,
          duration: const Duration(milliseconds: 200),
        );
      }
    });
  }

  void clearError() {
    if (error != null) setState(() => error = null);
  }

  Future<void> pay(ShopCubit shop) async {
    if (shop.working || confirming || receipt != null) return;
    FocusScope.of(context).unfocus();
    clearError();
    if (!form.currentState!.validate()) {
      reveal(
        address.currentState!.hasError ? address : fields.currentState?.invalid,
      );
      return;
    }
    final attempt = method == PaymentMethod.cash
        ? const DemoPayment.cash()
        : fields.currentState!.payment;
    if (method == PaymentMethod.wallet) {
      confirming = true;
      final accept = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.account_balance_wallet_outlined),
          title: const Text('Confirm wallet payment'),
          content: Text(
            'Simulate paying ${money(shop.total)} from your demo wallet? No money or messages will be sent.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm payment'),
            ),
          ],
        ),
      );
      confirming = false;
      if (!mounted || accept != true) return;
    }
    try {
      final result = await shop.checkout(payment: attempt);
      if (!mounted) return;
      setState(() => receipt = result);
      if (scroll.hasClients) scroll.jumpTo(0);
    } catch (e) {
      if (!mounted) return;
      fields.currentState?.clearCode();
      setState(() => error = explain(e));
      reveal(errorAnchor);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopCubit>();
    if (shop.user == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Sign in to continue.')),
      );
    }
    final order = receipt;
    final cash = method == PaymentMethod.cash;
    final total = money(shop.total);
    const gap = SizedBox(height: 16);
    const heading = TextStyle(
      fontSize: 21,
      fontWeight: FontWeight.bold,
      letterSpacing: -.5,
    );
    return PopScope(
      canPop: !shop.working,
      child: Scaffold(
        appBar: AppBar(title: Text(order == null ? 'Checkout' : 'Receipt')),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: SingleChildScrollView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                child: order != null
                    ? OrderConfirmation(order)
                    : Form(
                        key: form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text('Delivery', style: heading),
                            const SizedBox(height: 10),
                            TextFormField(
                              key: address,
                              enabled: !shop.working,
                              autofillHints: null,
                              decoration: const InputDecoration(
                                labelText: 'Demo delivery address',
                                hintText: '12 Garden St, Mansoura',
                                prefixIcon: Icon(Icons.location_on_outlined),
                              ),
                              validator: (s) => (s?.trim().length ?? 0) < 5
                                  ? 'Enter a sample address'
                                  : null,
                            ),
                            gap,
                            Glass(child: OrderSummary(shop.bag)),
                            gap,
                            const Text('Payment method', style: heading),
                            const SizedBox(height: 6),
                            const Text(
                              'Simulation only. Never enter real payment details. No charge or delivery.',
                              style: TextStyle(color: mist),
                            ),
                            gap,
                            for (final item in PaymentMethod.values)
                              PaymentOption(
                                item,
                                method: method,
                                enabled: !shop.working,
                                onSelect: (item) => setState(() {
                                  method = item;
                                  fields = GlobalKey<PaymentFieldsState>();
                                  error = null;
                                }),
                              ),
                            if (!cash) ...[
                              const SizedBox(height: 6),
                              KeyedSubtree(
                                key: ValueKey(method),
                                child: PaymentFields(
                                  method,
                                  key: fields,
                                  enabled: !shop.working,
                                  changed: clearError,
                                ),
                              ),
                            ],
                            gap,
                            if (error != null)
                              Semantics(
                                key: errorAnchor,
                                liveRegion: true,
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: Row(
                                    children: [
                                      const OutcomeIcon(success: false),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          error!,
                                          style: TextStyle(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.error,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            if (shop.cartError != null || shop.bag.isEmpty)
                              OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Return to bag'),
                              )
                            else
                              FilledButton(
                                onPressed: shop.working
                                    ? null
                                    : () => pay(shop),
                                child: shop.working
                                    ? ProgressLabel(
                                        cash
                                            ? 'Placing order…'
                                            : 'Processing payment…',
                                      )
                                    : Text(
                                        cash
                                            ? 'Place order · $total'
                                            : 'Pay $total · Demo',
                                        textAlign: TextAlign.center,
                                      ),
                              ),
                            const SizedBox(height: 9),
                            Text(
                              cash
                                  ? 'Amount due on delivery. Placing the order clears your bag.'
                                  : 'Your bag is cleared only on a successful order.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: mist, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:e_commerce_elect/src/core/widget/validat.dart';

enum PaymentMethod {
  cash('Cash on delivery'),
  card('Credit or debit card'),
  wallet('Mobile wallet');

  const PaymentMethod(this.label);
  final String label;
  String get status => this == cash ? 'Due on delivery' : 'Paid in simulation';
}

/// Only a short-lived demo decision leaves the checkout form. Never persist
/// card fields, phone, address or verification codes with an order.
class DemoPayment {
  const DemoPayment.cash() : method = PaymentMethod.cash, rejected = false;
  const DemoPayment._(this.method, this.rejected);
  final PaymentMethod method;
  final bool rejected;

  static const cardNumber = '4242424242424242';
  static const otherCard = '4000000000000002';
  static const walletNumber = '01000000000';
  static const otherWallet = '01000000001';

  static String digits(String s) => s
      .replaceAllMapped(
        RegExp(r'[٠-٩۰-۹]'),
        (m) => (m[0]!.codeUnitAt(0) & 15).toString(),
      )
      .replaceAll(RegExp(r'[\s-]'), '');
  static String? checkCard(String? number) =>
      [cardNumber, otherCard].contains(digits(number ?? ''))
      ? null
      : 'Use a demo card shown above.';
  static String? checkHolder(String? name) =>
      RegExp(
        r"^[a-zA-Z\u0621-\u063A\u0641-\u064A][a-zA-Z\u0621-\u063A\u0641-\u064A .'-]{1,39}$",
      ).hasMatch(name?.trim() ?? '')
      ? null
      : 'Enter a test name.';
  static String? checkExpiry(String? value, {DateTime? now}) {
    final match = RegExp(
      r'^(0[1-9]|1[0-2])/(\d{2})$',
    ).firstMatch(digits(value ?? ''));
    if (match == null) return 'Use MM/YY.';
    final today = now ?? DateTime.now();
    final month = int.parse(match[1]!);
    final year = 2000 + int.parse(match[2]!);
    return year < today.year || (year == today.year && month < today.month)
        ? 'Card expired.'
        : null;
  }

  static String? checkCode(String? value) =>
      digits(value ?? '') == '123' ? null : 'Use 123.';
  static String? checkWallet(String? number) =>
      [walletNumber, otherWallet].contains(MyValidators.mobile(number ?? ''))
      ? null
      : 'Use a demo wallet shown above.';

  factory DemoPayment.card({
    required String number,
    required String holder,
    required String expiry,
    required String code,
  }) {
    if (checkCard(number) != null ||
        checkHolder(holder) != null ||
        checkExpiry(expiry) != null ||
        checkCode(code) != null) {
      throw const FormatException('Invalid test card');
    }
    return DemoPayment._(PaymentMethod.card, digits(number) == otherCard);
  }
  factory DemoPayment.wallet(String mobile) {
    if (checkWallet(mobile) != null) {
      throw const FormatException('Invalid test wallet');
    }
    return DemoPayment._(
      PaymentMethod.wallet,
      MyValidators.mobile(mobile) == otherWallet,
    );
  }
}

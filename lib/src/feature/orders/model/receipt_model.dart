import 'package:e_commerce_elect/src/feature/cart/model/cart_model.dart';
import 'package:e_commerce_elect/src/feature/checkout/model/demo_payment.dart';

class Receipt {
  Receipt(this.id, this.lines, this.date, {this.method = PaymentMethod.card});
  final PaymentMethod method;
  String get paymentLabel => '${method.label} · ${method.status}';
  final String id;
  final List<BagLine> lines;
  final DateTime date;
  num get total => lines.fold<num>(0, (sum, p) => sum + p.totalPrice);
  Map<String, dynamic> toJson() => {
    'id': id,
    'lines': lines,
    'date': date.toIso8601String(),
    'method': method.name,
  };
  factory Receipt.fromMap(Map<String, dynamic> m) => Receipt(
    m['id'],
    (m['lines'] as List).map((p) => BagLine.fromMap(p)).toList(),
    DateTime.parse(m['date']),
    // Earlier receipts were all simulated card payments.
    method:
        PaymentMethod.values
            .where((item) => item.name == m['method'])
            .firstOrNull ??
        PaymentMethod.card,
  );
}

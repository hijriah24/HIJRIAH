import 'product.dart';

class StoreOrder {
  StoreOrder({
    required Map<Product, int> items,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.paymentMethod,
    required this.createdAt,
    this.status = 'Sudah diproses',
  }) : items = Map.unmodifiable(items);

  final Map<Product, int> items;
  final String customerName;
  final String phone;
  final String address;
  final String paymentMethod;
  final DateTime createdAt;
  String status;

  int get total => items.entries.fold(
    0,
    (sum, entry) => sum + entry.key.price * entry.value,
  );
}

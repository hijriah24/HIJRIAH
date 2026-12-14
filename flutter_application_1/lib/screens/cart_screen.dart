import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../models/store_order.dart';
import 'order_confirmation_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({
    required this.items,
    required this.onChangeQuantity,
    required this.onContinueShopping,
    required this.onOrderConfirmed,
    required this.onOpenOrderHistory,
    super.key,
  });

  final Map<Product, int> items;
  final ValueChanged<MapEntry<Product, int>> onChangeQuantity;
  final VoidCallback onContinueShopping;
  final bool Function(StoreOrder) onOrderConfirmed;
  final VoidCallback onOpenOrderHistory;

  int get _total => items.entries.fold(
    0,
    (sum, entry) => sum + entry.key.price * entry.value,
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: items.isEmpty
          ? _EmptyCart(onContinueShopping: onContinueShopping)
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                    children: [
                      Text(
                        'Keranjang',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${items.length} pilihan untuk momen istimewa Anda',
                        style: const TextStyle(color: AppTheme.muted),
                      ),
                      const SizedBox(height: 20),
                      ...items.entries.map(
                        (entry) => _CartItem(
                          product: entry.key,
                          quantity: entry.value,
                          onQuantityChanged: (quantity) =>
                              onChangeQuantity(MapEntry(entry.key, quantity)),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: AppTheme.line)),
                  ),
                  child: Column(
                    children: [
                      _PriceLine(label: 'Subtotal', amount: _total),
                      const SizedBox(height: 8),
                      const Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Pengiriman',
                              style: TextStyle(color: AppTheme.muted),
                            ),
                          ),
                          Text(
                            'Dihitung saat checkout',
                            style: TextStyle(
                              color: AppTheme.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _PriceLine(
                        label: 'Total sementara',
                        amount: _total,
                        bold: true,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (context) => CheckoutScreen(
                                items: items,
                                onOrderConfirmed: onOrderConfirmed,
                                onOpenOrderHistory: onOpenOrderHistory,
                              ),
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.ink,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          child: const Text('Lanjut ke checkout'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.onContinueShopping});

  final VoidCallback onContinueShopping;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: const BoxDecoration(
                color: Color(0xFFF1E9D8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: AppTheme.deepGold,
                size: 34,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Keranjang masih kosong',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              'Temukan perhiasan istimewa untuk melengkapi momen Anda.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.muted, height: 1.5),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onContinueShopping,
              style: FilledButton.styleFrom(backgroundColor: AppTheme.ink),
              child: const Text('Jelajahi koleksi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItem extends StatelessWidget {
  const _CartItem({
    required this.product,
    required this.quantity,
    required this.onQuantityChanged,
  });

  final Product product;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.line),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              product.imageUrl,
              width: 76,
              height: 82,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 76,
                height: 82,
                color: const Color(0xFFF0ECE3),
                child: const Icon(Icons.auto_awesome, color: AppTheme.gold),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '${product.weight} g · ${product.purity}',
                  style: const TextStyle(color: AppTheme.muted, fontSize: 11),
                ),
                const SizedBox(height: 8),
                Text(
                  formatRupiah(product.price),
                  style: const TextStyle(
                    color: AppTheme.deepGold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              _QuantityButton(
                icon: Icons.remove,
                onTap: () => onQuantityChanged(quantity - 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 9),
                child: Text(
                  '$quantity',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              _QuantityButton(
                icon: Icons.add,
                onTap: () => onQuantityChanged(quantity + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 27,
        height: 27,
        decoration: BoxDecoration(
          color: AppTheme.canvas,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 15),
      ),
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    required this.items,
    required this.onOrderConfirmed,
    required this.onOpenOrderHistory,
    super.key,
  });

  final Map<Product, int> items;
  final bool Function(StoreOrder) onOrderConfirmed;
  final VoidCallback onOpenOrderHistory;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  String _paymentMethod = 'Transfer bank';

  int get _total => widget.items.entries.fold(
    0,
    (sum, entry) => sum + entry.key.price * entry.value,
  );

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const Text(
              'Informasi pengiriman',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 13),
            _CheckoutField(
              controller: _nameController,
              label: 'Nama lengkap',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 12),
            _CheckoutField(
              controller: _phoneController,
              label: 'Nomor telepon',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            _CheckoutField(
              controller: _addressController,
              label: 'Alamat pengiriman',
              icon: Icons.location_on_outlined,
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            const Text(
              'Metode pembayaran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _paymentMethod,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.payment),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Transfer bank',
                  child: Text('Transfer bank'),
                ),
                DropdownMenuItem(
                  value: 'Kartu kredit/debit',
                  child: Text('Kartu kredit/debit'),
                ),
                DropdownMenuItem(value: 'QRIS', child: Text('QRIS')),
                DropdownMenuItem(
                  value: 'COD',
                  child: Text('Bayar di tempat (COD)'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _paymentMethod = value);
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Ringkasan pesanan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...widget.items.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('${entry.key.name}  × ${entry.value}'),
                    ),
                    Text(formatRupiah(entry.key.price * entry.value)),
                  ],
                ),
              ),
            ),
            const Divider(height: 26),
            _PriceLine(label: 'Total pembayaran', amount: _total, bold: true),
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _confirmOrder,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.ink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text('Konfirmasi pesanan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmOrder() {
    if (!_formKey.currentState!.validate()) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle_outline, color: AppTheme.deepGold),
        title: const Text('Pesanan dikonfirmasi'),
        content: Text(
          'Terima kasih, ${_nameController.text}. Pesanan Anda akan diproses melalui $_paymentMethod.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              final order = StoreOrder(
                items: widget.items,
                customerName: _nameController.text.trim(),
                phone: _phoneController.text.trim(),
                address: _addressController.text.trim(),
                paymentMethod: _paymentMethod,
                createdAt: DateTime.now(),
              );
              final accepted = widget.onOrderConfirmed(order);
              Navigator.pop(context);
              if (!accepted) return;
              Navigator.of(this.context).pushReplacement<void, void>(
                MaterialPageRoute<void>(
                  builder: (context) => OrderConfirmationScreen(
                    order: order,
                    onOpenOrderHistory: widget.onOpenOrderHistory,
                  ),
                ),
              );
            },
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }
}

class _CheckoutField extends StatelessWidget {
  const _CheckoutField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        alignLabelWithHint: maxLines > 1,
      ),
      validator: (value) =>
          value == null || value.trim().isEmpty ? '$label wajib diisi' : null,
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({
    required this.label,
    required this.amount,
    this.bold = false,
  });

  final String label;
  final int amount;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: bold ? AppTheme.ink : AppTheme.muted,
              fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
              fontSize: bold ? 15 : 14,
            ),
          ),
        ),
        Text(
          formatRupiah(amount),
          style: TextStyle(
            color: bold ? AppTheme.deepGold : AppTheme.ink,
            fontWeight: FontWeight.w700,
            fontSize: bold ? 16 : 14,
          ),
        ),
      ],
    );
  }
}

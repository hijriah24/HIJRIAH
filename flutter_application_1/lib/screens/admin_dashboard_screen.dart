import 'package:material_ui/material_ui.dart';

import '../data/products.dart';
import '../models/product.dart';
import '../models/store_order.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({
    required this.orders,
    required this.productCount,
    required this.onCompleteOrder,
    required this.stock,
    required this.onAdjustStock,
    super.key,
  });

  final List<StoreOrder> orders;
  final int productCount;
  final ValueChanged<StoreOrder> onCompleteOrder;
  final Map<Product, int> stock;
  final int Function(Product product, int change) onAdjustStock;

  int get _revenue => orders.fold(0, (sum, order) => sum + order.total);

  int get _customerCount {
    final names = orders.map((order) => order.customerName).toSet();
    return names.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard admin')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.ink,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.gold,
                  child: Icon(Icons.admin_panel_settings, color: Colors.white),
                ),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Admin Hijriah',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Ringkasan operasional toko',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              _StatCard(
                icon: Icons.receipt_long_outlined,
                label: 'Pesanan',
                value: '${orders.length}',
                color: const Color(0xFFB88A3B),
                onTap: () => _showOrders(context),
              ),
              _StatCard(
                icon: Icons.inventory_2_outlined,
                label: 'Produk',
                value: '$productCount',
                color: const Color(0xFF8F6826),
                onTap: () => _showProducts(context),
              ),
              _StatCard(
                icon: Icons.people_outline,
                label: 'Pelanggan',
                value: '$_customerCount',
                color: const Color(0xFF3D8056),
                onTap: () => _showCustomers(context),
              ),
              _StatCard(
                icon: Icons.payments_outlined,
                label: 'Pendapatan',
                value: formatRupiah(_revenue),
                color: const Color(0xFF5576A5),
                onTap: () => _showRevenue(context),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Pesanan terbaru',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (orders.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.line),
              ),
              child: const Text(
                'Belum ada pesanan masuk.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.muted),
              ),
            )
          else
            ...orders.asMap().entries.map(
              (entry) => _AdminOrderCard(
                order: entry.value,
                orderNumber: orders.length - entry.key,
                onComplete: () => onCompleteOrder(entry.value),
              ),
            ),
        ],
      ),
    );
  }

  void _showOrders(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _DetailSheet(
        title: 'Daftar pesanan',
        icon: Icons.receipt_long_outlined,
        child: orders.isEmpty
            ? const Text(
                'Belum ada pesanan masuk.',
                style: TextStyle(color: AppTheme.muted),
              )
            : Column(
                children: orders.asMap().entries.map((entry) {
                  final order = entry.value;
                  final number = orders.length - entry.key;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Pesanan #${number.toString().padLeft(3, '0')}',
                    ),
                    subtitle: Text('${order.customerName} - ${order.status}'),
                    trailing: Text(formatRupiah(order.total)),
                  );
                }).toList(),
              ),
      ),
    );
  }

  void _showProducts(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _DetailSheet(
        title: 'Daftar produk',
        icon: Icons.inventory_2_outlined,
        child: _InventoryList(stock: stock, onAdjustStock: onAdjustStock),
      ),
    );
  }

  void _showCustomers(BuildContext context) {
    final names = orders.map((order) => order.customerName).toSet().toList();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _DetailSheet(
        title: 'Daftar pelanggan',
        icon: Icons.people_outline,
        child: names.isEmpty
            ? const Text(
                'Belum ada pelanggan.',
                style: TextStyle(color: AppTheme.muted),
              )
            : Column(
                children: names
                    .map(
                      (name) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFF1E9D8),
                          child: Icon(
                            Icons.person_outline,
                            color: AppTheme.deepGold,
                          ),
                        ),
                        title: Text(name),
                      ),
                    )
                    .toList(),
              ),
      ),
    );
  }

  void _showRevenue(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _DetailSheet(
        title: 'Ringkasan pendapatan',
        icon: Icons.payments_outlined,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Total pendapatan',
              style: TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 6),
            Text(
              formatRupiah(_revenue),
              style: const TextStyle(
                color: AppTheme.deepGold,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Dari ${orders.length} pesanan',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _InventoryList extends StatefulWidget {
  const _InventoryList({required this.stock, required this.onAdjustStock});

  final Map<Product, int> stock;
  final int Function(Product product, int change) onAdjustStock;

  @override
  State<_InventoryList> createState() => _InventoryListState();
}

class _InventoryListState extends State<_InventoryList> {
  late final Map<Product, int> _stock = Map<Product, int>.of(widget.stock);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: products.map((product) {
        final quantity = _stock[product] ?? 0;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Stok: $quantity',
                      style: TextStyle(
                        color: quantity == 0
                            ? Colors.red.shade700
                            : AppTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Kurangi stok ${product.name}',
                onPressed: quantity == 0
                    ? null
                    : () => _updateStock(product, -1),
                icon: const Icon(Icons.remove_circle_outline),
                color: AppTheme.deepGold,
              ),
              IconButton(
                tooltip: 'Tambah stok ${product.name}',
                onPressed: () => _updateStock(product, 1),
                icon: const Icon(Icons.add_circle_outline),
                color: const Color(0xFF3D8056),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  void _updateStock(Product product, int change) {
    final updatedQuantity = widget.onAdjustStock(product, change);
    setState(() => _stock[product] = updatedQuantity);
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 22),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(color: AppTheme.muted, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailSheet extends StatelessWidget {
  const _DetailSheet({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Icon(icon, color: AppTheme.deepGold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _AdminOrderCard extends StatefulWidget {
  const _AdminOrderCard({
    required this.order,
    required this.orderNumber,
    required this.onComplete,
  });

  final StoreOrder order;
  final int orderNumber;
  final VoidCallback onComplete;

  @override
  State<_AdminOrderCard> createState() => _AdminOrderCardState();
}

class _AdminOrderCardState extends State<_AdminOrderCard> {
  @override
  Widget build(BuildContext context) {
    final date = widget.order.createdAt.toLocal();
    final dateLabel =
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pesanan #${widget.orderNumber.toString().padLeft(3, '0')}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1E9D8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.order.status,
                  style: TextStyle(
                    color: widget.order.status == 'Selesai diproses'
                        ? const Color(0xFF5576A5)
                        : const Color(0xFF3D8056),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.order.customerName} - $dateLabel',
            style: const TextStyle(color: AppTheme.muted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${widget.order.items.values.fold(0, (sum, quantity) => sum + quantity)} produk',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              Text(
                formatRupiah(widget.order.total),
                style: const TextStyle(
                  color: AppTheme.deepGold,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Divider(height: 18),
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 18,
                color: AppTheme.deepGold,
              ),
              const SizedBox(width: 8),
              const Text(
                'Pembayaran:',
                style: TextStyle(color: AppTheme.muted, fontSize: 12),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.order.paymentMethod,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: widget.order.status == 'Selesai diproses'
                  ? null
                  : () {
                      setState(() {
                        widget.order.status = 'Selesai diproses';
                      });
                      widget.onComplete();
                    },
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: Text(
                widget.order.status == 'Selesai diproses'
                    ? 'Pesanan selesai'
                    : 'Selesaikan pesanan',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

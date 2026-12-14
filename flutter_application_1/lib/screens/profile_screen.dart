import 'package:material_ui/material_ui.dart';

import '../models/store_order.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    required this.orders,
    required this.isAdmin,
    required this.onToggleAdmin,
    required this.onOpenAdminDashboard,
    super.key,
  });

  final List<StoreOrder> orders;
  final bool isAdmin;
  final VoidCallback onToggleAdmin;
  final VoidCallback onOpenAdminDashboard;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil saya')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.ink,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTheme.gold,
                  child: Icon(
                    isAdmin ? Icons.admin_panel_settings : Icons.person_outline,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAdmin ? 'Mode administrator' : 'Selamat datang',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isAdmin ? 'Admin Hijriah' : 'Pelanggan Hijriah',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          if (isAdmin)
            _ProfileOption(
              icon: Icons.dashboard_outlined,
              title: 'Dashboard admin',
              onTap: onOpenAdminDashboard,
            ),
          _ProfileOption(
            icon: isAdmin
                ? Icons.logout_outlined
                : Icons.admin_panel_settings_outlined,
            title: isAdmin ? 'Keluar dari mode admin' : 'Masuk sebagai admin',
            onTap: onToggleAdmin,
          ),
          _ProfileOption(
            icon: Icons.receipt_long_outlined,
            title: 'Pesanan saya',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute<void>(
                builder: (context) => OrdersScreen(orders: orders),
              ),
            ),
          ),
          const _ProfileOption(
            icon: Icons.favorite_border,
            title: 'Produk favorit',
          ),
          const _ProfileOption(
            icon: Icons.location_on_outlined,
            title: 'Alamat tersimpan',
          ),
          const _ProfileOption(icon: Icons.help_outline, title: 'Bantuan'),
        ],
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  const _ProfileOption({required this.icon, required this.title, this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon, color: AppTheme.deepGold),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.muted),
      onTap: onTap,
    );
  }
}

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({required this.orders, super.key});

  final List<StoreOrder> orders;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan saya')),
      body: orders.isEmpty
          ? const _EmptyOrders()
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  '${orders.length} pesanan',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 14),
                ...orders.asMap().entries.map(
                  (entry) => _OrderCard(
                    order: entry.value,
                    orderNumber: orders.length - entry.key,
                  ),
                ),
              ],
            ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 54,
              color: AppTheme.gold,
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada pesanan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pesanan yang sudah dikonfirmasi akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.muted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.orderNumber});

  final StoreOrder order;
  final int orderNumber;

  @override
  Widget build(BuildContext context) {
    final date = order.createdAt.toLocal();
    final dateLabel =
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
                  'Pesanan #${orderNumber.toString().padLeft(3, '0')}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1E9D8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(
                    color: order.status == 'Selesai diproses'
                        ? const Color(0xFF5576A5)
                        : const Color(0xFF3D8056),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(dateLabel, style: const TextStyle(color: AppTheme.muted)),
          const Divider(height: 22),
          ...order.items.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(child: Text('${entry.key.name} × ${entry.value}')),
                  Text(formatRupiah(entry.key.price * entry.value)),
                ],
              ),
            ),
          ),
          const Divider(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                formatRupiah(order.total),
                style: const TextStyle(
                  color: AppTheme.deepGold,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${order.customerName} · ${order.paymentMethod}',
            style: const TextStyle(color: AppTheme.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../models/store_order.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({
    required this.order,
    required this.onOpenOrderHistory,
    super.key,
  });

  final StoreOrder order;
  final VoidCallback onOpenOrderHistory;

  String get _paymentInstructions => switch (order.paymentMethod) {
    'Transfer bank' => 'Toko akan mengirimkan detail rekening resmi untuk menyelesaikan pembayaran.',
    'Kartu kredit/debit' =>
      'Pembayaran kartu akan mengikuti instruksi dari penyedia pembayaran.',
    'QRIS' => 'Kode QR pembayaran akan tersedia setelah pesanan diproses.',
    'COD' => 'Siapkan pembayaran saat pesanan diterima.',
    _ => 'Toko akan menghubungi Anda untuk langkah pembayaran berikutnya.',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan berhasil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.line),
            ),
            child: const Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFFF1E9D8),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: AppTheme.deepGold,
                    size: 34,
                  ),
                ),
                SizedBox(height: 14),
                Text(
                  'Pesanan Anda telah dicatat',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 6),
                Text(
                  'Terima kasih telah berbelanja di Hijriah Gold House.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.muted, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F2E8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Metode pembayaran',
                  style: TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(Icons.payment, color: AppTheme.deepGold),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        order.paymentMethod,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  _paymentInstructions,
                  style: const TextStyle(color: AppTheme.ink, height: 1.5),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Pembayaran belum diproses secara online melalui aplikasi ini.',
                  style: TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ringkasan pesanan',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 12),
                ...order.items.entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('${entry.key.name} × ${entry.value}'),
                        ),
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
                        'Total pembayaran',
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
              ],
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: onOpenOrderHistory,
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('Lihat riwayat pemesanan'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.ink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kembali ke toko'),
            ),
          ),
        ],
      ),
    );
  }
}

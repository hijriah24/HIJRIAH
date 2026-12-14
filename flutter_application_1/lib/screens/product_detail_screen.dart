import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    required this.product,
    required this.stock,
    required this.onAddToCart,
    required this.onBuyNow,
    super.key,
  });

  final Product product;
  final int stock;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 370,
            pinned: true,
            backgroundColor: Colors.white,
            foregroundColor: AppTheme.ink,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                product.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xFFF0ECE3),
                  child: const Icon(
                    Icons.auto_awesome,
                    size: 64,
                    color: AppTheme.gold,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 130),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        product.category.toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.deepGold,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.star, color: AppTheme.gold, size: 17),
                      const SizedBox(width: 4),
                      const Text(
                        '4.9  (24 ulasan)',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    formatRupiah(product.price),
                    style: const TextStyle(
                      color: AppTheme.deepGold,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 19),
                  const Divider(color: AppTheme.line),
                  const SizedBox(height: 14),
                  const Text(
                    'Detail produk',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _DetailAttribute(
                        label: 'Berat',
                        value: '${product.weight} gram',
                      ),
                      const SizedBox(width: 12),
                      _DetailAttribute(label: 'Kadar', value: product.purity),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F7F1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          stock > 0
                              ? Icons.verified_outlined
                              : Icons.remove_shopping_cart_outlined,
                          color: stock > 0
                              ? const Color(0xFF4F8059)
                              : Colors.red,
                          size: 20,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            stock > 0
                                ? 'Stok tersedia: $stock · Sertifikat keaslian disertakan'
                                : 'Stok habis · Sertifikat keaslian disertakan',
                            style: TextStyle(
                              color: stock > 0
                                  ? const Color(0xFF426B4A)
                                  : Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppTheme.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: stock > 0
                      ? () {
                          onAddToCart();
                          Navigator.pop(context);
                        }
                      : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.deepGold,
                    minimumSize: const Size(0, 48),
                    side: const BorderSide(color: AppTheme.gold),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: const Text('Tambah ke keranjang'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: stock > 0
                      ? () {
                          onBuyNow();
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.ink,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: Text(stock > 0 ? 'Beli sekarang' : 'Stok habis'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailAttribute extends StatelessWidget {
  const _DetailAttribute({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppTheme.canvas,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppTheme.muted, fontSize: 11),
            ),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

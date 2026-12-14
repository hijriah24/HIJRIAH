import 'package:material_ui/material_ui.dart';

import '../data/products.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.onProductTap,
    required this.onAddToCart,
    required this.onBuyNow,
    required this.onOpenCart,
    required this.onOpenProfile,
    required this.stockFor,
    super.key,
  });

  final ValueChanged<Product> onProductTap;
  final ValueChanged<Product> onAddToCart;
  final ValueChanged<Product> onBuyNow;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenProfile;
  final int Function(Product product) stockFor;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _pageController = PageController(viewportFraction: .91);
  String _selectedCategory = 'Semua';
  String _query = '';
  int _slide = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleProducts = products.where((product) {
      final matchesCategory =
          _selectedCategory == 'Semua' || product.category == _selectedCategory;
      final search = _query.trim().toLowerCase();
      final matchesQuery =
          search.isEmpty ||
          product.name.toLowerCase().contains(search) ||
          product.category.toLowerCase().contains(search);
      return matchesCategory && matchesQuery;
    }).toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildHero()),
          SliverToBoxAdapter(child: _buildSearch()),
          SliverToBoxAdapter(child: _buildGoldPrice()),
          SliverToBoxAdapter(
            child: _sectionHeading(
              'Belanja berdasarkan kategori',
              'Lihat semua',
            ),
          ),
          SliverToBoxAdapter(child: _buildCategories()),
          SliverToBoxAdapter(
            child: _sectionHeading(
              'Koleksi pilihan',
              '${visibleProducts.length} produk',
            ),
          ),
          if (visibleProducts.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('Produk tidak ditemukan.')),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.crossAxisExtent > 650 ? 3 : 2;
                  return SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final product = visibleProducts[index];
                      final stock = widget.stockFor(product);
                      return ProductCard(
                        product: product,
                        stock: stock,
                        onTap: () => widget.onProductTap(product),
                        onAdd: () => widget.onAddToCart(product),
                        onBuyNow: () => widget.onBuyNow(product),
                      );
                    }, childCount: visibleProducts.length),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 14,
                      childAspectRatio: columns == 2
                          ? (constraints.crossAxisExtent < 340 ? .49 : .54)
                          : .67,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.ink,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.diamond_outlined, color: AppTheme.gold),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HIJRIAH',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  'GOLD HOUSE',
                  style: TextStyle(
                    color: AppTheme.deepGold,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.3,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Profil saya',
            onPressed: widget.onOpenProfile,
            icon: const Icon(Icons.person_outline_rounded),
          ),
          IconButton(
            tooltip: 'Keranjang',
            onPressed: widget.onOpenCart,
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    final slides = [
      _PromoSlide(
        eyebrow: 'MOMEN ISTIMEWA',
        title: 'Kilau yang\nbercerita.',
        caption: 'Temukan perhiasan untuk setiap kisah berharga.',
        label: 'Koleksi terbaru',
        image: 'https://images.unsplash.com/photo-1611652022419-a9419f74343d?auto=format&fit=crop&w=1200&q=85',
      ),
      _PromoSlide(
        eyebrow: 'PENAWARAN SPESIAL',
        title: 'Hadiahkan\nkeanggunan.',
        caption: 'Nikmati potongan hingga 15% untuk pilihan tertentu.',
        label: 'Diskon hingga 15%',
        image: 'https://images.unsplash.com/photo-1617038220319-276d3cfab638?auto=format&fit=crop&w=1200&q=85',
      ),
      _PromoSlide(
        eyebrow: 'INVESTASI BERARTI',
        title: 'Nilai indah,\nuntuk nanti.',
        caption: 'Emas batangan pilihan dengan sertifikat keaslian.',
        label: 'Lihat emas batangan',
        image: 'https://images.unsplash.com/photo-1610375461246-83df859d849d?auto=format&fit=crop&w=1200&q=85',
      ),
    ];
    return Column(
      children: [
        SizedBox(
          height: 210,
          child: PageView.builder(
            controller: _pageController,
            itemCount: slides.length,
            onPageChanged: (index) => setState(() => _slide = index),
            itemBuilder: (context, index) => _HeroCard(slide: slides[index]),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            slides.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _slide == index ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _slide == index ? AppTheme.deepGold : AppTheme.line,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGoldPrice() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 21, 20, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFF1E9D8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .75),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.show_chart, color: AppTheme.deepGold),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Harga emas hari ini',
                  style: TextStyle(fontSize: 11, color: AppTheme.muted),
                ),
                SizedBox(height: 3),
                Text(
                  'Rp1.285.000 / gram',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const Row(
            children: [
              Icon(Icons.arrow_upward, color: Color(0xFF3D8056), size: 15),
              Text(
                '0,8%',
                style: TextStyle(
                  color: Color(0xFF3D8056),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 0),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _query = value),
        decoration: InputDecoration(
          hintText: 'Cari cincin, kalung, emas batangan...',
          hintStyle: const TextStyle(color: AppTheme.muted, fontSize: 12),
          prefixIcon: const Icon(Icons.search, color: AppTheme.deepGold),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                  icon: const Icon(Icons.close, size: 19),
                ),
        ),
      ),
    );
  }

  Widget _sectionHeading(String title, String action) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 19, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            action,
            style: const TextStyle(
              color: AppTheme.deepGold,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    const items = [
      ('Cincin', Icons.circle_outlined),
      ('Gelang', Icons.radio_button_unchecked),
      ('Kalung', Icons.all_inclusive),
      ('Anting', Icons.auto_awesome),
      ('Emas Batangan', Icons.view_agenda_outlined),
    ];
    return SizedBox(
      height: 88,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final item = items[index];
          final selected = _selectedCategory == item.$1;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = selected ? 'Semua' : item.$1;
              });
            },
            child: SizedBox(
              width: 64,
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.ink : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected ? AppTheme.ink : AppTheme.line,
                      ),
                    ),
                    child: Icon(
                      item.$2,
                      color: selected ? AppTheme.gold : AppTheme.deepGold,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      color: selected ? AppTheme.deepGold : AppTheme.muted,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PromoSlide {
  const _PromoSlide({
    required this.eyebrow,
    required this.title,
    required this.caption,
    required this.label,
    required this.image,
  });

  final String eyebrow;
  final String title;
  final String caption;
  final String label;
  final String image;
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.slide});

  final _PromoSlide slide;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 18, right: 6),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppTheme.ink,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            slide.image,
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            errorBuilder: (context, error, stackTrace) => Container(
              color: const Color(0xFF3C3427),
              child: const Icon(
                Icons.auto_awesome,
                color: AppTheme.gold,
                size: 70,
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withValues(alpha: .84),
                  Colors.black.withValues(alpha: .56),
                  Colors.transparent,
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: const [0, .54, 1],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slide.eyebrow,
                  style: const TextStyle(
                    color: Color(0xFFE7C784),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                  ),
                ),
                const Spacer(),
                Text(
                  slide.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    height: 1.08,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                SizedBox(
                  width: 205,
                  child: Text(
                    slide.caption,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.gold,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    slide.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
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

import 'package:material_ui/material_ui.dart';

import '../data/products.dart';
import '../models/product.dart';
import '../models/store_order.dart';
import '../theme/app_theme.dart';
import 'admin_dashboard_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'information_screen.dart';
import 'product_detail_screen.dart';
import 'profile_screen.dart';

class StoreShell extends StatefulWidget {
  const StoreShell({super.key});

  @override
  State<StoreShell> createState() => _StoreShellState();
}

class _StoreShellState extends State<StoreShell> {
  int _selectedIndex = 0;
  bool _isAdmin = false;
  final Map<Product, int> _cartItems = {};
  final Map<Product, int> _stock = {
    for (final product in products)
      product: switch (product.id) {
        'ring-aurora' => 2,
        'necklace-luna' => 4,
        'bracelet-senja' => 1,
        'earrings-cahaya' => 3,
        'gold-bar-5g' => 6,
        'ring-sakura' => 5,
        _ => 1,
      },
  };
  final List<StoreOrder> _orders = [];

  int get _cartCount =>
      _cartItems.values.fold(0, (total, quantity) => total + quantity);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onProductTap: _openProduct,
        onAddToCart: _addToCart,
        onBuyNow: _quickBuy,
        onOpenCart: () => setState(() => _selectedIndex = 3),
        onOpenProfile: _openProfile,
        stockFor: _stockFor,
      ),
      const InformationScreen(isAbout: true),
      const InformationScreen(isAbout: false),
      CartScreen(
        items: Map<Product, int>.unmodifiable(_cartItems),
        onChangeQuantity: _changeQuantity,
        onContinueShopping: () => setState(() => _selectedIndex = 0),
        onOrderConfirmed: _recordOrder,
        onOpenOrderHistory: _openOrderHistory,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFF1E9D8),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'About',
          ),
          const NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Contact',
          ),
          NavigationDestination(
            icon: _CartNavIcon(count: _cartCount, selected: false),
            selectedIcon: _CartNavIcon(count: _cartCount, selected: true),
            label: 'Keranjang',
          ),
        ],
      ),
    );
  }

  void _openProduct(Product product) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (context) => ProductDetailScreen(
          product: product,
          onAddToCart: () => _addToCart(product),
          onBuyNow: () => _buyNow(product),
          stock: _stockFor(product),
        ),
      ),
    );
  }

  void _buyNow(Product product) {
    if (!_hasStock(product, 1)) return;
    Navigator.pop(context);
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (context) => CheckoutScreen(
          items: {product: 1},
          onOrderConfirmed: _recordOrder,
          onOpenOrderHistory: _openOrderHistory,
        ),
      ),
    );
  }

  void _quickBuy(Product product) {
    if (!_hasStock(product, 1)) return;
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (context) => CheckoutScreen(
          items: {product: 1},
          onOrderConfirmed: _recordOrder,
          onOpenOrderHistory: _openOrderHistory,
        ),
      ),
    );
  }

  void _openProfile() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (context) => ProfileScreen(
          orders: List<StoreOrder>.unmodifiable(_orders),
          isAdmin: _isAdmin,
          onToggleAdmin: () {
            setState(() => _isAdmin = !_isAdmin);
            Navigator.pop(context);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    _isAdmin
                        ? 'Mode admin diaktifkan'
                        : 'Kembali ke mode pelanggan',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
          onOpenAdminDashboard: () {
            Navigator.push<void>(
              context,
              MaterialPageRoute<void>(
                builder: (context) => AdminDashboardScreen(
                  orders: List<StoreOrder>.unmodifiable(_orders),
                  productCount: products.length,
                  onCompleteOrder: _completeOrder,
                  stock: Map<Product, int>.unmodifiable(_stock),
                  onAdjustStock: _adjustStock,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openOrderHistory() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (context) =>
            OrdersScreen(orders: List<StoreOrder>.unmodifiable(_orders)),
      ),
    );
  }

  bool _recordOrder(StoreOrder order) {
    final unavailable = order.items.entries.where(
      (entry) => entry.value > _stockFor(entry.key),
    );
    if (unavailable.isNotEmpty) {
      final names = unavailable.map((entry) => entry.key.name).join(', ');
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Stok tidak mencukupi: $names'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return false;
    }

    setState(() {
      for (final entry in order.items.entries) {
        _stock[entry.key] = _stockFor(entry.key) - entry.value;
      }
      _orders.insert(0, order);
      _cartItems.clear();
    });
    return true;
  }

  void _completeOrder(StoreOrder order) {
    setState(() {
      order.status = 'Selesai diproses';
    });
  }

  void _addToCart(Product product) {
    final nextQuantity = (_cartItems[product] ?? 0) + 1;
    if (!_hasStock(product, nextQuantity)) return;
    setState(() {
      _cartItems.update(product, (quantity) => quantity + 1, ifAbsent: () => 1);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} ditambahkan ke keranjang'),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Lihat',
            onPressed: () => setState(() => _selectedIndex = 3),
          ),
        ),
      );
  }

  void _changeQuantity(MapEntry<Product, int> change) {
    setState(() {
      if (change.value <= 0) {
        _cartItems.remove(change.key);
      } else if (change.value > _stockFor(change.key)) {
        _cartItems[change.key] = _stockFor(change.key);
      } else {
        _cartItems[change.key] = change.value;
      }
    });
  }

  int _stockFor(Product product) => _stock[product] ?? 0;

  bool _hasStock(Product product, int requestedQuantity) {
    if (requestedQuantity <= _stockFor(product)) return true;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _stockFor(product) == 0
                ? '${product.name} sedang habis'
                : 'Stok ${product.name} hanya tersisa ${_stockFor(product)}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    return false;
  }

  int _adjustStock(Product product, int change) {
    final updatedQuantity = (_stockFor(product) + change)
        .clamp(0, 999999)
        .toInt();
    setState(() => _stock[product] = updatedQuantity);
    return updatedQuantity;
  }
}

class _CartNavIcon extends StatelessWidget {
  const _CartNavIcon({required this.count, required this.selected});

  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            alignment: Alignment.center,
            child: Icon(
              selected ? Icons.shopping_bag : Icons.shopping_bag_outlined,
            ),
          ),
          if (count > 0)
            Positioned(
              right: -7,
              top: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.deepGold,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count > 9 ? '9+' : '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.weight,
    required this.purity,
    required this.price,
    required this.imageUrl,
    required this.description,
    this.promo,
    this.isNew = false,
  });

  final String id;
  final String name;
  final String category;
  final double weight;
  final String purity;
  final int price;
  final String imageUrl;
  final String description;
  final String? promo;
  final bool isNew;
}

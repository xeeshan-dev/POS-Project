class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String currency;
  final String? imageUrl;
  final String merchantId;
  final DateTime createdAt;
  final bool isActive;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    this.imageUrl,
    required this.merchantId,
    required this.createdAt,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'currency': currency,
      'imageUrl': imageUrl,
      'merchantId': merchantId,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive ? 1 : 0,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'].toDouble(),
      currency: json['currency'],
      imageUrl: json['imageUrl'],
      merchantId: json['merchantId'],
      createdAt: DateTime.parse(json['createdAt']),
      isActive: json['isActive'] == 1,
    );
  }
}

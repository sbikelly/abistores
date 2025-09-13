import 'product.dart';

class CartItem {
  final int productId;
  final String productName;
  final String productImageUrl;
  final double unitPrice;
  final int quantity;
  final String category;

  CartItem({
    required this.productId,
    required this.productName,
    required this.productImageUrl,
    required this.unitPrice,
    required this.quantity,
    required this.category,
  });

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      productId: map['product_id'],
      productName: map['product_name'],
      productImageUrl: map['product_image_url'],
      unitPrice: map['unit_price'].toDouble(),
      quantity: map['quantity'],
      category: map['category'],
    );
  }

  factory CartItem.fromProduct(Product product, int quantity) {
    return CartItem(
      productId: product.id!,
      productName: product.name,
      productImageUrl: product.imageUrl,
      unitPrice: product.price,
      quantity: quantity,
      category: product.category,
    );
  }

  @override
  int get hashCode => productId.hashCode;

  double get totalPrice => unitPrice * quantity;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem && other.productId == productId;
  }

  CartItem copyWith({
    int? productId,
    String? productName,
    String? productImageUrl,
    double? unitPrice,
    int? quantity,
    String? category,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productImageUrl: productImageUrl ?? this.productImageUrl,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'product_id': productId,
      'product_name': productName,
      'product_image_url': productImageUrl,
      'unit_price': unitPrice,
      'quantity': quantity,
      'category': category,
    };
  }

  @override
  String toString() {
    return 'CartItem(productName: $productName, quantity: $quantity, totalPrice: $totalPrice)';
  }
}

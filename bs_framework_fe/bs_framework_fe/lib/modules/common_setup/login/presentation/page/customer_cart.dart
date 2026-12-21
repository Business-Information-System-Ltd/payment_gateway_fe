
import 'package:flutter/foundation.dart';

class CustomerCartItem {
  final int id;
  final String name;
  final String category;
  final String imageUrl;
  final double price;
  final int stock;

  int quantity;

  CustomerCartItem({
    required this.id,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.price,
    required this.stock,
    this.quantity = 1,
  })  : assert(stock >= 0, 'Stock cannot be negative'),
        assert(price >= 0, 'Price cannot be negative'),
        assert(quantity >= 1, 'Quantity must be at least 1');
  
  double get subtotal => price * quantity;

  bool get canIncrease => quantity < stock;
}

class CustomerCart {
  CustomerCart._();

  static final CustomerCart instance = CustomerCart._();

  final ValueNotifier<List<CustomerCartItem>> items =
      ValueNotifier<List<CustomerCartItem>>([]);

  // Total product quantity
  int get totalItems {
    return items.value.fold(
      0,
      (total, item) => total + item.quantity,
    );
  }

  // Number of different products
  int get uniqueItems {
    return items.value.length;
  }

  // Total cart amount
  double get totalAmount {
    return items.value.fold(
      0.0,
      (total, item) => total + item.subtotal,
    );
  }

  // Check whether cart is empty
  bool get isEmpty => items.value.isEmpty;

  // Check whether cart contains products
  bool get isNotEmpty => items.value.isNotEmpty;

  // Add product to cart
  bool addProduct({
    required int id,
    required String name,
    required String category,
    required String imageUrl,
    required double price,
    required int stock,
  }) {
    if (stock <= 0 || price < 0) return false;

    final currentItems = List<CustomerCartItem>.from(items.value);

    final index = currentItems.indexWhere(
      (item) => item.id == id,
    );

    if (index >= 0) {
      final existingItem = currentItems[index];

      if (existingItem.quantity >= stock) {
        return false;
      }

      existingItem.quantity++;
    } else {
      currentItems.add(
        CustomerCartItem(
          id: id,
          name: name,
          category: category,
          imageUrl: imageUrl,
          price: price,
          stock: stock,
        ),
      );
    }

    items.value = currentItems;
    return true;
  }

  // Increase product quantity
  bool increaseQuantity(int id) {
    final currentItems = List<CustomerCartItem>.from(items.value);

    final index = currentItems.indexWhere(
      (item) => item.id == id,
    );

    if (index == -1) return false;

    final item = currentItems[index];

    if (item.quantity >= item.stock) {
      return false;
    }

    item.quantity++;

    items.value = currentItems;
    return true;
  }

  // Decrease product quantity
  void decreaseQuantity(int id) {
    final currentItems = List<CustomerCartItem>.from(items.value);

    final index = currentItems.indexWhere(
      (item) => item.id == id,
    );

    if (index == -1) return;

    final item = currentItems[index];

    if (item.quantity > 1) {
      item.quantity--;
    } else {
      currentItems.removeAt(index);
    }

    items.value = currentItems;
  }

  // Set product quantity
  bool updateQuantity(int id, int quantity) {
    if (quantity <= 0) {
      removeProduct(id);
      return true;
    }

    final currentItems = List<CustomerCartItem>.from(items.value);

    final index = currentItems.indexWhere(
      (item) => item.id == id,
    );

    if (index == -1) return false;

    final item = currentItems[index];

    if (quantity > item.stock) {
      return false;
    }

    item.quantity = quantity;

    items.value = currentItems;
    return true;
  }

  // Remove one product
  void removeProduct(int id) {
    final currentItems = List<CustomerCartItem>.from(items.value);

    currentItems.removeWhere(
      (item) => item.id == id,
    );

    items.value = currentItems;
  }

  // Clear all cart products
  void clearCart() {
    items.value = [];
  }

  // Find product by ID
  CustomerCartItem? getProduct(int id) {
    for (final item in items.value) {
      if (item.id == id) {
        return item;
      }
    }

    return null;
  }

  // Check product exists
  bool containsProduct(int id) {
    return items.value.any(
      (item) => item.id == id,
    );
  }
}

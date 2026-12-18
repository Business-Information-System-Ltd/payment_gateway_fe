
import 'package:flutter/material.dart';

import 'customer_cart.dart';

class CustomerDashboardPage extends StatefulWidget {
  const CustomerDashboardPage({super.key});

  @override
  State<CustomerDashboardPage> createState() =>
      _CustomerDashboardPageState();
}

class _CustomerDashboardPageState
    extends State<CustomerDashboardPage> {
  String searchText = '';
  String selectedCategory = 'All';

  final List<DashboardProduct> products = [
    DashboardProduct(
      id: 1,
      name: 'Wireless Headphones',
      category: 'Electronics',
      description: 'Premium sound quality wireless headphones.',
      price: 85000,
      imageUrl:
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600',
      addedDate: DateTime(2026, 12, 1),
      stock: 15,
    ),
    DashboardProduct(
      id: 2,
      name: 'Smart Watch',
      category: 'Electronics',
      description: 'Modern smartwatch for everyday use.',
      price: 120000,
      imageUrl:
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600',
      addedDate: DateTime(2026, 12, 3),
      stock: 8,
    ),
    DashboardProduct(
      id: 3,
      name: 'Running Shoes',
      category: 'Fashion',
      description: 'Comfortable shoes for daily activities.',
      price: 65000,
      imageUrl:
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600',
      addedDate: DateTime(2026, 12, 5),
      stock: 20,
    ),
    DashboardProduct(
      id: 4,
      name: 'Leather Backpack',
      category: 'Accessories',
      description: 'Stylish backpack with spacious storage.',
      price: 45000,
      imageUrl:
          'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=600',
      addedDate: DateTime(2026, 12, 7),
      stock: 0,
    ),
    DashboardProduct(
      id: 5,
      name: 'Digital Camera',
      category: 'Electronics',
      description: 'Capture beautiful photos and videos.',
      price: 350000,
      imageUrl:
          'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=600',
      addedDate: DateTime(2026, 12, 8),
      stock: 5,
    ),
    DashboardProduct(
      id: 6,
      name: 'Sunglasses',
      category: 'Fashion',
      description: 'Classic design sunglasses.',
      price: 30000,
      imageUrl:
          'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=600',
      addedDate: DateTime(2026, 12, 10),
      stock: 12,
    ),
    DashboardProduct(
      id: 7,
      name: 'Bluetooth Speaker',
      category: 'Electronics',
      description: 'Portable speaker with clear sound.',
      price: 55000,
      imageUrl:
          'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=600',
      addedDate: DateTime(2026, 12, 11),
      stock: 10,
    ),
    DashboardProduct(
      id: 8,
      name: 'Sports Backpack',
      category: 'Accessories',
      description: 'Lightweight bag for travel and sports.',
      price: 38000,
      imageUrl:
          'https://images.unsplash.com/photo-1622560480654-d96214fdc887?w=600',
      addedDate: DateTime(2026, 12, 12),
      stock: 6,
    ),
  ];

  List<String> get categories => [
        'All',
        ...products.map((product) => product.category).toSet(),
      ];

  List<DashboardProduct> get filteredProducts {
    return products.where((product) {
      final matchesCategory = selectedCategory == 'All' ||
          product.category == selectedCategory;

      final matchesSearch =
          product.name.toLowerCase().contains(searchText.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  // Add product to shared CustomerCart
  void addToCart(DashboardProduct product) {
    if (product.stock <= 0) {
      showMessage('This product is out of stock.');
      return;
    }

    final added = CustomerCart.instance.addProduct(
      id: product.id,
      name: product.name,
      category: product.category,
      imageUrl: product.imageUrl,
      price: product.price,
      stock: product.stock,
    );

    if (added) {
      showMessage('${product.name} added to cart.');
    } else {
      showMessage('Unable to add this product to cart.');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String formatPrice(double price) {
    final value = price.toStringAsFixed(0);
    final formatted = value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );

    return 'MMK $formatted';
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  void showProductDetails(DashboardProduct product) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(product.name),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(
                  product.imageUrl,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.image_not_supported, size: 60),
                ),
                const SizedBox(height: 12),
                Text(product.description),
                const SizedBox(height: 8),
                Text(
                  formatPrice(product.price),
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF0D6EFD),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text('Added Date: ${formatDate(product.addedDate)}'),
                Text('Available Stock: ${product.stock}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
            ElevatedButton.icon(
              onPressed: product.stock <= 0
                  ? null
                  : () {
                      Navigator.pop(dialogContext);
                      addToCart(product);
                    },
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add to Cart'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Featured Products',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172B4D),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    selectedCategory = 'All';
                    searchText = '';
                  });
                },
                child: const Text('View All'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Search and Category Filter
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;

              final searchField = TextField(
                onChanged: (value) {
                  setState(() {
                    searchText = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              );

              final categoryDropdown =
                  DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedCategory = value;
                    });
                  }
                },
              );

              if (isMobile) {
                return Column(
                  children: [
                    searchField,
                    const SizedBox(height: 12),
                    categoryDropdown,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(flex: 2, child: searchField),
                  const SizedBox(width: 16),
                  Expanded(child: categoryDropdown),
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Shared cart count
          ValueListenableBuilder<List<CustomerCartItem>>(
            valueListenable: CustomerCart.instance.items,
            builder: (context, cartItems, child) {
              final totalItems = CustomerCart.instance.totalItems;

              return Row(
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    color: Color(0xFF0D6EFD),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Cart Items: $totalItems',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 16),

          // Product Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1200
                  ? 4
                  : constraints.maxWidth >= 800
                      ? 3
                      : constraints.maxWidth >= 500
                          ? 2
                          : 1;

              if (filteredProducts.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Text('No products found.'),
                  ),
                );
              }

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredProducts.length,
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 18,
                  mainAxisExtent: 390,
                ),
                itemBuilder: (context, index) {
                  final product = filteredProducts[index];

                  return DashboardProductCard(
                    product: product,
                    formattedPrice: formatPrice(product.price),
                    formattedDate: formatDate(product.addedDate),
                    onAddToCart: () => addToCart(product),
                    onViewDetails: () => showProductDetails(product),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

// ======================================
// PRODUCT MODEL
// ======================================

class DashboardProduct {
  final int id;
  final String name;
  final String category;
  final String description;
  final double price;
  final String imageUrl;
  final DateTime addedDate;
  final int stock;

  const DashboardProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.addedDate,
    required this.stock,
  });
}

// ======================================
// PRODUCT CARD
// ======================================

class DashboardProductCard extends StatelessWidget {
  final DashboardProduct product;
  final String formattedPrice;
  final String formattedDate;
  final VoidCallback onAddToCart;
  final VoidCallback onViewDetails;

  const DashboardProductCard({
    super.key,
    required this.product,
    required this.formattedPrice,
    required this.formattedDate,
    required this.onAddToCart,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = product.stock <= 0;

    return Card(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black12,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Stack(
            children: [
              SizedBox(
                height: 175,
                width: double.infinity,
                child: Image.network(
                  product.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return Container(
                      color: const Color(0xFFEDF1F5),
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 45,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isOutOfStock ? Colors.red : Colors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isOutOfStock ? 'Out of Stock' : 'In Stock',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.category,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF0D6EFD),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172B4D),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    product.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),

                  const Spacer(),

                  Text(
                    formattedPrice,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0D6EFD),
                    ),
                  ),

                  const SizedBox(height: 7),

                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 13,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Added: $formattedDate',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 36,
                          child: OutlinedButton(
                            onPressed: onViewDetails,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF0D6EFD),
                              side: const BorderSide(
                                color: Color(0xFF0D6EFD),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: const Text(
                              'Details',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: SizedBox(
                          height: 36,
                          child: ElevatedButton(
                            onPressed:
                                isOutOfStock ? null : onAddToCart,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFF0D6EFD),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor:
                                  Colors.grey.shade300,
                              padding: EdgeInsets.zero,
                              elevation: 0,
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_shopping_cart,
                                  size: 14,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Add to Cart',
                                  style: TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

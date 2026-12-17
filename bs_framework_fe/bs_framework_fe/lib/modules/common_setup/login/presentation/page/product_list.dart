
import 'package:flutter/material.dart';

/// Product catalogue UI only. Product data is local sample data for now.
class ProductList extends StatefulWidget {
  const ProductList({super.key});

  @override
  State<ProductList> createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  static const Color _primary = Color(0xFF0D6EFD);
  static const Color _navy = Color(0xFF172B4D);
  static const Color _background = Color(0xFFF5F7FB);

  final TextEditingController _searchController =
      TextEditingController();

  String _searchText = '';
  String _selectedCategory = 'All';

  final Map<int, int> _cart = {};

  final List<_CatalogProduct> _products = const [
    _CatalogProduct(
      1,
      'Wireless Headphones',
      'Electronics',
      85000,
      '16 Dec 2026',
      15,
      'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=700',
      'Premium wireless headphones with clear sound quality and comfortable ear cushions.',
    ),
    _CatalogProduct(
      2,
      'Smart Watch',
      'Electronics',
      120000,
      '15 Dec 2026',
      8,
      'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=700',
      'Modern smartwatch with fitness tracking and everyday health features.',
    ),
    _CatalogProduct(
      3,
      'Casual T-Shirt',
      'Fashion',
      28000,
      '14 Dec 2026',
      30,
      'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=700',
      'Comfortable casual T-shirt suitable for everyday use.',
    ),
    _CatalogProduct(
      4,
      'Leather Backpack',
      'Accessories',
      75000,
      '13 Dec 2026',
      11,
      'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=700',
      'Stylish backpack with spacious storage for work and travel.',
    ),
    _CatalogProduct(
      5,
      'Bluetooth Speaker',
      'Electronics',
      95000,
      '12 Dec 2026',
      12,
      'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=700',
      'Portable speaker with powerful bass and clear audio.',
    ),
    _CatalogProduct(
      6,
      'Running Shoes',
      'Fashion',
      65000,
      '11 Dec 2026',
      20,
      'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=700',
      'Lightweight running shoes designed for daily activities.',
    ),
    _CatalogProduct(
      7,
      'Sunglasses',
      'Accessories',
      42000,
      '10 Dec 2026',
      17,
      'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=700',
      'Classic sunglasses with a clean modern design.',
    ),
    _CatalogProduct(
      8,
      'Gaming Mouse',
      'Electronics',
      45000,
      '09 Dec 2026',
      25,
      'https://images.unsplash.com/photo-1527814050087-3793815479db?w=700',
      'High precision gaming mouse with ergonomic design.',
    ),
    _CatalogProduct(
      9,
      'Desk Lamp',
      'Home',
      38000,
      '08 Dec 2026',
      10,
      'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=700',
      'Modern desk lamp for your home or office workspace.',
    ),
    _CatalogProduct(
      10,
      'Mechanical Keyboard',
      'Accessories',
      150000,
      '07 Dec 2026',
      0,
      'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=700',
      'Mechanical keyboard designed for comfortable typing.',
    ),
    _CatalogProduct(
      11,
      'Travel Mug',
      'Home',
      22000,
      '06 Dec 2026',
      22,
      'https://images.unsplash.com/photo-1514228742587-6b1558f_e?auto=format&fit=crop&w=700',
      'Reusable travel mug for hot and cold drinks.',
    ),
    _CatalogProduct(
      12,
      'Laptop Stand',
      'Accessories',
      55000,
      '05 Dec 2026',
      18,
      'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?w=700',
      'Adjustable laptop stand for a comfortable working position.',
    ),
  ];

  List<String> get _categories => [
        'All',
        ..._products.map((p) => p.category).toSet().toList(),
      ];

  int get _cartCount =>
      _cart.values.fold(0, (sum, quantity) => sum + quantity);

  List<_CatalogProduct> get _filteredProducts {
    return _products.where((product) {
      final query = _searchText.trim().toLowerCase();

      final matchesSearch =
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);

      final matchesCategory = _selectedCategory == 'All' ||
          product.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  String _money(num value) =>
      'MMK ${value.toStringAsFixed(0).replaceAllMapped(
            RegExp(r'\B(?=(\d{3})+(?!\d))'),
            (match) => ',',
          )}';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _addToCart(_CatalogProduct product) {
    if (product.stock <= 0) return;

    setState(() {
      _cart[product.id] = (_cart[product.id] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showDetails(_CatalogProduct product) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _ProductImage(
                  url: product.imageUrl,
                  height: 235,
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.category.toUpperCase(),
                        style: const TextStyle(
                          color: _primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: .7,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.name,
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _money(product.price),
                        style: const TextStyle(
                          color: _primary,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        product.description,
                        style: const TextStyle(
                          color: Colors.black54,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Added date: ${product.dateAdded}',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        product.stock > 0
                            ? 'Available stock: ${product.stock}'
                            : 'Out of stock',
                        style: TextStyle(
                          color: product.stock > 0
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(dialogContext);
                              },
                              child: const Text('Close'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: product.stock == 0
                                  ? null
                                  : () {
                                      Navigator.pop(dialogContext);
                                      _addToCart(product);
                                    },
                              icon: const Icon(
                                Icons.add_shopping_cart,
                                size: 18,
                              ),
                              label: const Text('Add to Cart'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _pageHeader(),
            const SizedBox(height: 22),
            _filterPanel(),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_filteredProducts.length} products found',
                    style: const TextStyle(
                      color: _navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                _cartBadge(),
              ],
            ),
            const SizedBox(height: 16),
            if (_filteredProducts.isEmpty)
              _emptyState()
            else
              _productGrid(),
          ],
        ),
      ),
    );
  }

  Widget _pageHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Products',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Explore our products and find what you need.',
                style: TextStyle(
                  color: Colors.blueGrey.shade600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFE5EAF2),
            ),
          ),
          child: const Icon(
            Icons.storefront_outlined,
            color: _primary,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _filterPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFE8EDF5),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final search = TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchText = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search product name or category...',
              prefixIcon: const Icon(
                Icons.search,
                color: Colors.grey,
              ),
              suffixIcon: _searchText.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchText = '';
                        });
                      },
                    ),
              filled: true,
              fillColor: _background,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide.none,
              ),
            ),
          );

          final category = DropdownButtonFormField<String>(
            value: _selectedCategory,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Category',
              filled: true,
              fillColor: _background,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide.none,
              ),
            ),
            items: _categories.map((category) {
              return DropdownMenuItem(
                value: category,
                child: Text(category),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedCategory = value;
                });
              }
            },
          );

          if (constraints.maxWidth < 650) {
            return Column(
              children: [
                search,
                const SizedBox(height: 12),
                category,
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                flex: 3,
                child: search,
              ),
              const SizedBox(width: 14),
              Expanded(
                flex: 2,
                child: category,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _cartBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.shopping_cart_outlined,
            color: _primary,
            size: 18,
          ),
          const SizedBox(width: 7),
          Text(
            'Cart $_cartCount',
            style: const TextStyle(
              color: _primary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _productGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1250
            ? 4
            : constraints.maxWidth >= 850
                ? 3
                : constraints.maxWidth >= 560
                    ? 2
                    : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _filteredProducts.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 18,
            mainAxisSpacing: 18,
            mainAxisExtent: 355,
          ),
          itemBuilder: (context, index) {
            final product = _filteredProducts[index];

            return _CatalogProductCard(
              product: product,
              price: _money(product.price),
              onTap: () => _showDetails(product),
              onAdd: () => _addToCart(product),
            );
          },
        );
      },
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.search_off_outlined,
            size: 55,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text(
            'No products found',
            style: TextStyle(
              color: _navy,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Try another keyword or category.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _CatalogProduct {
  final int id;
  final String name;
  final String category;
  final int price;
  final String dateAdded;
  final int stock;
  final String imageUrl;
  final String description;

  const _CatalogProduct(
    this.id,
    this.name,
    this.category,
    this.price,
    this.dateAdded,
    this.stock,
    this.imageUrl,
    this.description,
  );
}

class _CatalogProductCard extends StatelessWidget {
  final _CatalogProduct product;
  final String price;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const _CatalogProductCard({
    required this.product,
    required this.price,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _ProductImage(url: product.imageUrl),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.94),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        product.category,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  if (product.stock == 0)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.shade600,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Out of stock',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172B4D),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    price,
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
                        size: 12,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        product.dateAdded,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Stock: ${product.stock}',
                        style: TextStyle(
                          fontSize: 11,
                          color: product.stock == 0
                              ? Colors.red
                              : Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: product.stock == 0 ? null : onAdd,
                      icon: const Icon(
                        Icons.add_shopping_cart,
                        size: 17,
                      ),
                      label: const Text('Add to Cart'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String url;
  final double? height;

  const _ProductImage({
    required this.url,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          height: height,
          color: const Color(0xFFE9EEF5),
          child: const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              size: 42,
              color: Colors.grey,
            ),
          ),
        );
      },
    );
  }
}

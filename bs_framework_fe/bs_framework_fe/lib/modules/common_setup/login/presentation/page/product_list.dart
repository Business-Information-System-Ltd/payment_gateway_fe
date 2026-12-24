
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'customer_cart.dart';

class CustomerDashboardPage extends StatefulWidget {
  const CustomerDashboardPage({super.key});

  @override
  State<CustomerDashboardPage> createState() =>
      _CustomerDashboardPageState();
}

class _CustomerDashboardPageState extends State<CustomerDashboardPage> {
  static const String baseUrl = 'http://127.0.0.1:8000';

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json'},
    ),
  );

  final TextEditingController _searchController =
      TextEditingController();

  String searchText = '';
  String selectedCategory = 'All';

  List<DashboardProduct> products = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _dio.close();
    super.dispose();
  }

  // ======================================
  // LOAD PRODUCTS FROM DJANGO API
  // ======================================

  Future<void> loadProducts() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final preferences = await SharedPreferences.getInstance();

      final token = preferences.getString('customer_auth_token');

      if (token == null || token.trim().isEmpty) {
        throw Exception(
          'Customer login token not found. Please login again.',
        );
      }

      final response = await _dio.get(
        '/api/products/',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      final responseData = response.data;

      List<dynamic> productList;

      if (responseData is List) {
        productList = responseData;
      } else if (responseData is Map &&
          responseData['results'] is List) {
        productList = responseData['results'] as List;
      } else if (responseData is Map &&
          responseData['data'] is List) {
        productList = responseData['data'] as List;
      } else {
        throw Exception('Invalid product API response format.');
      }

      final loadedProducts = productList
          .whereType<Map>()
          .map(
            (item) => DashboardProduct.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .where((product) => product.isActive)
          .toList();

      if (!mounted) return;

      setState(() {
        products = loadedProducts;
        isLoading = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = _getDioErrorMessage(error);
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  String _getDioErrorMessage(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return 'Connection timed out. Please try again.';
    }

    if (error.type == DioExceptionType.connectionError) {
      return 'Cannot connect to Django server. '
          'Please check your backend server and API URL.';
    }

    final statusCode = error.response?.statusCode;

    if (statusCode == 401 || statusCode == 403) {
      return 'Authentication failed or you do not have permission '
          'to view these products. Please login again.';
    }

    if (statusCode != null) {
      return 'Server error ($statusCode). Please try again.';
    }

    return error.message ?? 'Unable to load products.';
  }

  // ======================================
  // SEARCH AND CATEGORY FILTER
  // ======================================

  List<String> get categories {
    // Current Django ProductSerializer has no category field.
    return ['All'];
  }

  List<DashboardProduct> get filteredProducts {
    return products.where((product) {
      final matchesCategory = selectedCategory == 'All';

      final matchesSearch =
          product.name.toLowerCase().contains(searchText.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void clearSearch() {
    _searchController.clear();

    setState(() {
      searchText = '';
    });
  }

  // ======================================
  // ADD TO CART
  // ======================================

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

  // ======================================
  // FORMAT PRICE AND DATE
  // ======================================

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

  // ======================================
  // PRODUCT DETAILS
  // ======================================

  void showProductDetails(DashboardProduct product) {
    final colors = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.surface,
          title: Text(
            product.name,
            style: TextStyle(color: colors.onSurface),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: product.imageUrl.isEmpty
                      ? _imagePlaceholder(colors, height: 160)
                      : Image.network(
                          product.imageUrl,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
                            return _imagePlaceholder(
                              colors,
                              height: 160,
                            );
                          },
                        ),
                ),
                const SizedBox(height: 12),
                Text(
                  product.description.isEmpty
                      ? 'No description available.'
                      : product.description,
                  style: TextStyle(color: colors.onSurface),
                ),
                const SizedBox(height: 8),
                Text(
                  formatPrice(product.price),
                  style: TextStyle(
                    fontSize: 18,
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Added Date: ${formatDate(product.addedDate)}',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                Text(
                  'Available Stock: ${product.stock}',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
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

  Widget _imagePlaceholder(
    ColorScheme colors, {
    double height = 175,
  }) {
    return Container(
      height: height,
      width: double.infinity,
      color: colors.surfaceContainerHighest,
      child: Icon(
        Icons.image_not_supported_outlined,
        size: 45,
        color: colors.onSurfaceVariant,
      ),
    );
  }

  // ======================================
  // FIXED HEADER
  // ======================================

  Widget _buildFixedHeader(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.outlineVariant,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITLE AND ROLE
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Product List',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Browse and manage your products',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 10),
              IconButton(
                tooltip: 'Refresh Products',
                onPressed: isLoading ? null : loadProducts,
                icon: const Icon(Icons.refresh),
              ),
              ValueListenableBuilder<List<CustomerCartItem>>(
                valueListenable: CustomerCart.instance.items,
                builder: (context, cartItems, child) {
                  final totalItems = CustomerCart.instance.totalItems;

                  return InkWell(
                    onTap: () {
                      context.go('/customer/cart');
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            color: colors.primary,
                            size: 22,
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: colors.error,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$totalItems',
                              style: TextStyle(
                                color: colors.onError,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 18),

          // SEARCH AND CATEGORY FILTER
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;

              final searchField = TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    searchText = value;
                  });
                },
                style: TextStyle(color: colors.onSurface),
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  hintStyle: TextStyle(
                    color: colors.onSurfaceVariant,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: colors.onSurfaceVariant,
                  ),
                  suffixIcon: searchText.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear Search',
                          onPressed: clearSearch,
                          icon: const Icon(Icons.close),
                        )
                      : null,
                  filled: true,
                  fillColor: colors.surfaceContainerHighest,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: colors.outlineVariant,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: colors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              );

              final categoryDropdown =
                  DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                dropdownColor: colors.surface,
                style: TextStyle(color: colors.onSurface),
                decoration: InputDecoration(
                  labelText: 'Category',
                  filled: true,
                  fillColor: colors.surfaceContainerHighest,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: colors.outlineVariant,
                    ),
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
                  Expanded(
                    flex: 2,
                    child: searchField,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: categoryDropdown,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 5),

          
          
        ],
      ),
    );
  }

  // ======================================
  // SCROLLABLE PRODUCT CONTENT
  // ======================================

  Widget _buildProductContent(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 45,
                color: colors.error,
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.error),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: loadProducts,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (filteredProducts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 50,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                products.isEmpty
                    ? 'No products available.'
                    : 'No products found.',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (products.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'Category filtering will be available when the '
              'backend Product model includes a category field.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),

        // PRODUCT GRID
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1200
                ? 4
                : constraints.maxWidth >= 800
                    ? 3
                    : constraints.maxWidth >= 500
                        ? 2
                        : 1;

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
    );
  }

  // ======================================
  // BUILD
  // ======================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // FIXED HEADER: DOES NOT SCROLL
        _buildFixedHeader(context, theme, colors),

        // ONLY PRODUCT CONTENT SCROLLS
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: _buildProductContent(
              context,
              theme,
              colors,
            ),
          ),
        ),
      ],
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
  final bool isActive;

  const DashboardProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.addedDate,
    required this.stock,
    required this.isActive,
  });

  factory DashboardProduct.fromJson(Map<String, dynamic> json) {
    return DashboardProduct(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
      category: 'Uncategorized',
      description: json['description']?.toString() ?? '',
      price: _toDouble(json['price']),
      imageUrl: json['image_url']?.toString() ?? '',
      addedDate: DateTime.tryParse(
            json['created_at']?.toString() ?? '',
          )?.toLocal() ??
          DateTime.now(),
      stock: _toInt(json['stock_quantity']),
      isActive: json['is_active'] == true,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isOutOfStock = product.stock <= 0;
    final statusColor =
        isOutOfStock ? colors.error : colors.tertiary;

    return Card(
      color: colors.surface,
      elevation: 2,
      shadowColor: colors.shadow.withValues(alpha: 0.15),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: colors.outlineVariant,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // PRODUCT IMAGE
          Stack(
            children: [
              SizedBox(
                height: 175,
                width: double.infinity,
                child: product.imageUrl.isEmpty
                    ? _placeholder(colors)
                    : Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return _placeholder(colors);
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
                    color: statusColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isOutOfStock ? 'Out of Stock' : 'In Stock',
                    style: TextStyle(
                      color: isOutOfStock
                          ? colors.onError
                          : colors.onTertiary,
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
                    'Category not set',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    product.description.isEmpty
                        ? 'No description available.'
                        : product.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formattedPrice,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 13,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Added: $formattedDate',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: colors.onSurfaceVariant,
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
                              foregroundColor: colors.primary,
                              side: BorderSide(
                                color: colors.primary,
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
                              backgroundColor: colors.primary,
                              foregroundColor: colors.onPrimary,
                              disabledBackgroundColor:
                                  colors.surfaceContainerHighest,
                              disabledForegroundColor:
                                  colors.onSurfaceVariant,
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

  Widget _placeholder(ColorScheme colors) {
    return Container(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 45,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Customer dashboard UI only.
/// Uses local sample data for the first UI development stage.
/// The existing BizSoft shell/header/menu should remain outside this page.
class CustomerDashboardPage extends StatefulWidget {
  const CustomerDashboardPage({super.key});

  @override
  State<CustomerDashboardPage> createState() => _CustomerDashboardPageState();
}

class _CustomerDashboardPageState extends State<CustomerDashboardPage> {
  static const Color _primary = Color(0xFF0D6EFD);
  static const Color _navy = Color(0xFF172B4D);
  static const Color _background = Color(0xFFF5F7FB);

  final Map<int, int> _cart = {};

  final List<_DashboardProduct> _products = const [
    _DashboardProduct(
      1,
      'Wireless Headphones',
      'Electronics',
      85000,
      'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=700',
      15,
    ),
    _DashboardProduct(
      2,
      'Smart Watch',
      'Electronics',
      120000,
      'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=700',
      8,
    ),
    _DashboardProduct(
      3,
      'Running Shoes',
      'Fashion',
      65000,
      'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=700',
      20,
    ),
    _DashboardProduct(
      4,
      'Bluetooth Speaker',
      'Electronics',
      95000,
      'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=700',
      12,
    ),
  ];

  final List<_DashboardOrder> _orders = const [
    _DashboardOrder(
      'ORD-2026-001',
      'Wireless Headphones',
      '16 Dec 2026',
      85000,
      'Completed',
    ),
    _DashboardOrder(
      'ORD-2026-002',
      'Smart Watch',
      '15 Dec 2026',
      120000,
      'Processing',
    ),
    _DashboardOrder(
      'ORD-2026-003',
      'Running Shoes',
      '14 Dec 2026',
      65000,
      'Pending',
    ),
  ];

  int get _cartCount =>
      _cart.values.fold(0, (sum, quantity) => sum + quantity);

  String _money(num value) =>
      'MMK ${value.toStringAsFixed(0).replaceAllMapped(
            RegExp(r'\B(?=(\d{3})+(?!\d))'),
            (match) => ',',
          )}';

  void _addToCart(_DashboardProduct product) {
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

  void _showProduct(_DashboardProduct product) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _ProductImage(
                  url: product.imageUrl,
                  height: 220,
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.category,
                        style: const TextStyle(
                          color: _primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: _navy,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _money(product.price),
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: _primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Available stock: ${product.stock}',
                        style: const TextStyle(
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 20),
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
                          const SizedBox(width: 10),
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
            _welcomeBanner(),
            const SizedBox(height: 24),
            _sectionTitle(
              'Your Overview',
              'A quick look at your shopping activity',
            ),
            const SizedBox(height: 14),
            _summaryGrid(),
            const SizedBox(height: 30),
            _sectionTitle(
              'Featured Products',
              'Popular products selected for you',
              action: TextButton(
                onPressed: () {
                  context.go('/customer/products');
                },
                child: const Text('View all products'),
              ),
            ),
            const SizedBox(height: 14),
            _featuredGrid(),
            const SizedBox(height: 30),
            _sectionTitle(
              'Recent Orders',
              'Track your latest purchases',
            ),
            const SizedBox(height: 14),
            _ordersTable(),
          ],
        ),
      ),
    );
  }

  Widget _welcomeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0D6EFD),
            Color(0xFF174EA6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 520;

          final welcome = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Hello, Customer!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Welcome back. Discover products and manage your orders easily.',
                style: TextStyle(
                  color: Colors.white.withOpacity(.88),
                  height: 1.4,
                ),
              ),
            ],
          );

          final cart = Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withOpacity(.25),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.shopping_cart_outlined,
                  color: Colors.white,
                  size: 27,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cart items',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '$_cartCount items',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );

          return compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    welcome,
                    const SizedBox(height: 20),
                    cart,
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: welcome),
                    cart,
                  ],
                );
        },
      ),
    );
  }

  Widget _sectionTitle(
    String title,
    String subtitle, {
    Widget? action,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
        if (action != null) action,
      ],
    );
  }

  Widget _summaryGrid() {
    final items = [
      _SummaryItem(
        'Total Orders',
        '12',
        Icons.shopping_bag_outlined,
        const Color(0xFF0D6EFD),
      ),
      _SummaryItem(
        'Total Spent',
        _money(450000),
        Icons.account_balance_wallet_outlined,
        const Color(0xFF16A36A),
      ),
      _SummaryItem(
        'Cart Items',
        '$_cartCount',
        Icons.shopping_cart_outlined,
        const Color(0xFFFF9800),
      ),
      _SummaryItem(
        'Products',
        '24',
        Icons.inventory_2_outlined,
        const Color(0xFF8B5CF6),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1050
            ? 4
            : constraints.maxWidth >= 600
                ? 2
                : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: 105,
          ),
          itemBuilder: (context, index) {
            final item = items[index];

            return Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: const Color(0xFFE8EDF5),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: item.color.withOpacity(.10),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      item.icon,
                      color: item.color,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          item.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _featuredGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1000
            ? 4
            : constraints.maxWidth >= 620
                ? 2
                : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 310,
          ),
          itemBuilder: (context, index) {
            final product = _products[index];

            return _FeaturedProductCard(
              product: product,
              price: _money(product.price),
              onTap: () => _showProduct(product),
              onAdd: () => _addToCart(product),
            );
          },
        );
      },
    );
  }

  Widget _ordersTable() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFE8EDF5),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(
            const Color(0xFFF8FAFD),
          ),
          columns: const [
            DataColumn(label: Text('Order ID')),
            DataColumn(label: Text('Product')),
            DataColumn(label: Text('Date')),
            DataColumn(label: Text('Amount')),
            DataColumn(label: Text('Status')),
          ],
          rows: _orders.map((order) {
            return DataRow(
              cells: [
                DataCell(
                  Text(
                    order.id,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                DataCell(Text(order.product)),
                DataCell(Text(order.date)),
                DataCell(Text(_money(order.amount))),
                DataCell(_StatusChip(status: order.status)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _DashboardProduct {
  final int id;
  final String name;
  final String category;
  final int price;
  final String imageUrl;
  final int stock;

  const _DashboardProduct(
    this.id,
    this.name,
    this.category,
    this.price,
    this.imageUrl,
    this.stock,
  );
}

class _DashboardOrder {
  final String id;
  final String product;
  final String date;
  final int amount;
  final String status;

  const _DashboardOrder(
    this.id,
    this.product,
    this.date,
    this.amount,
    this.status,
  );
}

class _SummaryItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryItem(
    this.title,
    this.value,
    this.icon,
    this.color,
  );
}

class _FeaturedProductCard extends StatelessWidget {
  final _DashboardProduct product;
  final String price;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const _FeaturedProductCard({
    required this.product,
    required this.price,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      color: Colors.white,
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
                      fontSize: 17,
                      color: Color(0xFF0D6EFD),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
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

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final color = status == 'Completed'
        ? const Color(0xFF16A36A)
        : status == 'Pending'
            ? const Color(0xFFE69A18)
            : const Color(0xFF0D6EFD);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

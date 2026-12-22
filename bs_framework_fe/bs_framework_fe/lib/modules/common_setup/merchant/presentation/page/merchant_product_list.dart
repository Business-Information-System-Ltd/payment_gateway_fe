import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/data/service/merchant_api_service.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/controller/merchant_profile_provider.dart';

class MerchantProductsPage extends ConsumerStatefulWidget {
  const MerchantProductsPage({super.key, required this.apiService});

  final MerchantApiService apiService;

  @override
  ConsumerState<MerchantProductsPage> createState() =>
      _MerchantProductsPageState();
}

class _MerchantProductsPageState extends ConsumerState<MerchantProductsPage> {
  static const double _minimumTableWidth = 820;
 
static const int _pageSize = 5;

  int _pageIndex = 0;
  bool _isLoading = true;
  String? _error;

  List<Map<String, dynamic>> _products = [];

  final _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedStatus = 'All';

  final List<_ProductColumnDefinition> _columns = [
    const _ProductColumnDefinition(keyName: 'name', title: 'Product', flex: 18),
    const _ProductColumnDefinition(
      keyName: 'description',
      title: 'Description',
      flex: 24,
    ),
    const _ProductColumnDefinition(keyName: 'price', title: 'Price', flex: 12),
    const _ProductColumnDefinition(
      keyName: 'currency',
      title: 'Currency',
      flex: 8,
    ),
    const _ProductColumnDefinition(keyName: 'stock', title: 'Stock', flex: 10),
    const _ProductColumnDefinition(
      keyName: 'status',
      title: 'Status',
      flex: 13,
    ),
    const _ProductColumnDefinition(
      keyName: 'action',
      title: 'Action',
      flex: 14,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _merchantToken() {
    final token = ref.read(merchantTokenProvider);

    if (token == null || token.isEmpty) {
      throw Exception('Merchant session not found. Please sign in again.');
    }

    return token;
  }

  Future<void> _loadProducts() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final products = await widget.apiService.fetchProducts(
        token: _merchantToken(),
      );

      if (!mounted) return;

      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  String _productName(Map<String, dynamic> product) {
    return (product['name'] ?? product['product_name'] ?? '—').toString();
  }

  List<Map<String, dynamic>> get _filteredProducts {
    final query = _searchQuery.trim().toLowerCase();

    return _products.where((product) {
      final isActive = product['is_active'] == true;

      final matchesStatus =
          _selectedStatus == 'All' ||
          (_selectedStatus == 'Active' && isActive) ||
          (_selectedStatus == 'Inactive' && !isActive);

      final searchableText = [
        product['id'],
        _productName(product),
        product['description'],
        product['product_code'],
        product['brand'],
        product['price'],
        product['currency'],
        product['stock_quantity'],
      ].where((value) => value != null).join(' ').toLowerCase();

      return matchesStatus && (query.isEmpty || searchableText.contains(query));
    }).toList();
  }

  void _reorderColumns(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;

      final column = _columns.removeAt(oldIndex);
      _columns.insert(newIndex, column);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Products',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Manage your products and stock quantities.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),

              Expanded(
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: colors.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Product list',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Refresh products',
                              onPressed: _isLoading ? null : _loadProducts,
                              icon: const Icon(Icons.refresh),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        FilledButton.icon(
                          onPressed: () => _showProductEditor(),
                          icon: const Icon(Icons.add),
                          label: const Text('Add product'),
                        ),

                        const SizedBox(height: 16),
                        _buildSearchAndFilter(),
                        const SizedBox(height: 16),

                        Expanded(child: _buildProductContent()),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 600;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: narrow ? constraints.maxWidth : constraints.maxWidth * .65,
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                    _pageIndex = 0;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search products',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                              _pageIndex = 0;
                            });
                          },
                        ),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            SizedBox(
              width: narrow ? constraints.maxWidth : constraints.maxWidth * .30,
              child: DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Filter by status',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem(value: 'All', child: Text('All products')),
                  DropdownMenuItem(value: 'Active', child: Text('Active')),
                  DropdownMenuItem(value: 'Inactive', child: Text('Inactive')),
                ],
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _selectedStatus = value;
                    _pageIndex = 0;
                  });
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _buildError();
    }

    if (_products.isEmpty) {
      return _buildEmptyMessage('No products to display.');
    }

    final filtered = _filteredProducts;

    if (filtered.isEmpty) {
      return _buildEmptyMessage('No products match your search or filter.');
    }

    final totalPages = (filtered.length / _pageSize).ceil();

    // Keep the page valid after deleting products.
    final currentPage = _pageIndex.clamp(0, totalPages - 1).toInt();

    final pageProducts = filtered
        .skip(currentPage * _pageSize)
        .take(_pageSize)
        .toList();

    return Column(
      children: [
        Expanded(child: _buildTable(pageProducts)),
        const Divider(height: 20),
        _buildPagination(
          currentPage: currentPage,
          totalPages: totalPages,
          totalProducts: filtered.length,
        ),
      ],
    );
  }

  Widget _buildTable(List<Map<String, dynamic>> products) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth = constraints.maxWidth < _minimumTableWidth
            ? _minimumTableWidth
            : constraints.maxWidth;

        final totalFlex = _columns.fold<int>(
          0,
          (total, column) => total + column.flex,
        );

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: tableWidth,
            child: Column(
              children: [
                Container(
                  height: 58,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  color: colors.surfaceContainerHighest,
                  child: ReorderableListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    itemCount: _columns.length,
                    onReorder: _reorderColumns,
                    itemBuilder: (context, index) {
                      final column = _columns[index];

                      return ReorderableDelayedDragStartListener(
                        key: ValueKey(column.keyName),
                        index: index,
                        child: SizedBox(
                          width: (tableWidth - 20) * column.flex / totalFlex,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                column.title,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    primary: false,
                    padding: EdgeInsets.zero,
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return _buildProductRow(products[index]);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductRow(Map<String, dynamic> product) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          for (final column in _columns) _buildProductCell(column, product),
        ],
      ),
    );
  }

  Widget _buildProductCell(
    _ProductColumnDefinition column,
    Map<String, dynamic> product,
  ) {
    switch (column.keyName) {
      case 'name':
        return _ProductCell(value: _productName(product), flex: column.flex);

      case 'description':
        return _ProductCell(
          value: product['description']?.toString() ?? '—',
          flex: column.flex,
        );

      case 'price':
        return _ProductCell(
          value: product['price']?.toString() ?? '—',
          flex: column.flex,
        );

      case 'currency':
        return _ProductCell(
          value: product['currency']?.toString() ?? 'MMK',
          flex: column.flex,
        );

      case 'stock':
        return _ProductCell(
          value: product['stock_quantity']?.toString() ?? '0',
          flex: column.flex,
        );

      case 'status':
        return _ProductStatusCell(
          isActive: product['is_active'] == true,
          flex: column.flex,
        );

      case 'action':
        return Expanded(
          flex: column.flex,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'View and edit',
                visualDensity: VisualDensity.compact,
                onPressed: () => _showProductEditor(product: product),
                icon: const Icon(Icons.visibility_outlined, size: 21),
              ),
              IconButton(
                tooltip: 'Delete product',
                visualDensity: VisualDensity.compact,
                color: Theme.of(context).colorScheme.error,
                onPressed: () => _confirmDeleteProduct(product),
                icon: const Icon(Icons.delete_outline, size: 21),
              ),
            ],
          ),
        );

      default:
        return _ProductCell(value: '—', flex: column.flex);
    }
  }

  // Pagination

  Widget _buildPagination({
  required int currentPage,
  required int totalPages,
  required int totalProducts,
}) {
  final colors = Theme.of(context).colorScheme;

  void goToPage(int page) {
    if (page < 0 || page >= totalPages) return;

    setState(() {
      _pageIndex = page;
    });
  }

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Page ${currentPage + 1} of $totalPages'),

        IconButton(
          tooltip: 'Previous page',
          onPressed: currentPage > 0
              ? () => goToPage(currentPage - 1)
              : null,
          icon: const Icon(Icons.chevron_left),
        ),

        for (int i = 0; i < totalPages; i++)
          if (i == currentPage)
            FilledButton(
              onPressed: () {},
              child: Text('${i + 1}'),
            )
          else
            TextButton(
              onPressed: () => goToPage(i),
              child: Text('${i + 1}'),
            ),

        IconButton(
          tooltip: 'Next page',
          onPressed: currentPage < totalPages - 1
              ? () => goToPage(currentPage + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
        ),

        Text(
          '$totalProducts products',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
      ],
    ),
  );
}

  // Add and edit

  Future<void> _showProductEditor({Map<String, dynamic>? product}) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _ProductEditorDialog(
          product: product,
          onSave: (data) async {
            final token = _merchantToken();

            if (product == null) {
              await widget.apiService.createProduct(token: token, data: data);
            } else {
              final id = int.tryParse(product['id']?.toString() ?? '');

              if (id == null) {
                throw Exception('Invalid product ID.');
              }

              await widget.apiService.updateProduct(
                token: token,
                productId: id,
                data: data,
              );
            }
          },
        );
      },
    );

    if (saved != true || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          product == null
              ? 'Product created successfully.'
              : 'Product updated successfully.',
        ),
      ),
    );

    await _loadProducts();
  }

  // Delete

  Future<void> _confirmDeleteProduct(Map<String, dynamic> product) async {
    final id = int.tryParse(product['id']?.toString() ?? '');

    if (id == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid product ID.')));
      return;
    }

    final name = _productName(product);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return AlertDialog(
          title: const Text('Delete product?'),
          content: Text('Are you sure you want to delete "$name"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await widget.apiService.deleteProduct(
        token: _merchantToken(),
        productId: id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('"$name" deleted successfully.')));

      await _loadProducts();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not delete product. '
            '${error.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    }
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _error ?? 'Unable to load products.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _loadProducts,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyMessage(String message) {
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}

// Product editor

class _ProductEditorDialog extends StatefulWidget {
  const _ProductEditorDialog({required this.product, required this.onSave});

  final Map<String, dynamic>? product;
  final Future<void> Function(Map<String, dynamic>) onSave;

  @override
  State<_ProductEditorDialog> createState() => _ProductEditorDialogState();
}

class _ProductEditorDialogState extends State<_ProductEditorDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _price;
  late final TextEditingController _currency;
  late final TextEditingController _stock;
  late final TextEditingController _imageUrl;

  late bool _isActive;
  bool _saving = false;
  String? _error;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    _name = TextEditingController(
      text: (product?['name'] ?? product?['product_name'])?.toString() ?? '',
    );

    _description = TextEditingController(
      text: product?['description']?.toString() ?? '',
    );

    _price = TextEditingController(text: product?['price']?.toString() ?? '');

    _currency = TextEditingController(
      text: product?['currency']?.toString() ?? 'MMK',
    );

    _stock = TextEditingController(
      text: product?['stock_quantity']?.toString() ?? '0',
    );

    _imageUrl = TextEditingController(
      text: product?['image_url']?.toString() ?? '',
    );

    _isActive = product == null || product['is_active'] == true;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _currency.dispose();
    _stock.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.onSave({
        'name': _name.text.trim(),
        'description': _description.text.trim(),
        'price': _price.text.trim(),
        'currency': _currency.text.trim().toUpperCase(),
        'stock_quantity': int.parse(_stock.text.trim()),
        'image_url': _imageUrl.text.trim(),
        'is_active': _isActive,
      });

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _saving = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: Text(_isEditing ? 'Edit product' : 'Add product'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isEditing) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Product ID: ${widget.product?['id']}'),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _name,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Product name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Product name is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _description,
                    enabled: !_saving,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _price,
                    enabled: !_saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Price',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final price = double.tryParse(value?.trim() ?? '');

                      if (price == null || !price.isFinite || price <= 0) {
                        return 'Enter a valid price';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _currency,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Currency',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Currency is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _stock,
                    enabled: !_saving,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Stock quantity',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final stock = int.tryParse(value?.trim() ?? '');

                      if (stock == null || stock < 0) {
                        return 'Enter a whole number of 0 or more';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _imageUrl,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Image URL',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active'),
                    value: _isActive,
                    onChanged: _saving
                        ? null
                        : (value) => setState(() {
                            _isActive = value;
                          }),
                  ),
                  if (_error != null)
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_isEditing ? 'Save changes' : 'Create product'),
          ),
        ],
      ),
    );
  }
}

// Column definition

class _ProductColumnDefinition {
  const _ProductColumnDefinition({
    required this.keyName,
    required this.title,
    required this.flex,
  });

  final String keyName;
  final String title;
  final int flex;
}

// Table cell

class _ProductCell extends StatelessWidget {
  const _ProductCell({required this.value, required this.flex});

  final String value;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          value.isEmpty ? '—' : value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}

// Status cell

class _ProductStatusCell extends StatelessWidget {
  const _ProductStatusCell({required this.isActive, required this.flex});

  final bool isActive;
  final int flex;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isActive
                  ? Colors.green.withValues(alpha: .16)
                  : colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isActive ? 'Active' : 'Inactive',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isActive
                    ? Colors.green.shade700
                    : colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

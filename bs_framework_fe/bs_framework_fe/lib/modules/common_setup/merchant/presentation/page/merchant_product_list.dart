import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/data/service/merchant_api_service.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/controller/merchant_profile_provider.dart';

class MerchantProductsPage extends ConsumerStatefulWidget {
  const MerchantProductsPage({
    super.key,
    required this.apiService,
  });

  final MerchantApiService apiService;

  @override
  ConsumerState<MerchantProductsPage> createState() =>
      _MerchantProductsPageState();
}

class _MerchantProductsPageState extends ConsumerState<MerchantProductsPage> {
  static const double _minimumTableWidth = 820;

  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _products = [];

  final TextEditingController _searchController = TextEditingController();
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
    const _ProductColumnDefinition(keyName: 'status', title: 'Status', flex: 13),
    const _ProductColumnDefinition(keyName: 'action', title: 'Action', flex: 14),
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

  Future<String> _merchantToken() async {
    final token = ref.read(merchantTokenProvider);
    if (token == null || token.isEmpty) {
      throw Exception('Merchant session not found. Please sign in again.');
    }
    return token;
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final token = await _merchantToken();
      final products = await widget.apiService.fetchProducts(token: token);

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

  void _reorderColumns(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final column = _columns.removeAt(oldIndex);
      _columns.insert(newIndex, column);
    });
  }

  List<Map<String, dynamic>> get _filteredProducts {
    final query = _searchQuery.trim().toLowerCase();

    return _products.where((product) {
      final isActive = product['is_active'] == true;
      final matchesStatus = _selectedStatus == 'All' ||
          (_selectedStatus == 'Active' && isActive) ||
          (_selectedStatus == 'Inactive' && !isActive);

      final searchableText = [
        product['id']?.toString() ?? '',
        product['name']?.toString() ?? '',
        product['description']?.toString() ?? '',
        product['price']?.toString() ?? '',
        product['currency']?.toString() ?? '',
        product['stock']?.toString() ?? '',
      ].join(' ').toLowerCase();

      return matchesStatus &&
          (query.isEmpty || searchableText.contains(query));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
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
                'Manage the products available from your merchant account.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: colors.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Product list',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.onSurface,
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
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _showProductEditor(),
                            icon: const Icon(Icons.add),
                            label: const Text('Add product'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildSearchAndFilter(context),
                      const SizedBox(height: 16),
                      if (_isLoading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(36),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (_error != null)
                        _buildError(context)
                      else if (_products.isEmpty)
                        _buildEmptyMessage(context, 'No products to display.')
                      else if (_filteredProducts.isEmpty)
                        _buildEmptyMessage(
                          context,
                          'No products match your search or filter.',
                        )
                      else
                        _buildTable(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter(BuildContext context) {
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
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search products',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: const Icon(Icons.clear),
                        ),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            SizedBox(
              width: narrow ? constraints.maxWidth : constraints.maxWidth * .3,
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
                  if (value != null) setState(() => _selectedStatus = value);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTable(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final products = _filteredProducts;

    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth = constraints.maxWidth < _minimumTableWidth
            ? _minimumTableWidth
            : constraints.maxWidth;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: tableWidth,
            child: Column(
              children: [
                Container(
                  height: 58,
                  width: tableWidth,
                  color: colors.surfaceContainerHighest,
                  child: ReorderableListView.builder(
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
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
                          width: tableWidth * column.flex / 100,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: _ProductColumn(title: column.title),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                for (final product in products) _buildProductRow(product),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductRow(Map<String, dynamic> product) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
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
        return _ProductCell(
          value: product['name']?.toString() ?? '—',
          flex: column.flex,
        );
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
          tooltip: 'View and edit product',
          onPressed: () => _showProductEditor(product: product),
          icon: const Icon(Icons.visibility_outlined),
        ),
        IconButton(
          tooltip: 'Delete product',
          color: Theme.of(context).colorScheme.error,
          onPressed: () => _confirmDeleteProduct(product),
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    ),
  );
      default:
        return _ProductCell(value: '—', flex: column.flex);
    }
  }

  Future<void> _confirmDeleteProduct(
  Map<String, dynamic> product,
) async {
  final productId = int.tryParse(product['id']?.toString() ?? '');
  if (productId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Product ID is missing or invalid.')),
    );
    return;
  }

  final productName = product['name']?.toString() ?? 'this product';

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete product?'),
      content: Text('Are you sure you want to delete "$productName"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed != true || !mounted) return;

  try {
    final token = await _merchantToken();
    await widget.apiService.deleteProduct(
      token: token,
      productId: productId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"$productName" was deleted.')),
    );
    await _loadProducts();
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Could not delete product: '
          '${error.toString().replaceFirst('Exception: ', '')}',
        ),
      ),
    );
  }
}

  Future<void> _showProductEditor({
    Map<String, dynamic>? product,
  }) async {
    final isEditing = product != null;
    final formKey = GlobalKey<FormState>();
    final nameController =
        TextEditingController(text: product?['name']?.toString() ?? '');
    final descriptionController =
        TextEditingController(text: product?['description']?.toString() ?? '');
    final priceController =
        TextEditingController(text: product?['price']?.toString() ?? '');
    final currencyController =
        TextEditingController(text: product?['currency']?.toString() ?? 'MMK');
    final stockController =
        TextEditingController(text: product?['stock_quantity']?.toString() ?? '0');
    final imageUrlController =
        TextEditingController(text: product?['image_url']?.toString() ?? '');
    var isActive = product?['is_active'] == true;
    var saving = false;
    String? dialogError;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'View and edit product' : 'Add product'),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isEditing)
                          _readOnlyDetail(
                            'Product ID',
                            product['id']?.toString() ?? '—',
                          ),
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Product name',
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Product name is required'
                                  : null,
                        ),
                        TextFormField(
                          controller: descriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                          ),
                          minLines: 2,
                          maxLines: 4,
                        ),
                        TextFormField(
                          controller: priceController,
                          decoration: const InputDecoration(labelText: 'Price'),
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            final price = double.tryParse(value ?? '');
                            if (price == null || price <= 0) {
                              return 'Enter a price greater than zero';
                            }
                            return null;
                          },
                        ),
                        TextFormField(
                          controller: currencyController,
                          decoration:
                              const InputDecoration(labelText: 'Currency'),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Currency is required'
                                  : null,
                        ),
                        TextFormField(
                          controller: stockController,
                          decoration:
                              const InputDecoration(labelText: 'Stock'),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final stock = int.tryParse(value ?? '');
                            if (stock == null || stock < 0) {
                              return 'Enter a stock quantity of 0 or more';
                            }
                            return null;
                          },
                        ),
                        TextFormField(
                          controller: imageUrlController,
                          decoration: const InputDecoration(
                            labelText: 'Image URL (optional)',
                          ),
                          keyboardType: TextInputType.url,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Active'),
                          value: isActive,
                          onChanged: (value) {
                            setDialogState(() => isActive = value);
                          },
                        ),
                        if (dialogError != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            dialogError!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      saving ? null : () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() {
                            saving = true;
                            dialogError = null;
                          });

                          try {
                            final token = await _merchantToken();
                            final data = <String, dynamic>{
                              'name': nameController.text.trim(),
                              'description': descriptionController.text.trim(),
                              'price': priceController.text.trim(),
                              'currency':
                                  currencyController.text.trim().toUpperCase(),
                              'stock_quantity': int.parse(stockController.text.trim()),
                              'image_url': imageUrlController.text.trim(),
                              'is_active': isActive,
                            };

                            if (isEditing) {
                              await widget.apiService.updateProduct(
                                token: token,
                                productId: int.parse(product['id'].toString()),
                                data: data,
                              );
                            } else {
                              await widget.apiService.createProduct(
                                token: token,
                                data: data,
                              );
                            }

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext, true);
                            }
                          } catch (error) {
                            setDialogState(() {
                              saving = false;
                              dialogError = error
                                  .toString()
                                  .replaceFirst('Exception: ', '');
                            });
                          }
                        },
                  child: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEditing ? 'Save changes' : 'Create product'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    currencyController.dispose();
    stockController.dispose();
    imageUrlController.dispose();

    if (saved == true && mounted) {
      await _loadProducts();
    }
  }

  Widget _readOnlyDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text('$label: $value'),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              _error ?? 'Unable to load products.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.error),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loadProducts,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyMessage(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 36),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}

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

class _ProductColumn extends StatelessWidget {
  const _ProductColumn({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ProductCell extends StatelessWidget {
  const _ProductCell({
    required this.value,
    required this.flex,
  });

  final String value;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}

class _ProductStatusCell extends StatelessWidget {
  const _ProductStatusCell({
    required this.isActive,
    required this.flex,
  });

  final bool isActive;
  final int flex;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = isActive
        ? Colors.green.withValues(alpha: .16)
        : colors.surfaceContainerHighest;
    final foreground =
        isActive ? Colors.green.shade700 : colors.onSurfaceVariant;

    return Expanded(
      flex: flex,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            isActive ? 'Active' : 'Inactive',
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
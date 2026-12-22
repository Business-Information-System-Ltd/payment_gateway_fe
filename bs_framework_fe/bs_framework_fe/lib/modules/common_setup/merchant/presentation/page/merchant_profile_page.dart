import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/data/service/merchant_api_service.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/controller/merchant_profile_provider.dart';

class MerchantProfilePage extends ConsumerStatefulWidget {
  const MerchantProfilePage({
    super.key,
    required this.apiService,
  });

  final MerchantApiService apiService;

  @override
  ConsumerState<MerchantProfilePage> createState() =>
      _MerchantProfilePageState();
}

class _MerchantProfilePageState
    extends ConsumerState<MerchantProfilePage> {
  Map<String, dynamic>? _updatedFields;
  bool _refreshing = false;

  String _value(
    Map<String, dynamic> data,
    String key, {
    String fallback = 'Not provided',
  }) {
    final value = data[key]?.toString().trim();
    return value == null || value.isEmpty ? fallback : value;
  }

  Future<void> _editProfile(
    Map<String, dynamic> merchant,
  ) async {
    final id = int.tryParse(
      merchant['id']?.toString() ?? '',
    );

    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Merchant ID is missing.'),
        ),
      );
      return;
    }

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _EditProfileDialog(
          merchant: merchant,
          onSave: (changes) async {
            await widget.apiService.updateMerchant(
              merchantId: id,
              data: changes,
            );

            if (!mounted) return;

            setState(() {
              _updatedFields = {
                ...?_updatedFields,
                ...changes,
              };
            });
          },
        );
      },
    );

    if (!mounted || saved != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully.'),
      ),
    );
  }

  Future<void> _refreshProfile(
    Map<String, dynamic> merchant,
  ) async {
    if (_refreshing) return;

    final id = int.tryParse(
      merchant['id']?.toString() ?? '',
    );

    if (id == null) return;

    setState(() => _refreshing = true);

    try {
      final profile =
          await widget.apiService.fetchMerchantProfile(id);

      if (!mounted) return;

      setState(() {
        _updatedFields = profile;
        _refreshing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile refreshed.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() => _refreshing = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to refresh profile.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(merchantProfileProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (profile == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Merchant Profile'),
        ),
        body: const Center(
          child: Text('No merchant is signed in.'),
        ),
      );
    }

    final merchant = <String, dynamic>{
      ...profile,
      ...?_updatedFields,
    };

    final shopName = _value(
      merchant,
      'shop_name',
      fallback: 'Merchant',
    );

    final fields = [
      _ProfileInfo(
        icon: Icons.storefront_outlined,
        label: 'Shop Name',
        value: shopName,
      ),
      _ProfileInfo(
        icon: Icons.business_outlined,
        label: 'Business Name',
        value: _value(merchant, 'business_name'),
      ),
      _ProfileInfo(
        icon: Icons.person_outline,
        label: 'Owner Name',
        value: _value(merchant, 'owner_name'),
      ),
      _ProfileInfo(
        icon: Icons.email_outlined,
        label: 'Email Address',
        value: _value(merchant, 'email'),
      ),
      _ProfileInfo(
        icon: Icons.phone_outlined,
        label: 'Phone Number',
        value: _value(merchant, 'phone'),
      ),
      _ProfileInfo(
        icon: Icons.location_on_outlined,
        label: 'Address',
        value: _value(merchant, 'address'),
      ),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Merchant Profile'),
        actions: [
          IconButton(
            tooltip: 'Refresh profile',
            onPressed: _refreshing
                ? null
                : () => _refreshProfile(merchant),
            icon: _refreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.refresh),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = math.min(
                constraints.maxWidth,
                850.0,
              );

              final twoColumns = width >= 550;

              return Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: width,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(
                          context,
                          shopName,
                          _value(merchant, 'email'),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Business Information',
                          style: theme.textTheme.titleLarge
                              ?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                            side: BorderSide(
                              color: colors.outlineVariant,
                            ),
                          ),
                          child: Padding(
                            padding:
                                const EdgeInsets.all(20),
                            child: LayoutBuilder(
                              builder: (context, inner) {
                                final tileWidth = twoColumns
                                    ? (inner.maxWidth - 16) / 2
                                    : inner.maxWidth;

                                return Wrap(
                                  spacing: 16,
                                  runSpacing: 20,
                                  children: [
                                    for (final field in fields)
                                      SizedBox(
                                        width: tileWidth,
                                        child: _ProfileInfoTile(
                                          info: field,
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: () =>
                                _editProfile(merchant),
                            icon: const Icon(
                              Icons.edit_outlined,
                            ),
                            label: const Text('Edit Profile'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    String shopName,
    String email,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            CircleAvatar(
              radius: 38,
              backgroundColor: colors.primaryContainer,
              child: Text(
                shopName[0].toUpperCase(),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    shopName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(
                        alpha: 0.12,
                      ),
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.storefront,
                          size: 16,
                          color: Colors.green,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Merchant',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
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

// Profile information

class _ProfileInfo {
  const _ProfileInfo({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

class _ProfileInfoTile extends StatelessWidget {
  const _ProfileInfoTile({
    required this.info,
  });

  final _ProfileInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            info.icon,
            size: 21,
            color: colors.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                info.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                info.value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Edit profile dialog

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.merchant,
    required this.onSave,
  });

  final Map<String, dynamic> merchant;

  final Future<void> Function(
    Map<String, dynamic> changes,
  ) onSave;

  @override
  State<_EditProfileDialog> createState() =>
      _EditProfileDialogState();
}

class _EditProfileDialogState
    extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _ownerName;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _address;

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    _ownerName = TextEditingController(
      text: widget.merchant['owner_name']?.toString() ?? '',
    );

    _email = TextEditingController(
      text: widget.merchant['email']?.toString() ?? '',
    );

    _phone = TextEditingController(
      text: widget.merchant['phone']?.toString() ?? '',
    );

    _address = TextEditingController(
      text: widget.merchant['address']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _ownerName.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.onSave({
        'owner_name': _ownerName.text.trim(),
        'email': _email.text.trim(),
        'phone': _phone.text.trim(),
        'address': _address.text.trim(),
      });

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _saving = false;
        _error = error.toString().replaceFirst(
              'Exception: ',
              '',
            );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: const Text('Edit Merchant Profile'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _ownerName,
                    enabled: !_saving,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Owner Name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        _required(value, 'Owner name'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _email,
                    enabled: !_saving,
                    keyboardType:
                        TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(
                        Icons.email_outlined,
                      ),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final email =
                          value?.trim() ?? '';

                      if (!RegExp(
                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                      ).hasMatch(email)) {
                        return 'Enter a valid email';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phone,
                    enabled: !_saving,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(
                        Icons.phone_outlined,
                      ),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        _required(value, 'Phone number'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _address,
                    enabled: !_saving,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      prefixIcon: Icon(
                        Icons.location_on_outlined,
                      ),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        _required(value, 'Address'),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: TextStyle(
                        color: colors.error,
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
            onPressed: _saving
                ? null
                : () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: _saving ? null : _submit,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(
              _saving ? 'Saving...' : 'Save Changes',
            ),
          ),
        ],
      ),
    );
  }
}
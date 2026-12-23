import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/auth/bs_customer_auth_provider.dart';

class SettingsProfilePage extends ConsumerStatefulWidget {
  const SettingsProfilePage({super.key});

  @override
  ConsumerState<SettingsProfilePage> createState() =>
      _SettingsProfilePageState();
}

class _SettingsProfilePageState
    extends ConsumerState<SettingsProfilePage> {
  static const Color primaryColor = Color(0xFF0D6EFD);
  static const Color darkColor = Color(0xFF172B4D);
  static const Color backgroundColor = Color(0xFFF5F7FB);
  static const Color borderColor = Color(0xFFE9EDF3);

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://127.0.0.1:8000',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  bool isSaving = false;

  String _getField(dynamic customer, String field) {
    if (customer == null) return '';

    if (customer is Map) {
      return customer[field]?.toString() ?? '';
    }

    try {
      final value = customer.toJson();
      if (value is Map) {
        return value[field]?.toString() ?? '';
      }
    } catch (_) {
      // Return empty string when the field is unavailable.
    }

    return '';
  }

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String address,
  }) async {
    if (isSaving) return false;

    setState(() => isSaving = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('customer_auth_token');

      if (token == null || token.isEmpty) {
        throw Exception('Login session not found. Please login again.');
      }

      final response = await _dio.patch(
        '/api/auth/me/',
        data: {
          'name': name.trim(),
          'phone': phone.trim(),
          'address': address.trim(),
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      if (data['success'] != true) {
        throw Exception(
          data['message']?.toString() ?? 'Profile update failed.',
        );
      }

      final user = data['user'];

      if (user is! Map || user['profile'] is! Map) {
        throw Exception('Invalid updated profile response.');
      }

      final customer =
          Map<String, dynamic>.from(user['profile'] as Map);

      await prefs.setString(
        'customer_data',
        jsonEncode(customer),
      );

      if (!mounted) return true;

      ref.invalidate(customerProfileProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      return true;
    } on DioException catch (e) {
      if (!mounted) return false;

      debugPrint('PROFILE REQUEST URL: ${e.requestOptions.uri}');
      debugPrint('PROFILE REQUEST METHOD: ${e.requestOptions.method}');
      debugPrint('PROFILE STATUS: ${e.response?.statusCode}');
      debugPrint('PROFILE ERROR RESPONSE: ${e.response?.data}');

      final status = e.response?.statusCode;

      String message;

      if (status == 401) {
        message = 'Login session expired. Please login again.';
      } else if (status == 403) {
        message = 'You do not have permission to update profile.';
      } else if (status == 404) {
        message = 'Profile API not found: ${e.requestOptions.uri}';
      } else if (status == 400) {
        message = 'Please check your information: ${e.response?.data}';
      } else {
        message = 'Update failed: ${e.response?.data ?? e.message}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );

      return false;
    } catch (e) {
      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );

      return false;
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  void showEditDialog(Map<String, String> profile) {
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(
      text: profile['name'] ?? '',
    );
    final phoneController = TextEditingController(
      text: profile['phone'] ?? '',
    );
    final addressController = TextEditingController(
      text: profile['address'] ?? '',
    );

    showDialog(
      context: context,
      barrierDismissible: !isSaving,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Edit Profile',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: darkColor,
                ),
              ),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildTextField(
                          controller: nameController,
                          label: 'Full Name',
                          icon: Icons.person_outline,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your name.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: phoneController,
                          label: 'Phone Number',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your phone number.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: addressController,
                          label: 'Address',
                          icon: Icons.location_on_outlined,
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() {});

                          final success = await updateProfile(
                            name: nameController.text,
                            phone: phoneController.text,
                            address: addressController.text,
                          );

                          if (!mounted || !success) return;

                          Navigator.pop(dialogContext);
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      phoneController.dispose();
      addressController.dispose();
    });
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: primaryColor,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard({
    required String name,
    required String email,
    required String username,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: primaryColor.withValues(alpha: 0.1),
            child: const Icon(
              Icons.person,
              size: 45,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            name.isEmpty ? 'Customer' : name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkColor,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            email,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'CUSTOMER',
              style: TextStyle(
                color: primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (username.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '@$username',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInformationCard({
    required String name,
    required String email,
    required String phone,
    required String username,
    required String address,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Personal Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  showEditDialog({
                    'name': name,
                    'phone': phone,
                    'address': address,
                  });
                },
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Edit Profile'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _InfoRow(
            icon: Icons.person_outline,
            title: 'Full Name',
            value: name,
          ),
          _InfoRow(
            icon: Icons.email_outlined,
            title: 'Email Address',
            value: email,
          ),
          _InfoRow(
            icon: Icons.phone_outlined,
            title: 'Phone Number',
            value: phone,
          ),
          _InfoRow(
            icon: Icons.account_circle_outlined,
            title: 'Username',
            value: username,
          ),
          _InfoRow(
            icon: Icons.location_on_outlined,
            title: 'Address',
            value: address,
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 45,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                ref.invalidate(customerProfileProvider);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh Profile'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(customerProfileProvider);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stackTrace) => _buildError(error.toString()),
          data: (customer) {
            final name = _getField(customer, 'name');
            final email = _getField(customer, 'email');
            final phone = _getField(customer, 'phone');
            final username = _getField(customer, 'username');
            final address = _getField(customer, 'address');

            return LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 850;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 1100,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'My Profile',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: darkColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'View and manage your personal information.',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (isWide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 1,
                                  child: _buildProfileCard(
                                    name: name,
                                    email: email,
                                    username: username,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  flex: 2,
                                  child: _buildInformationCard(
                                    name: name,
                                    email: email,
                                    phone: phone,
                                    username: username,
                                    address: address,
                                  ),
                                ),
                              ],
                            )
                          else
                            Column(
                              children: [
                                _buildProfileCard(
                                  name: name,
                                  email: email,
                                  username: username,
                                ),
                                const SizedBox(height: 20),
                                _buildInformationCard(
                                  name: name,
                                  email: email,
                                  phone: phone,
                                  username: username,
                                  address: address,
                                ),
                              ],
                            ),
                          const SizedBox(height: 20),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                ref.invalidate(customerProfileProvider);
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text('Refresh Profile'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final bool showDivider;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: const Color(0xFF0D6EFD),
                size: 21,
              ),
              const SizedBox(width: 14),
              SizedBox(
                width: 125,
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    color: Color(0xFF172B4D),
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            color: Color(0xFFE9EDF3),
          ),
      ],
    );
  }
}
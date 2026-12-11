// merchant_profile_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

/// Merchant details returned by the backend after successful login.
final merchantProfileProvider =
    StateProvider<Map<String, dynamic>?>((ref) => null);

/// Signed merchant token returned by the backend after successful login.
final merchantTokenProvider =
    StateProvider<String?>((ref) => null);
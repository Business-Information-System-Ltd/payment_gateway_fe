// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../data/mapper/admin_mapper.dart';
// import '../../data/repository/admin_repository.dart';
// import '../../data/service/admin_api_service.dart';
// import '../../domain/model/admin.dart';

// final adminRepositoryProvider = Provider<AdminRepository>((ref) {
//   return const AdminRepository(AdminApiService(), AdminMapper());
// });

// final adminProfileProvider = FutureProvider<Admin>((ref) {
//   return ref.watch(adminRepositoryProvider).profile();
// });
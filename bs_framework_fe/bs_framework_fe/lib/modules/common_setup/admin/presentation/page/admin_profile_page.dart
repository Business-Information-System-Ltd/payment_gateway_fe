// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../controller/admin_profile_provider.dart';

// class AdminProfilePage extends ConsumerWidget {
//   const AdminProfilePage({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) => Scaffold(
//     appBar: AppBar(title: const Text('Admin Profile'), actions: [
//       IconButton(tooltip: 'Refresh', onPressed: () => ref.invalidate(adminProfileProvider), icon: const Icon(Icons.refresh)),
//     ]),
//     body: ref.watch(adminProfileProvider).when(
//       loading: () => const Center(child: CircularProgressIndicator()),
//       error: (error, stack) => Center(child: Text('Unable to load profile: $error')),
//       data: (admin) => Center(
//         child: ConstrainedBox(
//           constraints: const BoxConstraints(maxWidth: 600),
//           child: Card(
//             child: Padding(
//               padding: const EdgeInsets.all(24),
//               child: Column(mainAxisSize: MainAxisSize.min, children: [
//                 const CircleAvatar(radius: 36, child: Icon(Icons.person_outline, size: 36)),
//                 const SizedBox(height: 12),
//                 Text(admin.name, style: Theme.of(context).textTheme.headlineSmall),
//                 ListTile(title: const Text('Email'), subtitle: Text(admin.email)),
//                 ListTile(title: const Text('Gateway'), subtitle: Text(admin.gatewayId.toString())),
//                 ListTile(title: const Text('Role'), subtitle: Text(admin.role)),
//                 ListTile(title: const Text('Status'), subtitle: Text(admin.status)),
//                 ListTile(title: const Text('Created'), subtitle: Text(admin.createdAt?.toLocal().toString().split(' ').first ?? '—')),
//               ]),
//             ),
//           ),
//         ),
//       ),
//     ),
//   );
// }
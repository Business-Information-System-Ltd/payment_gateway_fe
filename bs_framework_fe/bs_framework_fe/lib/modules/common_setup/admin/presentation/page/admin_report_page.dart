// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../controller/admin_dashboard_provider.dart';
// import '../widget/admin_revenue_chart.dart';

// class AdminReportPage extends ConsumerWidget {
//   const AdminReportPage({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) => Scaffold(
//     appBar: AppBar(title: const Text('Reports'), actions: [
//       IconButton(tooltip: 'Refresh', onPressed: () => ref.invalidate(adminReportProvider), icon: const Icon(Icons.refresh)),
//     ]),
//     body: ref.watch(adminReportProvider).when(
//       loading: () => const Center(child: CircularProgressIndicator()),
//       error: (error, stack) => Center(child: Text('Unable to load report: $error')),
//       data: (data) {
//         final raw = data['revenue'];
//         final points = raw is List
//             ? raw.whereType<Map>().map((p) => Map<String, dynamic>.from(p)).toList()
//             : <Map<String, dynamic>>[];
//         return Padding(padding: const EdgeInsets.all(24), child: AdminRevenueChart(points: points));
//       },
//     ),
//   );
// }
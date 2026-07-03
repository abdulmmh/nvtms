import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router.dart';
import 'theme.dart';

// ConsumerWidget = component that can read Riverpod providers
// Like Angular's component with injected services
class NvtmsApp extends ConsumerWidget {
  const NvtmsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch = subscribe to provider (like Angular async pipe)
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'NVTMS Taxpayer Portal',
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

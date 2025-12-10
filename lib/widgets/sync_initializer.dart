import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ancora/providers/sync_provider.dart';

/// Widget that initializes sync service when the app starts
class SyncInitializer extends ConsumerStatefulWidget {
  final Widget child;
  
  const SyncInitializer({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<SyncInitializer> createState() => _SyncInitializerState();
}

class _SyncInitializerState extends ConsumerState<SyncInitializer> {
  @override
  void initState() {
    super.initState();
    
    // Initialize sync provider (auto-sync starts automatically in constructor)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(syncProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

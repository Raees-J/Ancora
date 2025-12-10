import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:ancora/services/sync_service.dart';
import 'package:ancora/services/isar_service.dart';
import 'package:ancora/providers/menu_provider.dart';

/// Provider for the SyncService instance
final syncServiceProvider = Provider<SyncService>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return SyncService(isarService);
});

/// Provider for connectivity status
final connectivityProvider = StreamProvider<bool>((ref) {
  final connectivity = Connectivity();
  
  return connectivity.onConnectivityChanged.map((results) {
    return results.any((result) => result != ConnectivityResult.none);
  });
});

/// Provider for sync status
class SyncNotifier extends StateNotifier<SyncState> {
  final SyncService _syncService;
  
  SyncNotifier(this._syncService) : super(const SyncState.idle()) {
    // Start automatic background sync
    _syncService.startAutoSync();
  }
  
  /// Manually trigger a sync
  Future<void> syncNow() async {
    state = const SyncState.syncing();
    
    final result = await _syncService.syncAll();
    
    if (result.success) {
      state = SyncState.success(
        message: result.message,
        transactionsSynced: result.transactionsSynced,
        menuItemsSynced: result.menuItemsSynced,
      );
    } else {
      state = SyncState.error(result.message);
    }
    
    // Reset to idle after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        state = const SyncState.idle();
      }
    });
  }
  
  @override
  void dispose() {
    _syncService.dispose();
    super.dispose();
  }
}

/// Provider for sync state
final syncProvider = StateNotifierProvider<SyncNotifier, SyncState>((ref) {
  final syncService = ref.watch(syncServiceProvider);
  return SyncNotifier(syncService);
});

/// Sync state representation
class SyncState {
  final SyncStatus status;
  final String message;
  final int transactionsSynced;
  final int menuItemsSynced;
  
  const SyncState({
    required this.status,
    this.message = '',
    this.transactionsSynced = 0,
    this.menuItemsSynced = 0,
  });
  
  const SyncState.idle() : this(status: SyncStatus.idle);
  
  const SyncState.syncing() : this(
    status: SyncStatus.syncing,
    message: 'Syncing...',
  );
  
  const SyncState.success({
    required String message,
    int transactionsSynced = 0,
    int menuItemsSynced = 0,
  }) : this(
    status: SyncStatus.success,
    message: message,
    transactionsSynced: transactionsSynced,
    menuItemsSynced: menuItemsSynced,
  );
  
  const SyncState.error(String message) : this(
    status: SyncStatus.error,
    message: message,
  );
}

/// Sync status enum
enum SyncStatus {
  idle,
  syncing,
  success,
  error,
}

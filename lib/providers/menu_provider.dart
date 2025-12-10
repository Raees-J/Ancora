import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ancora/models/menu_item.dart';
import 'package:ancora/services/isar_service.dart';

/// Provider for the IsarService instance
final isarServiceProvider = Provider<IsarService>((ref) {
  return IsarService();
});

/// State notifier for managing the menu
class MenuNotifier extends StateNotifier<List<MenuItem>> {
  final IsarService _isarService;
  
  MenuNotifier(this._isarService) : super([]) {
    // Load menu items on initialization
    _loadMenu();
  }
  
  /// Load all menu items from the database
  Future<void> _loadMenu() async {
    final items = await _isarService.getAllMenuItems();
    state = items;
  }
  
  /// Add a new menu item
  Future<void> addMenuItem(MenuItem item) async {
    await _isarService.saveMenuItem(item);
    // Refresh the menu after adding
    await _loadMenu();
  }
  
  /// Update an existing menu item
  Future<void> updateMenuItem(MenuItem item) async {
    await _isarService.updateMenuItem(item);
    await _loadMenu();
  }
  
  /// Delete a menu item
  Future<void> deleteMenuItem(int id) async {
    await _isarService.deleteMenuItem(id);
    await _loadMenu();
  }
  
  /// Refresh the menu from the database
  Future<void> refreshMenu() async {
    await _loadMenu();
  }
}

/// Provider for the menu state
final menuProvider = StateNotifierProvider<MenuNotifier, List<MenuItem>>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return MenuNotifier(isarService);
});

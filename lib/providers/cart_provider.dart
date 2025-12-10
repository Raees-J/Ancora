import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:ancora/models/line_item.dart';
import 'package:ancora/models/menu_item.dart';
import 'package:ancora/models/transaction.dart';
import 'package:ancora/services/isar_service.dart';
import 'package:ancora/providers/menu_provider.dart';

/// UUID generator for creating unique transaction IDs
const uuid = Uuid();

/// State notifier for managing the active order cart
class CartNotifier extends StateNotifier<List<LineItem>> {
  final IsarService _isarService;
  
  CartNotifier(this._isarService) : super([]);
  
  /// Add a menu item to the cart
  void addItem(MenuItem item) {
    // Check if item already exists in cart
    final existingIndex = state.indexWhere(
      (lineItem) => lineItem.productName == item.name,
    );
    
    if (existingIndex != -1) {
      // Item exists, increment quantity
      final updatedCart = [...state];
      updatedCart[existingIndex].quantity++;
      state = updatedCart;
    } else {
      // New item, add to cart
      state = [
        ...state,
        LineItem.create(
          productName: item.name,
          priceAtSale: item.price,
          quantity: 1,
        ),
      ];
    }
  }
  
  /// Remove a line item from the cart by index
  void removeItem(int index) {
    if (index < 0 || index >= state.length) return;
    final updatedCart = [...state];
    updatedCart.removeAt(index);
    state = updatedCart;
  }
  
  /// Increment quantity of an item at index
  void incrementQuantity(int index) {
    if (index < 0 || index >= state.length) return;
    final updatedCart = [...state];
    updatedCart[index].quantity++;
    state = updatedCart;
  }
  
  /// Decrease quantity of an item at index (or remove if quantity becomes 0)
  void decrementQuantity(int index) {
    if (index < 0 || index >= state.length) return;
    
    final updatedCart = [...state];
    if (updatedCart[index].quantity > 1) {
      updatedCart[index].quantity--;
      state = updatedCart;
    } else {
      // Remove item if quantity would become 0
      removeItem(index);
    }
  }
  
  /// Decrease quantity of an item (or remove if quantity becomes 0)
  /// @deprecated Use decrementQuantity(index) instead
  void decrementItem(LineItem item) {
    final index = state.indexOf(item);
    if (index == -1) return;
    decrementQuantity(index);
  }
  
  /// Clear the entire cart
  void clearCart() {
    state = [];
  }
  
  /// Calculate the total amount of the cart
  double get total {
    return state.fold(0.0, (sum, item) => sum + item.subtotal);
  }
  
  /// Checkout - save transaction and clear cart
  /// This is the critical method for local-first sales continuity
  Future<void> checkout(String paymentMethod) async {
    if (state.isEmpty) return;
    
    // Calculate total
    final totalAmount = total;
    
    // Create transaction with unique external ID for cloud sync
    final transaction = Transaction.create(
      externalId: uuid.v4(),
      timestamp: DateTime.now(),
      totalAmount: totalAmount,
      lineItems: [...state], // Create a copy of line items
      paymentMethod: paymentMethod,
      isSynced: false, // Always false for new transactions
    );
    
    // Save to local database
    await _isarService.saveNewTransaction(transaction);
    
    // Clear the cart after successful save
    clearCart();
  }
}

/// Provider for the cart state
final cartProvider = StateNotifierProvider<CartNotifier, List<LineItem>>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return CartNotifier(isarService);
});

/// Provider for cart total (computed value)
final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0.0, (sum, item) => sum + item.subtotal);
});

/// Provider for cart item count
final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity);
});

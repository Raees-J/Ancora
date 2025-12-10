import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ancora/models/menu_item.dart';
import 'package:ancora/models/line_item.dart';
import 'package:ancora/providers/menu_provider.dart';
import 'package:ancora/providers/cart_provider.dart';
import 'package:ancora/providers/sync_provider.dart';

/// Main POS Register Screen
/// Split into two panes: Products (left) and Cart (right)
class RegisterScreen extends ConsumerWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncProvider);
    final connectivity = ref.watch(connectivityProvider);
    final isSyncing = syncState.status == SyncStatus.syncing;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Blueprint - POS Register'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Connectivity indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: connectivity.when(
              data: (status) => Icon(
                status ? Icons.wifi : Icons.wifi_off,
                color: status ? Colors.green : Colors.red,
                size: 20,
              ),
              loading: () => const SizedBox(width: 20),
              error: (_, __) => const Icon(Icons.error, color: Colors.red, size: 20),
            ),
          ),
          
          // Sync button
          IconButton(
            icon: isSyncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.sync),
            onPressed: isSyncing
                ? null
                : () => ref.read(syncProvider.notifier).syncNow(),
            tooltip: 'Sync Now',
          ),
          
          // Reports navigation
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () => Navigator.pushNamed(context, '/reports'),
            tooltip: 'View Reports',
          ),
          
          // Display cart item count
          Consumer(
            builder: (context, ref, child) {
              final itemCount = ref.watch(cartItemCountProvider);
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'Items: $itemCount',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Row(
        children: [
          // Left Pane - Products Grid
          Expanded(
            flex: 2,
            child: ProductsPane(),
          ),
          
          // Divider
          const VerticalDivider(width: 1, thickness: 1),
          
          // Right Pane - Cart
          Expanded(
            flex: 1,
            child: CartPane(),
          ),
        ],
      ),
    );
  }
}

/// Left Pane - Products Grid
class ProductsPane extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuItems = ref.watch(menuProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    
    if (menuItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No menu items available',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                // Add sample items for testing
                _addSampleItems(ref);
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Sample Items'),
            ),
          ],
        ),
      );
    }
    
    // Group items by category
    final categories = <String, List<MenuItem>>{};
    for (final item in menuItems) {
      categories.putIfAbsent(item.category, () => []).add(item);
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories.keys.elementAt(index);
        final items = categories[category]!;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Header
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                category.toUpperCase(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            
            // Products Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: items.length,
              itemBuilder: (context, itemIndex) {
                final item = items[itemIndex];
                return ProductCard(
                  item: item,
                  onTap: () => cartNotifier.addItem(item),
                );
              },
            ),
            
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
  
  /// Add sample menu items for testing
  void _addSampleItems(WidgetRef ref) {
    final menuNotifier = ref.read(menuProvider.notifier);
    
    final sampleItems = [
      MenuItem.create(
        name: 'Burger',
        price: 8.99,
        category: 'Entrees',
        description: 'Classic beef burger',
      ),
      MenuItem.create(
        name: 'Fries',
        price: 3.99,
        category: 'Sides',
        description: 'Crispy french fries',
      ),
      MenuItem.create(
        name: 'Soda',
        price: 2.49,
        category: 'Drinks',
        description: 'Soft drink',
      ),
      MenuItem.create(
        name: 'Pizza',
        price: 12.99,
        category: 'Entrees',
        description: 'Large pepperoni pizza',
      ),
      MenuItem.create(
        name: 'Salad',
        price: 6.99,
        category: 'Sides',
        description: 'Fresh garden salad',
      ),
      MenuItem.create(
        name: 'Ice Cream',
        price: 4.49,
        category: 'Desserts',
        description: 'Vanilla ice cream',
      ),
    ];
    
    for (final item in sampleItems) {
      menuNotifier.addMenuItem(item);
    }
  }
}

/// Product Card Widget
class ProductCard extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onTap;
  
  const ProductCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Product Icon
              Icon(
                _getCategoryIcon(item.category),
                size: 40,
                color: Theme.of(context).colorScheme.primary,
              ),
              
              const SizedBox(height: 8),
              
              // Product Name
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 4),
              
              // Product Price
              Text(
                '\$${item.price.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'entrees':
        return Icons.restaurant;
      case 'sides':
        return Icons.fastfood;
      case 'drinks':
        return Icons.local_drink;
      case 'desserts':
        return Icons.cake;
      default:
        return Icons.shopping_basket;
    }
  }
}

/// Right Pane - Cart Display
class CartPane extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final cartTotal = ref.watch(cartTotalProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    
    return Container(
      color: Colors.grey[100],
      child: Column(
        children: [
          // Cart Header
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                const Icon(Icons.shopping_cart, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Current Order',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1, thickness: 1),
          
          // Cart Items List
          Expanded(
            child: cart.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Cart is empty',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return CartItemCard(
                        item: item,
                        onIncrement: () => cartNotifier.addItem(
                          MenuItem.create(
                            name: item.productName,
                            price: item.priceAtSale,
                            category: '',
                          ),
                        ),
                        onDecrement: () => cartNotifier.decrementItem(item),
                        onRemove: () => cartNotifier.removeItem(item),
                      );
                    },
                  ),
          ),
          
          // Cart Summary
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                // Subtotal
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Subtotal:',
                      style: TextStyle(fontSize: 18),
                    ),
                    Text(
                      '\$${cartTotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Checkout Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: cart.isEmpty
                        ? null
                        : () async {
                            // Show payment method dialog
                            final paymentMethod = await showDialog<String>(
                              context: context,
                              builder: (context) => const PaymentMethodDialog(),
                            );
                            
                            if (paymentMethod != null) {
                              await cartNotifier.checkout(paymentMethod);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Transaction saved - Payment: $paymentMethod'),
                                    backgroundColor: Colors.green,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: const Text('CHECKOUT'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cart Item Card Widget
class CartItemCard extends StatelessWidget {
  final LineItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;
  
  const CartItemCard({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Name and Remove Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.productName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.close, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Price and Quantity Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Unit Price
                Text(
                  '\$${item.priceAtSale.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                
                // Quantity Controls
                Row(
                  children: [
                    IconButton(
                      onPressed: onDecrement,
                      icon: const Icon(Icons.remove_circle_outline),
                      iconSize: 24,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${item.quantity}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onIncrement,
                      icon: const Icon(Icons.add_circle_outline),
                      iconSize: 24,
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 4),
            
            // Subtotal
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Subtotal: \$${item.subtotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Payment Method Dialog
class PaymentMethodDialog extends StatelessWidget {
  const PaymentMethodDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Select Payment Method',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Cash Button
          SizedBox(
            width: double.infinity,
            height: 80,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop('Cash'),
              icon: const Icon(Icons.attach_money, size: 32),
              label: const Text(
                'CASH',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Card Button
          SizedBox(
            width: double.infinity,
            height: 80,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop('Card'),
              icon: const Icon(Icons.credit_card, size: 32),
              label: const Text(
                'CARD',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCEL'),
        ),
      ],
    );
  }
}

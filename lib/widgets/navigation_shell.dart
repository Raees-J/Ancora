import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ancora/screens/modern_orders_screen.dart';
import 'package:ancora/screens/modern_tables_screen.dart';
import 'package:ancora/screens/reports_screen.dart';
import 'package:ancora/screens/refund_void_screen.dart';
import 'package:ancora/screens/discount_screen.dart';
import 'package:ancora/providers/auth_provider.dart';
import 'package:ancora/models/employee.dart';
import 'package:ancora/screens/pin_login_screen.dart';

/// Main navigation shell with side navigation bar
class NavigationShell extends ConsumerStatefulWidget {
  const NavigationShell({super.key});

  @override
  ConsumerState<NavigationShell> createState() => _NavigationShellState();
}

class _NavigationShellState extends ConsumerState<NavigationShell> {
  int _selectedIndex = 0;

  List<NavigationItem> _getFilteredNavItems(String role) {
    final allItems = [
      NavigationItem(
        icon: Icons.receipt_long,
        label: 'Orders',
        route: 'orders',
        requiredPermission: FeaturePermission.takeOrders,
      ),
      NavigationItem(
        icon: Icons.table_restaurant,
        label: 'Tables',
        route: 'tables',
        requiredPermission: FeaturePermission.takeOrders,
      ),
      NavigationItem(
        icon: Icons.analytics,
        label: 'Analytics',
        route: 'analytics',
        requiredPermission: FeaturePermission.viewReports,
      ),
      NavigationItem(
        icon: Icons.payment,
        label: 'Payments',
        route: 'payments',
        requiredPermission: FeaturePermission.processPayments,
      ),
    ];

    // Filter based on permissions
    return allItems.where((item) {
      return ref.read(authProvider.notifier).hasPermission(item.requiredPermission);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    
    if (!authState.isAuthenticated) {
      return const PinLoginScreen();
    }

    final employee = authState.employee!;
    final navItems = _getFilteredNavItems(employee.role);

    return Scaffold(
      body: Row(
        children: [
          // Side Navigation Bar
          Container(
            width: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2D),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(2, 0),
                ),
              ],
            ),
            child: Column(
              children: [
                // Logo/Brand
                Container(
                  height: 80,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.restaurant_menu,
                        color: Colors.white,
                        size: 32,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        employee.name.split(' ')[0],
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const Divider(color: Colors.white24, height: 1),
                
                // Navigation Items
                Expanded(
                  child: ListView.builder(
                    itemCount: navItems.length,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    itemBuilder: (context, index) {
                      final item = navItems[index];
                      final isSelected = _selectedIndex == index;
                      
                      return _buildNavItem(
                        item: item,
                        isSelected: isSelected,
                        onTap: () => setState(() => _selectedIndex = index),
                      );
                    },
                  ),
                ),
                
                const Divider(color: Colors.white24, height: 1),
                
                // Manager menu button
                if (employee.isManager)
                  _buildNavItem(
                    item: NavigationItem(
                      icon: Icons.admin_panel_settings,
                      label: 'Manager',
                      route: 'manager',
                      requiredPermission: FeaturePermission.viewReports,
                    ),
                    isSelected: false,
                    onTap: () => _showManagerMenu(context),
                  ),
                
                // Clock In/Out button
                if (!employee.isClockedIn)
                  _buildNavItem(
                    item: NavigationItem(
                      icon: Icons.login,
                      label: 'Clock In',
                      route: 'clockin',
                      requiredPermission: FeaturePermission.clockInOut,
                    ),
                    isSelected: false,
                    onTap: () async {
                      await ref.read(authProvider.notifier).clockIn();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Clocked in successfully')),
                        );
                      }
                    },
                  )
                else
                  _buildNavItem(
                    item: NavigationItem(
                      icon: Icons.logout,
                      label: 'Clock Out',
                      route: 'clockout',
                      requiredPermission: FeaturePermission.clockInOut,
                    ),
                    isSelected: false,
                    onTap: () async {
                      await ref.read(authProvider.notifier).clockOut();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Clocked out successfully')),
                        );
                      }
                    },
                  ),
                
                // Logout button
                _buildNavItem(
                  item: NavigationItem(
                    icon: Icons.exit_to_app,
                    label: 'Logout',
                    route: 'logout',
                    requiredPermission: FeaturePermission.takeOrders,
                  ),
                  isSelected: false,
                  onTap: () {
                    ref.read(authProvider.notifier).logout();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const PinLoginScreen(),
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
          
          // Main Content Area
          Expanded(
            child: _getScreenForIndex(_selectedIndex, navItems),
          ),
        ],
      ),
    );
  }

  void _showManagerMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Row(
              children: [
                const Icon(
                  Icons.admin_panel_settings,
                  color: Color(0xFF6C5DD3),
                  size: 28,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Manager Functions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildManagerMenuItem(
              context,
              icon: Icons.replay,
              title: 'Refunds & Voids',
              description: 'Process refunds and void transactions',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RefundVoidScreen(),
                  ),
                );
              },
            ),
            _buildManagerMenuItem(
              context,
              icon: Icons.local_offer,
              title: 'Apply Discount',
              description: 'Add discounts to current order',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DiscountScreen(),
                  ),
                );
              },
            ),
            _buildManagerMenuItem(
              context,
              icon: Icons.receipt_long,
              title: 'Cash Drawer',
              description: 'Open cash drawer (no sale)',
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cash drawer opened'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
            _buildManagerMenuItem(
              context,
              icon: Icons.assessment,
              title: 'Shift Report (Z-Report)',
              description: 'View and close shift',
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Shift report coming soon'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
          ),
        ),
      ),
    );
  }

  Widget _buildManagerMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF6C5DD3).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF6C5DD3),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required NavigationItem item,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: item.label,
      preferBelow: false,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 60,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF6C5DD3) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                item.icon,
                color: isSelected ? Colors.white : Colors.white60,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                item.label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white60,
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getScreenForIndex(int index, List<NavigationItem> navItems) {
    if (index >= navItems.length) return const ModernOrdersScreen();
    
    final route = navItems[index].route;
    switch (route) {
      case 'orders':
        return const ModernOrdersScreen();
      case 'tables':
        return const ModernTablesScreen();
      case 'analytics':
        return const ReportsScreen();
      case 'payments':
        return const PaymentsScreen();
      default:
        return const ModernOrdersScreen();
    }
  }
}

class NavigationItem {
  final IconData icon;
  final String label;
  final String route;
  final FeaturePermission requiredPermission;

  NavigationItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.requiredPermission,
  });
}

// Payments screen
class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: const Row(
              children: [
                Text(
                  'Manage Payments',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.payment, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Payment Management',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'View and manage all payment transactions',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

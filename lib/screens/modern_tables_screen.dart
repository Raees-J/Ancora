import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Table Management Screen
class ModernTablesScreen extends ConsumerWidget {
  const ModernTablesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Row(
              children: [
                const Text(
                  'Table Management',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const Spacer(),
                
                // Filter chips
                Chip(
                  label: const Text('All Tables (12)'),
                  backgroundColor: const Color(0xFF6C5DD3),
                  labelStyle: const TextStyle(color: Colors.white),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: const Text('Available (8)'),
                  backgroundColor: Colors.grey[200],
                ),
                const SizedBox(width: 8),
                Chip(
                  label: const Text('Occupied (4)'),
                  backgroundColor: Colors.grey[200],
                ),
              ],
            ),
          ),
          
          // Tables Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 1.2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                final tableNumber = 'A-${(index + 1).toString().padLeft(2, '0')}';
                final isOccupied = index % 3 == 0; // Mock data
                return _buildTableCard(tableNumber, isOccupied, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableCard(String tableNumber, bool isOccupied, int index) {
    final seats = [2, 4, 6, 8][(index % 4)];
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOccupied ? const Color(0xFFFF6B6B) : Colors.grey[300]!,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Status indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isOccupied
                    ? const Color(0xFFFF6B6B).withOpacity(0.1)
                    : const Color(0xFF00C853).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isOccupied ? 'Occupied' : 'Available',
                style: TextStyle(
                  color: isOccupied ? const Color(0xFFFF6B6B) : const Color(0xFF00C853),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Table icon and number
            Icon(
              Icons.table_restaurant,
              size: 48,
              color: isOccupied ? const Color(0xFFFF6B6B) : const Color(0xFF6C5DD3),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              tableNumber,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 4),
            
            Text(
              '$seats Seats',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            
            if (isOccupied) ...[
              const SizedBox(height: 8),
              Text(
                '\$${(45.50 + index * 12).toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6C5DD3),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

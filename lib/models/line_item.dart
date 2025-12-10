import 'package:isar/isar.dart';

part 'line_item.g.dart';

/// Embedded object representing a line item in a transaction
/// This is NOT a separate collection, but embedded within Transaction documents
@embedded
class LineItem {
  /// Product name at the time of sale
  late String productName;
  
  /// Price at the time of sale (captures historical pricing)
  late double priceAtSale;
  
  /// Quantity purchased
  late int quantity;
  
  /// Default constructor
  LineItem();
  
  /// Named constructor for easy creation
  LineItem.create({
    required this.productName,
    required this.priceAtSale,
    required this.quantity,
  });
  
  /// Calculate the subtotal for this line item
  double get subtotal => priceAtSale * quantity;
}

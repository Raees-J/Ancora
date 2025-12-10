import 'package:isar/isar.dart';

part 'menu_item.g.dart';

/// Core Isar collection representing a menu item/product
/// Designed for local-first architecture with cloud sync capability
@collection
class MenuItem {
  /// Local auto-increment ID
  Id id = Isar.autoIncrement;
  
  /// Product name - indexed for fast lookup
  @Index()
  late String name;
  
  /// Current price of the item
  late double price;
  
  /// Category for grouping (e.g., "Drinks", "Entrees", "Desserts")
  @Index()
  late String category;
  
  /// Optional description
  String description = '';
  
  /// Sync status flag - false when created locally, true after cloud sync
  @Index()
  bool isSynced = false;
  
  /// Default constructor
  MenuItem();
  
  /// Named constructor for easy creation
  MenuItem.create({
    required this.name,
    required this.price,
    required this.category,
    this.description = '',
    this.isSynced = false,
  });
}

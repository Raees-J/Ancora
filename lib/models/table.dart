import 'package:isar/isar.dart';

part 'table.g.dart';

/// Table model for restaurant table management
@collection
class RestaurantTable {
  Id id = Isar.autoIncrement;
  
  /// Table number/name
  @Index()
  late String tableNumber;
  
  /// Current status
  late String status; // Available, Occupied, Reserved
  
  /// Number of seats
  late int seats;
  
  /// Current order ID if occupied
  String? currentOrderId;
  
  /// Last updated timestamp
  late DateTime lastUpdated;
  
  /// Default constructor
  RestaurantTable();
  
  /// Named constructor
  RestaurantTable.create({
    required this.tableNumber,
    this.status = 'Available',
    required this.seats,
    this.currentOrderId,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();
}

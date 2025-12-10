import 'package:isar/isar.dart';
import 'package:ancora/models/line_item.dart';

part 'transaction.g.dart';

/// Core Isar collection representing a sales transaction
/// Designed for local-first architecture with cloud sync capability
@collection
class Transaction {
  /// Local auto-increment ID
  Id id = Isar.autoIncrement;
  
  /// External UUID for cloud sync - must be unique
  @Index(unique: true)
  late String externalId;
  
  /// Transaction timestamp - indexed for reporting queries
  @Index()
  late DateTime timestamp;
  
  /// Total amount of the transaction
  late double totalAmount;
  
  /// List of line items (embedded objects)
  late List<LineItem> lineItems;
  
  /// Sync status flag - false when created locally, true after cloud sync
  @Index()
  bool isSynced = false;
  
  /// Payment method used (Cash or Card)
  late String paymentMethod;
  
  /// Default constructor
  Transaction();
  
  /// Named constructor for easy creation
  Transaction.create({
    required this.externalId,
    required this.timestamp,
    required this.totalAmount,
    required this.lineItems,
    required this.paymentMethod,
    this.isSynced = false,
  });
}

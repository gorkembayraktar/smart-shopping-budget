import 'package:hive/hive.dart';
import 'shopping_item.dart';

part 'shopping_list.g.dart';

@HiveType(typeId: 2)
class ShoppingList extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double totalBudget;

  @HiveField(3)
  HiveList<ShoppingItem>? items;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  bool isArchived;

  @HiveField(6)
  DateTime? archivedAt;

  @HiveField(7, defaultValue: 'TRY')
  String currencyCode;

  ShoppingList({
    required this.id,
    required this.name,
    this.totalBudget = 0.0,
    this.items,
    required this.createdAt,
    this.isArchived = false,
    this.archivedAt,
    this.currencyCode = 'TRY',
  });
}

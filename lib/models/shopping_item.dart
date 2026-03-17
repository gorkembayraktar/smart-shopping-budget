import 'package:hive/hive.dart';

part 'shopping_item.g.dart';

@HiveType(typeId: 0)
class ShoppingItem extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String category;

  @HiveField(3)
  double estimatedPrice;

  @HiveField(4)
  bool isBought;

  @HiveField(5)
  int quantity;

  ShoppingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.estimatedPrice,
    this.isBought = false,
    this.quantity = 1,
  });
}

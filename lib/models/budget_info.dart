import 'package:hive/hive.dart';

part 'budget_info.g.dart';

@HiveType(typeId: 1)
class BudgetInfo extends HiveObject {
  @HiveField(0)
  double totalBudget;

  BudgetInfo({
    this.totalBudget = 0.0,
  });
}

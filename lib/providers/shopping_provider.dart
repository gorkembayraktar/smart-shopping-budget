import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/shopping_item.dart';
import '../models/budget_info.dart';

class ShoppingProvider extends ChangeNotifier {
  static const String _itemsBoxName = 'shopping_items';
  static const String _budgetBoxName = 'budget_info';
  static const String _budgetKey = 'current_budget';
  static const _uuid = Uuid();

  late Box<ShoppingItem> _itemsBox;
  late Box<BudgetInfo> _budgetBox;

  List<ShoppingItem> _items = [];

  // ── Getters ──────────────────────────────────────────────

  List<ShoppingItem> get items => _items;

  double get totalBudget {
    final info = _budgetBox.get(_budgetKey);
    return info?.totalBudget ?? 0.0;
  }

  double get totalSpent {
    return _items
        .where((item) => item.isBought)
        .fold(0.0, (sum, item) => sum + (item.estimatedPrice * item.quantity));
  }

  double get remainingBudget => totalBudget - totalSpent;

  double get budgetProgress {
    if (totalBudget <= 0) return 0.0;
    return (totalSpent / totalBudget).clamp(0.0, double.infinity);
  }

  bool get isBudgetExceeded => totalSpent > totalBudget && totalBudget > 0;

  // ── Initialization ───────────────────────────────────────

  Future<void> init() async {
    _itemsBox = await Hive.openBox<ShoppingItem>(_itemsBoxName);
    _budgetBox = await Hive.openBox<BudgetInfo>(_budgetBoxName);
    _items = _itemsBox.values.toList();
    notifyListeners();
  }

  // ── CRUD Operations ──────────────────────────────────────

  Future<void> addItem({
    required String name,
    required String category,
    required double estimatedPrice,
    int quantity = 1,
  }) async {
    final item = ShoppingItem(
      id: _uuid.v4(),
      name: name,
      category: category,
      estimatedPrice: estimatedPrice,
      quantity: quantity,
    );
    await _itemsBox.add(item);
    _items = _itemsBox.values.toList();
    notifyListeners();
  }

  Future<void> removeItem(ShoppingItem item) async {
    await item.delete();
    _items = _itemsBox.values.toList();
    notifyListeners();
  }

  Future<void> toggleBought(ShoppingItem item) async {
    item.isBought = !item.isBought;
    await item.save();
    _items = _itemsBox.values.toList();
    notifyListeners();
  }

  Future<void> updateItem(
    ShoppingItem item, {
    String? name,
    String? category,
    double? estimatedPrice,
    int? quantity,
  }) async {
    if (name != null) item.name = name;
    if (category != null) item.category = category;
    if (estimatedPrice != null) item.estimatedPrice = estimatedPrice;
    if (quantity != null) item.quantity = quantity;
    await item.save();
    _items = _itemsBox.values.toList();
    notifyListeners();
  }

  // ── Budget Operations ────────────────────────────────────

  Future<void> updateBudget(double newBudget) async {
    final info = _budgetBox.get(_budgetKey) ?? BudgetInfo();
    info.totalBudget = newBudget;
    await _budgetBox.put(_budgetKey, info);
    notifyListeners();
  }

  // ── List Management ──────────────────────────────────────

  Future<void> clearAllItems() async {
    await _itemsBox.clear();
    _items = [];
    notifyListeners();
  }
}

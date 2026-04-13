import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/shopping_item.dart';
import '../models/shopping_list.dart';
import 'currency_provider.dart';

class ShoppingProvider extends ChangeNotifier {
  static const String _listsBoxName = 'shopping_lists';
  static const String _itemsBoxName = 'shopping_items';
  static const String _selectedListKey = 'selected_list_id';
  static const _uuid = Uuid();

  late Box<ShoppingList> _listsBox;
  late Box<ShoppingItem> _itemsBox;
  late SharedPreferences _prefs;

  String? _selectedListId;

  // ── Getters ──────────────────────────────────────────────

  List<ShoppingList> get allLists => _listsBox.values.toList();

  List<ShoppingList> get activeLists =>
      allLists.where((list) => !list.isArchived).toList();

  List<ShoppingList> get archivedLists =>
      allLists.where((list) => list.isArchived).toList();

  ShoppingList? get selectedList {
    if (_selectedListId == null) return null;
    return _listsBox.get(_selectedListId);
  }

  List<ShoppingItem> get items {
    final list = selectedList;
    if (list == null || list.items == null) return [];
    return list.items!.toList();
  }

  double get totalBudget {
    return selectedList?.totalBudget ?? 0.0;
  }

  double get totalSpent {
    return items
        .where((item) => item.isBought)
        .fold(0.0, (sum, item) => sum + (item.estimatedPrice * item.quantity));
  }

  double get remainingBudget => totalBudget - totalSpent;

  double get budgetProgress {
    if (totalBudget <= 0) return 0.0;
    return (totalSpent / totalBudget).clamp(0.0, double.infinity);
  }

  bool get isBudgetExceeded => totalSpent > totalBudget && totalBudget > 0;

  String get selectedListCurrencyCode => selectedList?.currencyCode ?? 'TRY';

  String get selectedListCurrencySymbol =>
      CurrencyProvider.symbolFor(selectedListCurrencyCode);

  String formatCurrency(double value) =>
      CurrencyProvider.format(value, selectedListCurrencyCode);

  // ── Initialization ───────────────────────────────────────

  Future<void> init() async {
    _listsBox = await Hive.openBox<ShoppingList>(_listsBoxName);
    _itemsBox = await Hive.openBox<ShoppingItem>(_itemsBoxName);
    _prefs = await SharedPreferences.getInstance();

    _selectedListId = _prefs.getString(_selectedListKey);

    // İlk açılışta veya seçili liste yoksa/silinmişse
    if (_selectedListId == null || !_listsBox.containsKey(_selectedListId)) {
      if (activeLists.isNotEmpty) {
        await selectList(activeLists.first.id);
      } else {
        await createList(name: 'Varsayılan Liste');
      }
    } else {
      notifyListeners();
    }
  }

  // ── List Operations ──────────────────────────────────────

  Future<void> selectList(String id) async {
    _selectedListId = id;
    await _prefs.setString(_selectedListKey, id);
    notifyListeners();
  }

  Future<void> createList({
    required String name,
    double budget = 0.0,
    String currencyCode = 'TRY',
  }) async {
    final newList = ShoppingList(
      id: _uuid.v4(),
      name: name,
      totalBudget: budget,
      currencyCode: currencyCode,
      createdAt: DateTime.now(),
      items: HiveList(_itemsBox),
    );
    await _listsBox.put(newList.id, newList);
    await selectList(newList.id);
  }

  Future<void> updateListInfo(
    String name,
    double budget, {
    String currencyCode = 'TRY',
  }) async {
    final list = selectedList;
    if (list != null) {
      list.name = name;
      list.totalBudget = budget;
      list.currencyCode = currencyCode;
      await list.save();
      notifyListeners();
    }
  }

  Future<void> archiveSelectedList() async {
    final list = selectedList;
    if (list != null) {
      list.isArchived = true;
      list.archivedAt = DateTime.now();
      await list.save();

      // Arşive gittikten sonra başka bir aktif liste seçelim
      if (activeLists.isNotEmpty) {
        await selectList(activeLists.first.id);
      } else {
        // Hepsi arşive gittiyse yeni boş liste açalım
        await createList(name: 'Yeni Liste');
      }
    }
  }

  Future<void> deleteList(ShoppingList list) async {
    // Önce içindeki itemleri temizle
    if (list.items != null) {
      final itemsToDelete = list.items!.toList();
      for (var item in itemsToDelete) {
        await item.delete();
      }
    }
    
    // Sonra listeyi sil
    final wasSelected = _selectedListId == list.id;
    await _listsBox.delete(list.id);

    if (wasSelected) {
      if (activeLists.isNotEmpty) {
        await selectList(activeLists.first.id);
      } else {
        await createList(name: 'Varsayılan Liste');
      }
    } else {
      notifyListeners();
    }
  }

  Future<void> restoreList(ShoppingList list, List<ShoppingItem> items) async {
    // Önce itemleri kutuya geri koy
    for (var item in items) {
      await _itemsBox.put(item.id, item);
    }
    
    // Sonra listeyi kutuya geri koy
    await _listsBox.put(list.id, list);
    
    // items listesini HiveList olarak bağla
    list.items = HiveList(_itemsBox);
    list.items!.addAll(items);
    await list.save();
    
    notifyListeners();
  }

  Future<void> clearAllData() async {
    // Tüm itemleri ve listeleri sil
    await _itemsBox.clear();
    await _listsBox.clear();
    
    // Varsayılan boş bir liste ile başlat
    await createList(name: 'Varsayılan Liste');
  }

  // ── Item Operations ──────────────────────────────────────

  Future<void> addItem({
    required String name,
    required String category,
    required double estimatedPrice,
    int quantity = 1,
  }) async {
    final list = selectedList;
    if (list == null) return;

    final item = ShoppingItem(
      id: _uuid.v4(),
      name: name,
      category: category,
      estimatedPrice: estimatedPrice,
      quantity: quantity,
    );
    
    await _itemsBox.put(item.id, item);
    
    // items listesi null ise yeni oluştur
    list.items ??= HiveList(_itemsBox);
    list.items!.add(item);
    
    await list.save();
    notifyListeners();
  }

  Future<void> removeItem(ShoppingItem item) async {
    final list = selectedList;
    if (list != null && list.items != null) {
      list.items!.remove(item);
      await list.save();
      await item.delete();
      notifyListeners();
    }
  }

  Future<void> toggleBought(ShoppingItem item) async {
    item.isBought = !item.isBought;
    await item.save();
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
    notifyListeners();
  }
}

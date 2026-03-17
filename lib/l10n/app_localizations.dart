import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('tr'),
  ];

  String get languageCode => locale.languageCode;

  // ── All translatable strings ─────────────────────────────

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // App
      'appTitle': 'Smart Shopping',
      'appVersion': 'Smart Shopping & Budget v2.0.0 (Multi-List)',

      // Bottom Nav
      'history': 'History',
      'settings': 'Settings',

      // List Selector
      'selectList': 'Select List',
      'activeListCount': '{count} active list(s)',
      'edit': 'Edit',
      'complete': 'Complete',
      'createNewList': 'Create New List',

      // Archive Dialog
      'completeList': 'Complete List',
      'completeListConfirm':
          'Do you want to complete this shopping list and send it to the archive (history)?',
      'cancel': 'CANCEL',
      'yesComplete': 'YES, COMPLETE',
      'listArchived': 'List moved to archive',

      // Budget Summary
      'totalBudget': 'Total Budget',
      'spent': 'Spent',
      'remaining': 'Remaining',
      'budgetExceeded': 'Budget exceeded!',

      // Empty State
      'noItemsYet': 'No items added yet',
      'startCreating': 'Start creating your shopping list!',

      // Item Card
      'editAction': 'Edit',
      'deleteAction': 'Delete',
      'itemDeleted': '{name} deleted',
      'undo': 'UNDO',

      // Add Item Sheet
      'editProduct': 'Edit Product',
      'addNewProduct': 'Add New Product',
      'productName': 'Product Name',
      'enterProductName': 'Please enter product name',
      'category': 'Category',
      'price': 'Price ({currency})',
      'enterPrice': 'Enter price',
      'validPrice': 'Enter valid price',
      'quantity': 'Quantity',
      'enterQuantity': 'Enter quantity',
      'validQuantity': 'Valid quantity',
      'update': 'Update',
      'addToList': 'Add to List',

      // Categories
      'catMarket': 'Market',
      'catGreengrocer': 'Greengrocer',
      'catButcher': 'Butcher',
      'catBakery': 'Bakery',
      'catOther': 'Other',

      // List Settings Dialog
      'createListTitle': 'Create New List',
      'listSettings': 'List Settings',
      'listName': 'List Name (e.g., October Market)',
      'listNameEmpty': 'List name cannot be empty',
      'targetBudget': 'Target Budget ({currency})',
      'enterBudget': 'Enter budget',
      'validNumber': 'Enter a valid number',
      'save': 'SAVE',

      // History Screen
      'pastShopping': 'Past Shopping',
      'noCompletedShopping': 'No completed shopping yet',
      'created': 'Created',
      'completed': 'Completed',
      'itemsBought': '{bought} / {total} items bought',
      'spentLabel': 'Spent: {currency}{amount}',
      'budgetLabel': 'Budget: {currency}{amount}',
      'noItemsInList': 'No items in this list.',
      'listDeleted': '{name} deleted',

      // Settings Screen
      'dataManagement': 'Data Management',
      'deleteAllData': 'Delete All Data (Hard Reset)',
      'deleteAllTitle': 'Delete All Data',
      'deleteAllConfirm':
          'All shopping lists including history will be deleted. This action cannot be undone. Are you sure?',
      'cancelBtn': 'Cancel',
      'deleteBtn': 'Delete',
      'allDataDeleted': 'All data deleted',
      'language': 'Language',
      'languageSubtitle': 'App display language',
      'english': 'English',
      'turkish': 'Türkçe',
      'deviceLanguage': 'Device Language',
      'currency': 'Currency',
      'currencySubtitle': 'App display currency',

      // Month Names
      'jan': 'January', 'feb': 'February', 'mar': 'March',
      'apr': 'April', 'may': 'May', 'jun': 'June',
      'jul': 'July', 'aug': 'August', 'sep': 'September',
      'oct': 'October', 'nov': 'November', 'dec': 'December',

      // Provider default names
      'defaultList': 'Default List',
      'newList': 'New List',
    },
    'tr': {
      // App
      'appTitle': 'Smart Shopping',
      'appVersion': 'Smart Shopping & Budget v2.0.0 (Multi-List)',

      // Bottom Nav
      'history': 'Geçmiş',
      'settings': 'Ayarlar',

      // List Selector
      'selectList': 'Liste Seçin',
      'activeListCount': '{count} aktif liste',
      'edit': 'Düzenle',
      'complete': 'Tamamla',
      'createNewList': 'Yeni Liste Oluştur',

      // Archive Dialog
      'completeList': 'Listeyi Tamamla',
      'completeListConfirm':
          'Bu alışveriş listesini tamamlayıp arşive (geçmişe) göndermek istiyor musunuz?',
      'cancel': 'İPTAL',
      'yesComplete': 'EVET, TAMAMLA',
      'listArchived': 'Liste arşive taşındı',

      // Budget Summary
      'totalBudget': 'Toplam Bütçe',
      'spent': 'Harcanan',
      'remaining': 'Kalan',
      'budgetExceeded': 'Bütçe aşıldı!',

      // Empty State
      'noItemsYet': 'Henüz ürün eklenmedi',
      'startCreating': 'Alışveriş listeni oluşturmaya başla!',

      // Item Card
      'editAction': 'Düzenle',
      'deleteAction': 'Sil',
      'itemDeleted': '{name} silindi',
      'undo': 'GERİ AL',

      // Add Item Sheet
      'editProduct': 'Ürünü Düzenle',
      'addNewProduct': 'Yeni Ürün Ekle',
      'productName': 'Ürün Adı',
      'enterProductName': 'Lütfen ürün adı girin',
      'category': 'Kategori',
      'price': 'Fiyat ({currency})',
      'enterPrice': 'Fiyat girin',
      'validPrice': 'Geçerli fiyat girin',
      'quantity': 'Adet',
      'enterQuantity': 'Adet girin',
      'validQuantity': 'Geçerli adet',
      'update': 'Güncelle',
      'addToList': 'Listeye Ekle',

      // Categories
      'catMarket': 'Market',
      'catGreengrocer': 'Manav',
      'catButcher': 'Kasap',
      'catBakery': 'Fırın',
      'catOther': 'Diğer',

      // List Settings Dialog
      'createListTitle': 'Yeni Liste Oluştur',
      'listSettings': 'Liste Ayarları',
      'listName': 'Liste Adı (örn: Ekim Market)',
      'listNameEmpty': 'Liste adı boş olamaz',
      'targetBudget': 'Hedef Bütçe ({currency})',
      'enterBudget': 'Bütçe giriniz',
      'validNumber': 'Geçerli bir sayı giriniz',
      'save': 'KAYDET',

      // History Screen
      'pastShopping': 'Geçmiş Alışverişler',
      'noCompletedShopping': 'Henüz tamamlanmış alışverişin yok',
      'created': 'Oluşturma',
      'completed': 'Tamamlanma',
      'itemsBought': '{bought} / {total} ürün alındı',
      'spentLabel': 'Harcanan: {currency}{amount}',
      'budgetLabel': 'Bütçe: {currency}{amount}',
      'noItemsInList': 'Bu listede ürün yok.',
      'listDeleted': '{name} silindi',

      // Settings Screen
      'dataManagement': 'Veri Yönetimi',
      'deleteAllData': 'Tüm Verileri Sil (Hard Reset)',
      'deleteAllTitle': 'Tüm Verileri Sil',
      'deleteAllConfirm':
          'Geçmiş dahil tüm alışveriş listeleri silinecek. Bu işlem geri alınamaz. Emin misiniz?',
      'cancelBtn': 'İptal',
      'deleteBtn': 'Sil',
      'allDataDeleted': 'Tüm veriler silindi',
      'language': 'Dil',
      'languageSubtitle': 'Uygulama görüntüleme dili',
      'english': 'English',
      'turkish': 'Türkçe',
      'deviceLanguage': 'Cihaz Dili',
      'currency': 'Para Birimi',
      'currencySubtitle': 'Uygulama para birimi',

      // Month Names
      'jan': 'Ocak', 'feb': 'Şubat', 'mar': 'Mart',
      'apr': 'Nisan', 'may': 'Mayıs', 'jun': 'Haziran',
      'jul': 'Temmuz', 'aug': 'Ağustos', 'sep': 'Eylül',
      'oct': 'Ekim', 'nov': 'Kasım', 'dec': 'Aralık',

      // Provider default names
      'defaultList': 'Varsayılan Liste',
      'newList': 'Yeni Liste',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']![key] ??
        key;
  }

  String translateWithArgs(String key, Map<String, String> args) {
    var result = translate(key);
    args.forEach((argKey, argValue) {
      result = result.replaceAll('{$argKey}', argValue);
    });
    return result;
  }

  // ── Convenience getters ──────────────────────────────────

  String get appTitle => translate('appTitle');
  String get historyNav => translate('history');
  String get settingsNav => translate('settings');
  String get selectList => translate('selectList');
  String activeListCount(int count) =>
      translateWithArgs('activeListCount', {'count': count.toString()});
  String get edit => translate('edit');
  String get complete => translate('complete');
  String get createNewList => translate('createNewList');
  String get completeList => translate('completeList');
  String get completeListConfirm => translate('completeListConfirm');
  String get cancel => translate('cancel');
  String get yesComplete => translate('yesComplete');
  String get listArchived => translate('listArchived');
  String get totalBudget => translate('totalBudget');
  String get spent => translate('spent');
  String get remaining => translate('remaining');
  String get budgetExceeded => translate('budgetExceeded');
  String get noItemsYet => translate('noItemsYet');
  String get startCreating => translate('startCreating');
  String get editAction => translate('editAction');
  String get deleteAction => translate('deleteAction');
  String itemDeleted(String name) =>
      translateWithArgs('itemDeleted', {'name': name});
  String get undo => translate('undo');
  String get editProduct => translate('editProduct');
  String get addNewProduct => translate('addNewProduct');
  String get productName => translate('productName');
  String get enterProductName => translate('enterProductName');
  String get categoryLabel => translate('category');
  String priceLabel(String currencySymbol) =>
      translateWithArgs('price', {'currency': currencySymbol});
  String get enterPrice => translate('enterPrice');
  String get validPrice => translate('validPrice');
  String get quantity => translate('quantity');
  String get enterQuantity => translate('enterQuantity');
  String get validQuantity => translate('validQuantity');
  String get update => translate('update');
  String get addToList => translate('addToList');

  // Categories
  String get catMarket => translate('catMarket');
  String get catGreengrocer => translate('catGreengrocer');
  String get catButcher => translate('catButcher');
  String get catBakery => translate('catBakery');
  String get catOther => translate('catOther');

  List<String> get categories => [
        catMarket,
        catGreengrocer,
        catButcher,
        catBakery,
        catOther,
      ];

  // List Settings
  String get createListTitle => translate('createListTitle');
  String get listSettings => translate('listSettings');
  String get listName => translate('listName');
  String get listNameEmpty => translate('listNameEmpty');
  String targetBudgetLabel(String currencySymbol) =>
      translateWithArgs('targetBudget', {'currency': currencySymbol});
  String get enterBudget => translate('enterBudget');
  String get validNumber => translate('validNumber');
  String get save => translate('save');

  // History
  String get pastShopping => translate('pastShopping');
  String get noCompletedShopping => translate('noCompletedShopping');
  String get created => translate('created');
  String get completed => translate('completed');
  String itemsBought(int bought, int total) => translateWithArgs(
      'itemsBought', {'bought': bought.toString(), 'total': total.toString()});
  String spentLabel(String amount, String currencySymbol) =>
      translateWithArgs('spentLabel', {'amount': amount, 'currency': currencySymbol});
  String budgetLabel(String amount, String currencySymbol) =>
      translateWithArgs('budgetLabel', {'amount': amount, 'currency': currencySymbol});
  String get noItemsInList => translate('noItemsInList');
  String listDeleted(String name) =>
      translateWithArgs('listDeleted', {'name': name});

  // Settings
  String get dataManagement => translate('dataManagement');
  String get deleteAllData => translate('deleteAllData');
  String get deleteAllTitle => translate('deleteAllTitle');
  String get deleteAllConfirm => translate('deleteAllConfirm');
  String get cancelBtn => translate('cancelBtn');
  String get deleteBtn => translate('deleteBtn');
  String get allDataDeleted => translate('allDataDeleted');
  String get language => translate('language');
  String get languageSubtitle => translate('languageSubtitle');
  String get english => translate('english');
  String get turkish => translate('turkish');
  String get deviceLanguage => translate('deviceLanguage');
  String get appVersion => translate('appVersion');
  String get currencySettingLabel => translate('currency');
  String get currencySubtitle => translate('currencySubtitle');

  // Month Names
  String getMonthName(int month) {
    const keys = [
      '', 'jan', 'feb', 'mar', 'apr', 'may', 'jun',
      'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
    ];
    if (month < 1 || month > 12) return '';
    return translate(keys[month]);
  }

  // Provider defaults
  String get defaultList => translate('defaultList');
  String get newList => translate('newList');
}

// ── Delegate ───────────────────────────────────────────────

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'tr'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

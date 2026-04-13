import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/currency_provider.dart';
import '../providers/shopping_provider.dart';

class ListSettingsDialog extends StatefulWidget {
  final bool isCreating;

  const ListSettingsDialog({super.key, this.isCreating = false});

  @override
  State<ListSettingsDialog> createState() => _ListSettingsDialogState();
}

class _ListSettingsDialogState extends State<ListSettingsDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _budgetController;
  late String _selectedCurrencyCode;

  @override
  void initState() {
    super.initState();
    final provider = context.read<ShoppingProvider>();
    final list = provider.selectedList;

    _nameController = TextEditingController(
      text: widget.isCreating ? '' : (list?.name ?? ''),
    );
    _budgetController = TextEditingController(
      text: widget.isCreating ? '' : (list?.totalBudget.toString() ?? '0.0'),
    );
    // Mevcut listede kayıtlı para birimi veya varsayılan TRY
    _selectedCurrencyCode =
        widget.isCreating ? 'TRY' : (list?.currencyCode ?? 'TRY');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<ShoppingProvider>();
      final name = _nameController.text.trim();
      final budgetStr = _budgetController.text.trim().replaceAll(',', '.');
      final budget = double.tryParse(budgetStr) ?? 0.0;

      if (widget.isCreating) {
        provider.createList(
          name: name,
          budget: budget,
          currencyCode: _selectedCurrencyCode,
        );
      } else {
        provider.updateListInfo(
          name,
          budget,
          currencyCode: _selectedCurrencyCode,
        );
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final selectedCurrency = CurrencyProvider.currencies.firstWhere(
      (c) => c.code == _selectedCurrencyCode,
    );

    return AlertDialog(
      title: Text(
        widget.isCreating ? l10n.createListTitle : l10n.listSettings,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Ad ────────────────────────────────────────
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.listName,
                border: const OutlineInputBorder(),
              ),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? l10n.listNameEmpty : null,
            ),
            const SizedBox(height: 16),

            // ── Para Birimi ───────────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colorScheme.outline),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _selectedCurrencyCode,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() => _selectedCurrencyCode = newValue);
                    }
                  },
                  items: CurrencyProvider.currencies
                      .map<DropdownMenuItem<String>>((CurrencyOption c) {
                    return DropdownMenuItem<String>(
                      value: c.code,
                      child: Row(
                        children: [
                          Text(c.flag,
                              style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 10),
                          Text(
                            '${c.name} (${c.symbol})',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Bütçe ─────────────────────────────────────
            TextFormField(
              controller: _budgetController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.targetBudgetLabel(selectedCurrency.symbol),
                border: const OutlineInputBorder(),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) return l10n.enterBudget;
                final budgetStr = val.trim().replaceAll(',', '.');
                if (double.tryParse(budgetStr) == null) return l10n.validNumber;
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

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
        provider.createList(name: name, budget: budget);
      } else {
        provider.updateListInfo(name, budget);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currency = context.watch<CurrencyProvider>();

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
            TextFormField(
              controller: _budgetController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.targetBudgetLabel(currency.symbol),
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

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/currency_provider.dart';
import '../providers/shopping_provider.dart';
import '../models/shopping_item.dart';
import '../models/shopping_list.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.pastShopping,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      body: Consumer<ShoppingProvider>(
        builder: (context, provider, _) {
          final archivedLists = provider.archivedLists;

          if (archivedLists.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.history,
                    size: 80,
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noCompletedShopping,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            );
          }

          // Sort by archive date descending (newest first)
          archivedLists.sort((a, b) {
            final dateA = a.archivedAt ?? a.createdAt;
            final dateB = b.archivedAt ?? b.createdAt;
            return dateB.compareTo(dateA);
          });

          // Group by Month and Year
          final Map<String, List<ShoppingList>> groupedLists = {};
          final List<String> monthKeys = [];

          for (var list in archivedLists) {
            final date = list.archivedAt ?? list.createdAt;
            final key = '${date.year} ${l10n.getMonthName(date.month)}';
            if (!groupedLists.containsKey(key)) {
              groupedLists[key] = [];
              monthKeys.add(key);
            }
            groupedLists[key]!.add(list);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: monthKeys.length,
            itemBuilder: (context, groupIndex) {
              final monthKey = monthKeys[groupIndex];
              final listsInMonth = groupedLists[monthKey]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                    child: Text(
                      monthKey,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  ...listsInMonth.map((list) => _ArchivedListCard(list: list)),
                  const SizedBox(height: 16),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ArchivedListCard extends StatelessWidget {
  final ShoppingList list;

  const _ArchivedListCard({required this.list});

  String _formatDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year;
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d.$m.$y $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final currencySymbol = CurrencyProvider.symbolFor(list.currencyCode);
    
    
    // Calculate spent only from bought items
    double spent = 0;
    int boughtCount = 0;
    int totalCount = list.items?.length ?? 0;
    final List<ShoppingItem> itemsBackup = list.items?.toList() ?? [];

    if (list.items != null) {
      for (var item in list.items!) {
        if (item.isBought) {
          spent += (item.estimatedPrice * item.quantity);
          boughtCount++;
        }
      }
    }

    final bool exceeded = spent > list.totalBudget && list.totalBudget > 0;
    
    return Dismissible(
      key: ValueKey('dismiss_${list.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: colorScheme.error),
      ),
      onDismissed: (_) {
        context.read<ShoppingProvider>().deleteList(list);
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.listDeleted(list.name)),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () {
                context.read<ShoppingProvider>().restoreList(list, itemsBackup);
              },
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: ExpansionTile(
          shape: const Border(),
          title: Text(
            list.name,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_month_outlined, size: 14, color: colorScheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(
                      '${l10n.created}: ${_formatDateTime(list.createdAt)}',
                      style: GoogleFonts.poppins(fontSize: 11, color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              if (list.archivedAt != null) ...[
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.check_circle_outline, size: 14, color: colorScheme.primary),
                    const SizedBox(width: 4),
                    Text(
                      '${l10n.completed}: ${_formatDateTime(list.archivedAt!)}',
                      style: GoogleFonts.poppins(
                        fontSize: 11, 
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Text(
                l10n.itemsBought(boughtCount, totalCount),
                style: GoogleFonts.poppins(fontSize: 13),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l10n.spentLabel(spent.toStringAsFixed(2), currencySymbol),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: exceeded ? colorScheme.error : colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      )),
                  Text(l10n.budgetLabel(list.totalBudget.toStringAsFixed(2), currencySymbol),
                      style: GoogleFonts.poppins(fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
        children: [
          const Divider(),
          if (list.items == null || list.items!.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(l10n.noItemsInList),
            )
          else
            ...list.items!.map((item) {
              return ListTile(
                dense: true,
                leading: Icon(
                  item.isBought ? Icons.check_circle : Icons.cancel,
                  color: item.isBought ? colorScheme.primary : colorScheme.error,
                  size: 20,
                ),
                title: Text(
                  item.name,
                  style: GoogleFonts.poppins(
                    decoration: item.isBought ? null : TextDecoration.lineThrough,
                    color: item.isBought ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
                  ),
                ),
                trailing: Text(
                  CurrencyProvider.format(item.estimatedPrice * item.quantity, list.currencyCode),
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

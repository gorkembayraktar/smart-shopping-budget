import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/shopping_item.dart';
import '../providers/currency_provider.dart';
import '../providers/shopping_provider.dart';
import 'add_item_sheet.dart';
import 'list_settings_dialog.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context).appTitle,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: colorScheme.primary,
          ),
        ),
      ),
      body: Consumer<ShoppingProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              _ListSelectorCard(provider: provider),
              _BudgetSummaryCard(provider: provider),
              Expanded(
                child: provider.items.isEmpty
                    ? _EmptyState()
                    : _ItemList(provider: provider),
              ),
            ],
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        height: 64,
        width: 64,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [
              Color(0xFFC5A059),
              Color(0xFFF1D18A),
              Color(0xFFD4AF37),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD4AF37).withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => _showAddItemSheet(context),
          elevation: 0,
          backgroundColor: Colors.transparent,
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          splashColor: Colors.white24,
          shape: const CircleBorder(),
          child: const Icon(Icons.add_rounded, size: 36, color: Colors.white),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 12,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        elevation: 8,
        child: Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BottomNavItem(
                icon: Icons.history_rounded,
                label: AppLocalizations.of(context).historyNav,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                ),
              ),
              const SizedBox(width: 48), // Space for FAB
              _BottomNavItem(
                icon: Icons.settings_rounded,
                label: AppLocalizations.of(context).settingsNav,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddItemSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const AddItemSheet(),
    );
  }

}

// ── List Selector Card ─────────────────────────────────────

class _ListSelectorCard extends StatefulWidget {
  final ShoppingProvider provider;

  const _ListSelectorCard({required this.provider});

  @override
  State<_ListSelectorCard> createState() => _ListSelectorCardState();
}

class _ListSelectorCardState extends State<_ListSelectorCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _arrowController;
  late Animation<double> _arrowTurn;

  @override
  void initState() {
    super.initState();
    _arrowController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _arrowTurn = Tween<double>(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(parent: _arrowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _arrowController.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _arrowController.forward();
      } else {
        _arrowController.reverse();
      }
    });
  }

  void _showArchiveDialog(BuildContext context) {
    final provider = widget.provider;
    if (provider.selectedList == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).completeList,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text(AppLocalizations.of(context).completeListConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(AppLocalizations.of(context).cancel)),
          FilledButton(
            onPressed: () {
              provider.archiveSelectedList();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppLocalizations.of(context).listArchived)),
              );
            },
            child: Text(AppLocalizations.of(context).yesComplete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final provider = widget.provider;
    final selectedList = provider.selectedList;
    final activeLists = provider.activeLists;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header: List name + action buttons ──────────
          InkWell(
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
              child: Row(
                children: [
                  // List icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFC5A059), Color(0xFFD4AF37)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.list_alt_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),

                  // List name + dropdown arrow
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedList?.name ?? AppLocalizations.of(context).selectList,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          children: [
                            Text(
                              AppLocalizations.of(context).activeListCount(activeLists.length),
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 4),
                            RotationTransition(
                              turns: _arrowTurn,
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Action buttons
                  _ActionIconButton(
                    icon: Icons.edit_outlined,
                    tooltip: AppLocalizations.of(context).edit,
                    color: colorScheme.primary,
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => const ListSettingsDialog(),
                      );
                    },
                  ),
                  const SizedBox(width: 4),
                  _ActionIconButton(
                    icon: Icons.check_circle_outline_rounded,
                    tooltip: AppLocalizations.of(context).complete,
                    color: const Color(0xFF43A047),
                    onTap: () => _showArchiveDialog(context),
                  ),
                ],
              ),
            ),
          ),

          // ── Expandable dropdown list ───────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _isExpanded
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: colorScheme.outlineVariant.withOpacity(0.5),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 200),
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          itemCount: activeLists.length,
                          itemBuilder: (context, index) {
                            final list = activeLists[index];
                            final isSelected =
                                list.id == selectedList?.id;
                            return ListTile(
                              dense: true,
                              visualDensity: VisualDensity.compact,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              leading: Icon(
                                isSelected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                size: 20,
                                color: isSelected
                                    ? const Color(0xFFD4AF37)
                                    : colorScheme.onSurfaceVariant,
                              ),
                              title: Text(
                                list.name,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: isSelected
                                      ? colorScheme.onSurface
                                      : colorScheme.onSurfaceVariant,
                                ),
                              ),
                              onTap: () {
                                provider.selectList(list.id);
                                _toggle();
                              },
                            );
                          },
                        ),
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: colorScheme.outlineVariant.withOpacity(0.5),
                      ),
                      ListTile(
                        dense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        leading: const Icon(
                          Icons.add_circle_outline_rounded,
                          size: 20,
                          color: Color(0xFFD4AF37),
                        ),
                        title: Text(
                          AppLocalizations.of(context).createNewList,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFD4AF37),
                          ),
                        ),
                        onTap: () {
                          _toggle();
                          showDialog(
                            context: context,
                            builder: (_) =>
                                const ListSettingsDialog(isCreating: true),
                          );
                        },
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

// ── Action Icon Button ─────────────────────────────────────

class _ActionIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  const _ActionIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: color.withOpacity(0.08),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
        ),
      ),
    );
  }
}

// ── Budget Summary Card ────────────────────────────────────

class _BudgetSummaryCard extends StatelessWidget {
  final ShoppingProvider provider;

  const _BudgetSummaryCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currency = context.watch<CurrencyProvider>();
    final budget = provider.totalBudget;
    final spent = provider.totalSpent;
    final remaining = provider.remainingBudget;
    final exceeded = provider.isBudgetExceeded;
    final progress = provider.budgetProgress;

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: exceeded
              ? colorScheme.error.withOpacity(0.3)
              : colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Pie Chart & Budget Info Row ─────────────────
            Row(
              children: [
                // Chart with Center Label
                SizedBox(
                  width: 80,
                  height: 80,
                  child: Stack(
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 0,
                          centerSpaceRadius: 28,
                          startDegreeOffset: -90,
                          sections: _buildPieSections(
                            colorScheme,
                            budget,
                            spent,
                            exceeded,
                          ),
                        ),
                      ),
                      Center(
                        child: Text(
                          budget > 0 
                            ? '${(progress * 100).round()}%'
                            : '%0',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: exceeded ? colorScheme.error : colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),

                // Budget Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _BudgetRow(
                        label: AppLocalizations.of(context).totalBudget,
                        value: currency.format(budget),
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      _BudgetRow(
                        label: AppLocalizations.of(context).spent,
                        value: currency.format(spent),
                        color: exceeded ? colorScheme.error : colorScheme.tertiary,
                      ),
                      const SizedBox(height: 8),
                      _BudgetRow(
                        label: AppLocalizations.of(context).remaining,
                        value: currency.format(remaining.abs()),
                        color: exceeded ? colorScheme.error : colorScheme.primary,
                        isExceeded: exceeded,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            if (exceeded) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.warning_amber_rounded,
                      size: 16, color: colorScheme.error),
                  const SizedBox(width: 4),
                  Text(
                    AppLocalizations.of(context).budgetExceeded,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.error,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections(
    ColorScheme colorScheme,
    double budget,
    double spent,
    bool exceeded,
  ) {
    // Outer border side for all sections to create a "track" feel
    final trackBorder = BorderSide(
      color: colorScheme.outlineVariant.withOpacity(0.5),
      width: 1,
    );

    // Background section (always present as a track)
    final backgroundSection = PieChartSectionData(
      value: 100,
      color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
      radius: 8,
      showTitle: false,
      borderSide: trackBorder,
    );

    if (budget <= 0 || spent <= 0) {
      return [backgroundSection];
    }

    final spentRatio = (spent / budget).clamp(0.0, 1.0);
    
    // If exceeded, we can show a full error circle or a special style
    if (exceeded) {
      return [
        PieChartSectionData(
          value: 1,
          color: colorScheme.error,
          radius: 10,
          showTitle: false,
          borderSide: BorderSide(color: colorScheme.error.withOpacity(0.5), width: 1),
        ),
      ];
    }

    return [
      PieChartSectionData(
        value: spentRatio,
        color: colorScheme.primary,
        radius: 10,
        showTitle: false,
        borderSide: BorderSide(color: colorScheme.primary.withOpacity(0.5), width: 1),
      ),
      PieChartSectionData(
        value: 1 - spentRatio,
        color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
        radius: 8,
        showTitle: false,
        borderSide: trackBorder,
      ),
    ];
  }
}

// ── Budget Row ─────────────────────────────────────────────

class _BudgetRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isExceeded;

  const _BudgetRow({
    required this.label,
    required this.value,
    required this.color,
    this.isExceeded = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          isExceeded ? '-$value' : value,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

// ── Empty State ────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 80,
            color: colorScheme.onSurfaceVariant.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).noItemsYet,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: colorScheme.onSurfaceVariant.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.of(context).startCreating,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: colorScheme.onSurfaceVariant.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Item List ──────────────────────────────────────────────

class _ItemList extends StatelessWidget {
  final ShoppingProvider provider;

  const _ItemList({required this.provider});

  @override
  Widget build(BuildContext context) {
    final items = provider.items;
    return ListView.builder(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 100),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _ShoppingItemCard(item: item, provider: provider);
      },
    );
  }
}

// ── Shopping Item Card ─────────────────────────────────────

class _ShoppingItemCard extends StatelessWidget {
  final ShoppingItem item;
  final ShoppingProvider provider;

  const _ShoppingItemCard({required this.item, required this.provider});

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Market':
        return Icons.store;
      case 'Manav':
        return Icons.eco;
      case 'Kasap':
        return Icons.restaurant;
      case 'Fırın':
        return Icons.bakery_dining;
      default:
        return Icons.shopping_basket;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currency = context.watch<CurrencyProvider>();
    final bought = item.isBought;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.horizontal,
      // Swipe right → Edit
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_outlined, color: colorScheme.primary),
            const SizedBox(width: 4),
            Text(AppLocalizations.of(context).editAction,
                style: TextStyle(
                    color: colorScheme.primary, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      // Swipe left → Delete
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context).deleteAction,
                style: TextStyle(
                    color: colorScheme.error, fontWeight: FontWeight.w600)),
            const SizedBox(width: 4),
            Icon(Icons.delete_outline, color: colorScheme.error),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Edit — open sheet, don't dismiss
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            builder: (_) => AddItemSheet(editItem: item),
          );
          return false;
        }
        return true; // Delete
      },
      onDismissed: (_) {
        provider.removeItem(item);
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).itemDeleted(item.name)),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: AppLocalizations.of(context).undo,
              onPressed: () {
                provider.addItem(
                  name: item.name,
                  category: item.category,
                  estimatedPrice: item.estimatedPrice,
                  quantity: item.quantity,
                );
              },
            ),
          ),
        );
      },
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: bought ? 0.5 : 1.0,
        child: Card(
          margin: const EdgeInsets.only(bottom: 8),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            onTap: () => provider.toggleBought(item),
            leading: Checkbox(
              value: bought,
              onChanged: (_) => provider.toggleBought(item),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            title: Text(
              item.name,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                decoration: bought ? TextDecoration.lineThrough : null,
                color: bought
                    ? colorScheme.onSurfaceVariant
                    : colorScheme.onSurface,
              ),
            ),
            subtitle: Row(
              children: [
                Icon(
                  _categoryIcon(item.category),
                  size: 14,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  item.category,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                if (item.quantity > 1) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'x${item.quantity}',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            trailing: Text(
              currency.format(item.estimatedPrice * item.quantity),
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                decoration: bought ? TextDecoration.lineThrough : null,
                color:
                    bought ? colorScheme.onSurfaceVariant : colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Bottom Nav Item ────────────────────────────────────────

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: const Color(0xFFC5A059),
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF5D4037), // Sophisticated Brown/Bronze text
              ),
            ),
          ],
        ),
      ),
    );
  }
}

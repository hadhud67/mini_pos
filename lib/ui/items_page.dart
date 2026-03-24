
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/entities/category_entity.dart';
import '../data/entities/item_entity.dart';
import '../providers/category_provider.dart';
import '../providers/item_provider.dart';
import '../theme/app_theme.dart';

class ItemsPage extends StatelessWidget {
  const ItemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      appBar: AppBar(
        title: const Text('Items'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/pos'),
          tooltip: 'Back to POS',
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.category_outlined, color: AppTheme.primaryColor),
              onPressed: () => context.go('/categories'),
              tooltip: 'Manage Categories',
            ),
          ),
          Consumer<ItemProvider>(
            builder: (context, itemProvider, _) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: Icon(
                    itemProvider.isGridView ? Icons.view_list_outlined : Icons.grid_view_outlined,
                    color: AppTheme.accentColor,
                  ),
                  onPressed: itemProvider.toggleGridView,
                  tooltip: itemProvider.isGridView ? 'List View' : 'Grid View',
                ),
              );
            },
          ),
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: AppTheme.successColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: () => context.push('/items/new'),
              tooltip: 'Add Item',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _build_Search_FilterBar(context),
          _build_Items_Count(),
          Expanded(
            child: Consumer2<ItemProvider, CategoryProvider>(
              builder: (context, itemProvider, categoryProvider, _) {
                final displayItems = _getDisplayItems(itemProvider);

                if (displayItems.isEmpty) {
                  return _build_Empty_State(context, itemProvider);
                }

                if (itemProvider.isGridView) {
                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: displayItems.length,
                    itemBuilder: (context, index) {
                      final item = displayItems[index];
                      final category = categoryProvider.getCategoryById(item.categoryId);
                      return _build_Grid_Item(context, item, category);
                    },
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: displayItems.length,
                  itemBuilder: (context, index) {
                    final item = displayItems[index];
                    final category = categoryProvider.getCategoryById(item.categoryId);
                    return _build_List_Item(context, item, category);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _build_Search_FilterBar(BuildContext context) {
    return Consumer2<ItemProvider, CategoryProvider>(
      builder: (context, itemProvider, categoryProvider, _) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade100,
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by name or SKU...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: itemProvider.searchQuery.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: itemProvider.clearSearch,
                    )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onChanged: itemProvider.searchItems,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _build_Filter_Chip(
                      label: 'All',
                      icon: Icons.apps,
                      color: AppTheme.primaryColor,
                      isSelected: itemProvider.selectedCategoryId == 0,
                      onSelected: (_) => itemProvider.clearFilter(),
                    ),
                    const SizedBox(width: 8),
                    ...categoryProvider.categories.map((category) {
                      final color = Color(category.colorHex ?? 0xFF2563EB);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _build_Filter_Chip(
                          label: category.name,
                          icon: category.iconName != null
                              ? IconData(int.parse(category.iconName!), fontFamily: 'MaterialIcons')
                              : Icons.category,
                          color: color,
                          isSelected: itemProvider.selectedCategoryId == category.id,
                          onSelected: (_) => itemProvider.filterByCategory(category.id),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _build_Filter_Chip({
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required ValueChanged<bool> onSelected,
  }) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      avatar: Icon(
        icon,
        size: 16,
        color: isSelected ? color : Colors.grey.shade600,
      ),
      backgroundColor: Colors.grey.shade100,
      selectedColor: color.withValues(alpha: 0.1),
      checkmarkColor: color,
      labelStyle: TextStyle(
        color: isSelected ? color : Colors.grey.shade700,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
        side: BorderSide(color: isSelected ? color : Colors.grey.shade300),
      ),
    );
  }

  Widget _build_Items_Count() {
    return Consumer<ItemProvider>(
      builder: (context, itemProvider, _) {
        final totalItems = itemProvider.items.length;
        final activeItems = itemProvider.items.where((item) => item.isActive).length;
        final inactiveItems = totalItems - activeItems;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Total: $totalItems',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Active: $activeItems',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (inactiveItems > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Inactive: $inactiveItems',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  List<ItemEntity> _getDisplayItems(ItemProvider provider) {
    return provider.filteredItems.isEmpty ? provider.items : provider.filteredItems;
  }

  Widget _build_Empty_State(BuildContext context, ItemProvider provider) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: AppTheme.primaryColor.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _getEmptyStateTitle(provider),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              _getEmptyStateMessage(provider),
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (provider.searchQuery.isEmpty && provider.selectedCategoryId == 0) ...[
              ElevatedButton.icon(
                onPressed: () => context.push('/items/new'),
                icon: const Icon(Icons.add),
                label: const Text('Add Your First Item'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(200, 48)),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => context.go('/categories'),
                icon: const Icon(Icons.category),
                label: const Text('Manage Categories'),
              ),
            ] else ...[
              OutlinedButton.icon(
                onPressed: provider.clearFilter,
                icon: const Icon(Icons.clear),
                label: const Text('Clear Filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getEmptyStateTitle(ItemProvider provider) {
    if (provider.searchQuery.isNotEmpty) return 'No Results Found';
    if (provider.selectedCategoryId != 0) return 'No Items in Category';
    return 'No Items Yet';
  }

  String _getEmptyStateMessage(ItemProvider provider) {
    if (provider.searchQuery.isNotEmpty) {
      return 'No items match "${provider.searchQuery}".\nTry a different search term.';
    }
    if (provider.selectedCategoryId != 0) {
      return 'This category does not have any items yet.\nAdd some items to this category.';
    }
    return 'Get started by adding your first item.\nYou can also create categories first to organize your items.';
  }

  Widget _build_List_Item(
      BuildContext context,
      ItemEntity item,
      CategoryEntity? category,
      ) {
    final color = category != null ? Color(category.colorHex ?? 0xFF2563EB) : Colors.grey;

    return Dismissible(
      key: Key(item.id.toString()),
      direction: DismissDirection.horizontal,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        decoration: BoxDecoration(
          color: Colors.blue.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.edit, color: Colors.white),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          return _show_Delete_Dialog(context, item);
        }
        return true;
      },
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) {
          context.push('/items/${item.id}/edit');
        } else {
          context.read<ItemProvider>().deleteItem(item.id);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                item.isActive ? Icons.inventory_2 : Icons.inventory,
                color: item.isActive ? color : Colors.grey.shade400,
              ),
            ),
            title: Text(
              item.name,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                if (item.sku != null)
                  Text(
                    'SKU: ${item.sku}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                const SizedBox(height: 4),
                if (category != null) _build_Category_Badge(category),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: item.isActive ? Colors.green.shade50 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      fontSize: 11,
                      color: item.isActive ? Colors.green.shade700 : Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '\$${item.priceHT.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () => context.push('/items/${item.id}/edit'),
                  ),
                ),
              ],
            ),
            onTap: () => context.push('/items/${item.id}/edit'),
          ),
        ),
      ),
    );
  }

  Widget _build_Grid_Item(
      BuildContext context,
      ItemEntity item,
      CategoryEntity? category,
      ) {
    final color = category != null ? Color(category.colorHex ?? 0xFF2563EB) : Colors.grey;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Card(
        child: InkWell(
          onTap: () => context.push('/items/${item.id}/edit'),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        item.isActive ? Icons.inventory_2 : Icons.inventory,
                        color: item.isActive ? color : Colors.grey.shade400,
                        size: 20,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: item.isActive ? Colors.green.shade50 : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.isActive ? 'Active' : 'Inactive',
                        style: TextStyle(
                          fontSize: 10,
                          color: item.isActive ? Colors.green.shade700 : Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.sku != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'SKU: ${item.sku}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                if (category != null) _build_Category_Badge(category),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${item.priceHT.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        onPressed: () => context.push('/items/${item.id}/edit'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _build_Category_Badge(CategoryEntity category) {
    final color = Color(category.colorHex ?? 0xFF2563EB);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            category.iconName != null
                ? IconData(int.parse(category.iconName!), fontFamily: 'MaterialIcons')
                : Icons.category,
            size: 10,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            category.name,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _show_Delete_Dialog(BuildContext context, ItemEntity item) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
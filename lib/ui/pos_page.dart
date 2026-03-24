
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pos_provider.dart';
import '../providers/item_provider.dart';
import '../providers/category_provider.dart';
import '../theme/app_theme.dart';
import '../data/entities/item_entity.dart';
import 'package:go_router/go_router.dart';

class PosPage extends StatelessWidget {
  const PosPage({super.key});

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 70,
        title: Row(
          children: [

            const Expanded(
              child: Text(
                'Mini POS',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
            ),

            _navButton(
              label: 'POS',
              icon: Icons.shopping_cart,
              isActive: true,
              onTap: () {},
            ),
            const SizedBox(width: 12),
            _navButton(
              label: 'Inventory',
              icon: Icons.inventory_2_outlined,
              isActive: false,
              onTap: () => GoRouter.of(context).go('/items'),
            ),
            const SizedBox(width: 12),
            _navButton(
              label: 'Reports',
              icon: Icons.bar_chart,
              isActive: false,
              onTap: () => GoRouter.of(context).go('/reports'),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        top: true,
        bottom: false,
        child: _build_Layout(context),

      ),
    );
  }


  static Widget _navButton({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: isActive
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.primaryColor
              : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: isActive
            ? Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        )
            : Icon(
          icon,
          color: Colors.grey.shade600,
          size: 18,
        ),
      ),
    );
  }


  Widget _build_Layout(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Consumer<POSProvider>(
              builder: (context, provider, _) {
                return Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => provider.setOperation('sale'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: provider.currentOperation == 'sale'
                                ? AppTheme.successColor
                                : Colors.grey.shade100,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(12),
                              bottomLeft: Radius.circular(12),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'SALE',
                              style: TextStyle(
                                color: provider.currentOperation == 'sale'
                                    ? Colors.white
                                    : AppTheme.textSecondary,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => provider.setOperation('refund'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: provider.currentOperation == 'refund'
                                ? AppTheme.secondaryColor
                                : Colors.grey.shade100,
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(12),
                              bottomRight: Radius.circular(12),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'REFUND',
                              style: TextStyle(
                                color: provider.currentOperation == 'refund'
                                    ? Colors.white
                                    : AppTheme.textSecondary,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          PreferredSize(
            preferredSize: const Size.fromHeight(35),
            child: TabBar(
              indicatorColor: AppTheme.primaryColor,
              labelColor: AppTheme.primaryColor,
              unselectedLabelColor: AppTheme.textSecondary,
              tabs: const [
                Tab(text: 'Products'),
                Tab(text: 'Cart'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [

                Column(
                  children: [
                    _build_SearchBar(context),
                    Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: _build_Category_Chips(context),
                    ),
                    Expanded(
                      child: _build_Products_Grid(context),
                    ),
                  ],
                ),

                _build_Cart(context),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _build_SearchBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      color: Colors.transparent,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 1),
                  )
                ],
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  hintStyle: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
                style: const TextStyle(fontSize: 13),
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    context.read<ItemProvider>().searchItems(value);
                  } else {
                    context.read<ItemProvider>().loadItems();
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: IconButton(
              icon: const Icon(Icons.qr_code_scanner),
              iconSize: 20,
              padding: EdgeInsets.zero,
              onPressed: () {

              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _build_Category_Chips(BuildContext context) {
    return Consumer<CategoryProvider>(
      builder: (context, provider, child) {
        return ListView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          children: [
            _build_Category_Chip(context, 0, 'All', Icons.apps, null),
            ...provider.categories.map((category) {
              return _build_Category_Chip(
                context,
                category.id,
                category.name,
                category.iconName != null
                    ? IconData(int.parse(category.iconName!), fontFamily: 'MaterialIcons')
                    : Icons.category,
                Color(category.colorHex ?? 0xFF5B5FFF),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _build_Category_Chip(BuildContext context, int id, String label, IconData icon, Color? color) {
    return Consumer<ItemProvider>(
      builder: (context, provider, child) {
        final isSelected = provider.selectedCategoryId == id;
        final chipColor = color ?? AppTheme.primaryColor;

        return GestureDetector(
          onTap: () {
            if (id == 0) {
              provider.loadItems();
              provider.setSelectedCategory(0);
            } else {
              provider.filterByCategory(id);
              provider.setSelectedCategory(id);
            }
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                colors: [
                  chipColor.withValues(alpha: 0.9),
                  chipColor.withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
                  : null,
              color: isSelected ? null : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : chipColor.withValues(alpha: 0.2),
                width: 1,
              ),
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                    color: chipColor.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  )
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 14,
                  color: isSelected ? Colors.white : chipColor,
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : chipColor,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 11,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _build_Products_Grid(BuildContext context) {
    return Consumer2<ItemProvider, POSProvider>(
      builder: (context, itemProvider, posProvider, child) {
        final items = itemProvider.filteredItems.isEmpty
            ? itemProvider.items
            : itemProvider.filteredItems;

        if (items.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 80,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  'No products found',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.78,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return _build_Product_Card(context, items[index], posProvider);
          },
        );
      },
    );
  }

  Widget _build_Product_Card(BuildContext context, ItemEntity item, POSProvider posProvider) {
    final isRefund = posProvider.currentOperation == 'refund';

    return Consumer<CategoryProvider>(
      builder: (context, categoryProvider, _) {
        final category = categoryProvider.getCategoryById(item.categoryId);
        final categoryColor = category != null
            ? Color(category.colorHex ?? 0xFF5B5FFF)
            : AppTheme.primaryColor;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(
              color: item.isActive ? Colors.transparent : Colors.grey.shade200,
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: item.isActive ? () {
                posProvider.addItem(item);
                _show_AddedToCart_SnackBar(context, item.name, isRefund);
              } : null,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: categoryColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              category?.name ?? 'Cat',
                              style: TextStyle(
                                fontSize: 7,
                                fontWeight: FontWeight.w600,
                                color: categoryColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        if (!item.isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: const Text(
                              'OFF',
                              style: TextStyle(
                                fontSize: 7,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),

                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: (item.isActive ? categoryColor : Colors.grey)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.inventory_2_outlined,
                          size: 16,
                          color: item.isActive ? categoryColor : Colors.grey.shade400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),

                    SizedBox(
                      height: 24,
                      child: Text(
                        item.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                          color: item.isActive ? Colors.black87 : Colors.grey.shade500,
                          height: 1.2,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 2),

                    if (item.sku != null)
                      SizedBox(
                        height: 10,
                        child: Text(
                          item.sku!,
                          style: TextStyle(
                            fontSize: 6,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      const SizedBox(height: 10),
                    const SizedBox(height: 1),
                    // Price section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      decoration: BoxDecoration(
                        color: item.isActive
                            ? categoryColor.withValues(alpha: 0.08)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Price',
                            style: TextStyle(
                              fontSize: 7,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 0),
                          Text(
                            '\$${item.priceHT.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: item.isActive ? categoryColor : Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _build_Cart(BuildContext context) {
    return Consumer<POSProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: provider.currentOperation == 'refund'
                      ? [
                    AppTheme.secondaryColor,
                    const Color(0xFFFF8A65),
                  ]
                      : [
                    AppTheme.primaryColor,
                    const Color(0xFF7C5FFF),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      provider.currentOperation == 'refund'
                          ? Icons.undo
                          : Icons.shopping_bag_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          provider.currentOperation == 'refund' ? 'Refund' : 'Order',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${provider.cart.length} items',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),


            Expanded(
              child: provider.cart.isEmpty
                  ? _build_Empty_Cart(context, provider)
                  : _build_Cart_with_Items(context, provider),
            ),
          ],
        );
      },
    );
  }

  Widget _build_Empty_Cart(BuildContext context, POSProvider provider) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 40,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Cart is empty',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap products to add',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _show_Container_Dialog(context, provider),
              icon: const Icon(Icons.inventory, size: 16),
              label: const Text('Add Container', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _build_Cart_with_Items(BuildContext context, POSProvider provider) {
    return Column(
      children: [

        Expanded(
          flex: 4,
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: provider.cart.length,
            itemBuilder: (context, index) {
              final line = provider.cart[index];
              return _build_Cart_Item(context, provider, line, index);
            },
          ),
        ),

        _build_Cart_Summary(context, provider),
      ],
    );
  }

  Widget _build_Cart_Item(
      BuildContext context,
      POSProvider provider,
      CartLine line,
      int index,
      ) {
    final isRefund = provider.currentOperation == 'refund';
    final lineColor = isRefund ? AppTheme.secondaryColor : AppTheme.primaryColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: lineColor.withValues(alpha: 0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: lineColor.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: lineColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      '${line.qty.toStringAsFixed(0)}x',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: lineColor,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        line.isContainer ? line.name : (line.item?.name ?? ''),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (line.isContainer) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Container Mix',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '\$${line.lineTTC(provider.itemRepo).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: isRefund ? Colors.orange : Colors.black87,
                      ),
                    ),
                    Text(
                      'TTC',
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ),


            if (line.isContainer && line.components.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: line.components.map((comp) {
                    final item = provider.itemRepo.getById(comp.itemId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 4,
                            height: 4,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade500,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '${item?.name ?? 'Item'} (${comp.ratio})',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],

            const SizedBox(height: 8),


            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                Container(
                  height: 32,
                  decoration: BoxDecoration(
                    color: lineColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _build_Small_IconButton(
                        icon: Icons.remove,
                        onPressed: () {
                          if (line.qty > 1) {
                            provider.changeQuantity(index, line.qty - 1);
                          }
                        },
                        color: lineColor,
                      ),
                      Container(
                        width: 30,
                        alignment: Alignment.center,
                        child: Text(
                          line.qty.toStringAsFixed(0),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: lineColor,
                          ),
                        ),
                      ),
                      _build_Small_IconButton(
                        icon: Icons.add,
                        onPressed: () {
                          provider.changeQuantity(index, line.qty + 1);
                        },
                        color: lineColor,
                      ),
                    ],
                  ),
                ),

                _build_Small_IconButton(
                  icon: Icons.delete_outline,
                  onPressed: () => provider.removeLine(index),
                  color: AppTheme.errorColor,
                  backgroundColor: AppTheme.errorColor.withValues(alpha: 0.08),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _build_Small_IconButton({
    required IconData icon,
    required VoidCallback onPressed,
    required Color color,
    Color? backgroundColor,
  }) {
    return Material(
      color: backgroundColor ?? Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 16,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _build_Cart_Summary(BuildContext context, POSProvider provider) {
    final isRefund = provider.currentOperation == 'refund';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade100,
            width: 2,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          _build_Summary_Row('Subtotal HT', provider.totalHT, isRefund: isRefund),
          const SizedBox(height: 6),
          _build_Summary_Row('VAT (11%)', provider.vatAmount, isRefund: isRefund),
          const SizedBox(height: 8),
          Divider(
            color: Colors.grey.shade200,
            thickness: 1,
            height: 1,
          ),
          const SizedBox(height: 8),
          _build_Summary_Row('Total TTC', provider.totalTTC, isTotal: true, isRefund: isRefund),
          const SizedBox(height: 10),


          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton.icon(
              onPressed: () => _show_Container_Dialog(context, provider),
              icon: const Icon(Icons.inventory, size: 14),
              label: const Text('Add Container', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _build_ActionButton(
                  label: 'Clear',
                  icon: Icons.clear_all,
                  onPressed: provider.clearCart,
                  backgroundColor: Colors.white,
                  textColor: AppTheme.textSecondary,
                  borderColor: Colors.grey.shade300,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: _build_ActionButton(
                  label: isRefund ? 'Refund' : 'Checkout',
                  icon: isRefund ? Icons.undo : Icons.receipt_long,
                  onPressed: () => _show_Checkout_Dialog(context, provider),
                  backgroundColor: isRefund ? AppTheme.secondaryColor : AppTheme.primaryColor,
                  textColor: Colors.white,
                  isPrimary: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _build_ActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    required Color backgroundColor,
    required Color textColor,
    Color? borderColor,
    bool isPrimary = false,
  }) {
    return SizedBox(
      height: 40,
      child: isPrimary
          ? ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      )
          : OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor,
          side: BorderSide(color: borderColor ?? Colors.transparent, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _build_Summary_Row(String label, double amount,
      {bool isTotal = false, bool isRefund = false}) {
    final color = isRefund ? AppTheme.secondaryColor : AppTheme.primaryColor;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            color: isTotal ? AppTheme.textPrimary : AppTheme.textSecondary,
          ),
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isTotal ? 18 : 13,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
            color: isTotal ? color : AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  void _show_AddedToCart_SnackBar(BuildContext context, String itemName, bool isRefund) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isRefund ? Icons.undo : Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text('$itemName added to ${isRefund ? 'refund' : 'cart'}'),
            ),
          ],
        ),
        backgroundColor: isRefund ? Colors.orange : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _show_Container_Dialog(BuildContext context, POSProvider provider) {
    final itemProvider = Provider.of<ItemProvider>(context, listen: false);
    final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
    final activeItems = itemProvider.items.where((item) => item.isActive).toList();

    if (activeItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No active items available for container')),
      );
      return;
    }

    final selectedItems = <int, double>{};
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: 'Custom Mix');

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            final totalRatio = provider.calculateContainerTotalRatio(selectedItems);
            final remainingRatio = provider.calculateContainerRemainingRatio(selectedItems);

            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Container(
                width: 420,
                padding: const EdgeInsets.all(24),
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(dialogContext).size.height * 0.9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Create Container',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(dialogContext),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.close, size: 24, color: Colors.grey.shade700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Container Name',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(
                          hintText: 'Custom Mix',
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                        validator: (value) =>
                        (value == null || value.isEmpty) ? 'Please enter a name' : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Total Ratio',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            totalRatio.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '/ 1.0',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          minHeight: 8,
                          value: totalRatio.clamp(0.0, 1.0),
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            totalRatio > 1.0 ? Colors.red : AppTheme.primaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Remaining: ${remainingRatio.toStringAsFixed(1)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              ...activeItems.map((item) {
                                final ratio = selectedItems[item.id] ?? 0.0;
                                final itemCategory = categoryProvider.getCategoryById(item.categoryId);
                                final itemColor = Color(itemCategory?.colorHex ?? 0xFF2196F3);

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.grey.shade200),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: itemColor.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Icon(Icons.shopping_cart, size: 18, color: itemColor),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            item.name,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  final updated = provider.applyContainerRatioChange(
                                                    itemRatios: selectedItems,
                                                    itemId: item.id,
                                                    delta: -0.1,
                                                  );
                                                  selectedItems
                                                    ..clear()
                                                    ..addAll(updated);
                                                });
                                              },
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade200,
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: const Icon(Icons.remove, size: 16, color: Colors.grey),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(color: Colors.grey.shade200),
                                              ),
                                              child: Text(
                                                ratio.toStringAsFixed(1),
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  final updated = provider.applyContainerRatioChange(
                                                    itemRatios: selectedItems,
                                                    itemId: item.id,
                                                    delta: 0.1,
                                                  );
                                                  selectedItems
                                                    ..clear()
                                                    ..addAll(updated);
                                                });
                                              },
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade200,
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: const Icon(Icons.add, size: 16, color: Colors.grey),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                if (!formKey.currentState!.validate()) return;
                                final error = provider.validateContainerSelection(selectedItems);
                                if (error != null) {
                                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                                    SnackBar(
                                      content: Text(error),
                                      backgroundColor: Colors.orange,
                                    ),
                                  );
                                  return;
                                }

                                final components = provider.createContainerComponents(selectedItems);

                                provider.addContainer(components, name: nameController.text);
                                Navigator.pop(dialogContext);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Container added to cart'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Add Container',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _show_Checkout_Dialog(BuildContext context, POSProvider provider) {
    final isRefund = provider.currentOperation == 'refund';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isRefund ? 'Confirm Refund' : 'Confirm Checkout'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _build_Checkout_Row('Items:', '${provider.cart.length}'),
              const SizedBox(height: 8),
              _build_Checkout_Row('Subtotal HT:', '\$${provider.totalHT.toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              _build_Checkout_Row('VAT (11%):', '\$${provider.vatAmount.toStringAsFixed(2)}'),
              const Divider(),
              _build_Checkout_Row(
                'Total TTC:',
                '\$${provider.totalTTC.toStringAsFixed(2)}',
                isTotal: true,
                isRefund: isRefund,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              try {
                final transaction = await provider.checkout('cash');

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          isRefund
                              ? 'Refund processed successfully'
                              : 'Checkout completed successfully'
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );

                  context.go('/receipt/${transaction.id}');
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isRefund ? Colors.orange : AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text(isRefund ? 'Process Refund' : 'Complete Purchase'),
          ),
        ],
      ),
    );
  }

  Widget _build_Checkout_Row(String label, String value, {bool isTotal = false, bool isRefund = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 16 : 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 18 : 14,
            color: isTotal
                ? (isRefund ? Colors.orange : AppTheme.primaryColor)
                : Colors.black,
          ),
        ),
      ],
    );
  }

}


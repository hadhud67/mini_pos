
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../providers/item_provider.dart';
import '../theme/app_theme.dart';
import '../data/entities/category_entity.dart';
import 'package:go_router/go_router.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _CategoriesPageView();
  }
}

class _CategoriesPageView extends StatelessWidget {
  const _CategoriesPageView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      appBar: AppBar(
        title: const Text('Categories'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/items'),
          tooltip: 'Back to Inventory',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: () => _show_Category_Form(context),
                iconSize: 24,
              ),
            ),
          ),
        ],
      ),
      body: Consumer2<CategoryProvider, ItemProvider>(
        builder: (context, categoryProvider, itemProvider, child) {
          if (categoryProvider.categories.isEmpty) {
            return _build_Empty_State(context);
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: categoryProvider.categories.length,
            itemBuilder: (context, index) {
              final category = categoryProvider.categories[index];
              return _build_Category_Card(
                  context,
                  category,
                  itemProvider,
                  categoryProvider
              );
            },
          );
        },
      ),
    );
  }

  Widget _build_Empty_State(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.category_outlined,
              size: 50,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Categories Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first category to organize items',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => _show_Category_Form(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Category'),
          ),
        ],
      ),
    );
  }

  Widget _build_Category_Card(
      BuildContext context,
      CategoryEntity category,
      ItemProvider itemProvider,
      CategoryProvider categoryProvider,
      ) {
    final itemCount = itemProvider.items
        .where((item) => item.categoryId == category.id)
        .length;
    final color = Color(category.colorHex ?? 0xFF2563EB);

    return Dismissible(
      key: Key(category.id.toString()),
      background: _build_Swipe_Background(
        alignment: Alignment.centerLeft,
        color: AppTheme.successColor,
        icon: Icons.edit,
      ),
      secondaryBackground: _build_Swipe_Background(
        alignment: Alignment.centerRight,
        color: AppTheme.errorColor,
        icon: Icons.delete,
      ),
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) {

          _show_Category_Form(context, category: category);
        } else {

          _show_Delete_Dialog(context, categoryProvider, category);
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.06),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          leading: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              category.iconName != null
                  ? IconData(int.parse(category.iconName!),
                  fontFamily: 'MaterialIcons')
                  : Icons.category,
              color: color,
              size: 28,
            ),
          ),
          title: Text(
            category.name,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          subtitle: Text(
            '$itemCount items',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _show_Category_Form(context, category: category),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () =>
                    _show_Delete_Dialog(context, categoryProvider, category),
              ),
            ],
          ),
          onTap: () {

            context.read<ItemProvider>().filterByCategory(category.id);
            context.go('/items');
          },
        ),
      ),
    );
  }

  Widget _build_Swipe_Background({
    required Alignment alignment,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      alignment: alignment,
      padding: EdgeInsets.only(
        left: alignment == Alignment.centerLeft ? 20 : 0,
        right: alignment == Alignment.centerRight ? 20 : 0,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }

  void _show_Category_Form(BuildContext context, {CategoryEntity? category}) {

    final nameController = TextEditingController(text: category?.name ?? '');
    Color selectedColor = category != null
        ? Color(category.colorHex ?? 0xFF2563EB)
        : const Color(0xFF2563EB);
    IconData selectedIcon = category?.iconName != null
        ? IconData(int.parse(category!.iconName!), fontFamily: 'MaterialIcons')
        : Icons.category;

    final List<Color> availableColors = const [
      Color(0xFF2563EB), // Blue
      Color(0xFF7C3AED), // Purple
      Color(0xFF06B6D4), // Cyan
      Color(0xFF10B981), // Green
      Color(0xFFF59E0B), // Orange
      Color(0xFFEF4444), // Red
      Color(0xFF8B5CF6), // Violet
      Color(0xFFEC4899), // Pink
    ];

    final List<IconData> availableIcons = const [
      Icons.category,
      Icons.local_cafe,
      Icons.fastfood,
      Icons.egg,
      Icons.bakery_dining,
      Icons.kitchen,
      Icons.cleaning_services,
      Icons.shopping_bag,
      Icons.restaurant,
      Icons.wine_bar,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: Form(
                key: GlobalKey<FormState>(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      category == null ? 'New Category' : 'Edit Category',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),


                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: selectedColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          selectedIcon,
                          size: 40,
                          color: selectedColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),


                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Category Name',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a category name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),


                    const Text(
                      'Select Color',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: availableColors.map((color) {
                          return GestureDetector(
                            onTap: () => setState(() => selectedColor = color),
                            child: Container(
                              width: 40,
                              height: 40,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: selectedColor == color
                                    ? Border.all(color: Colors.white, width: 3)
                                    : null,
                                boxShadow: selectedColor == color
                                    ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.5),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  )
                                ]
                                    : null,
                              ),
                              child: selectedColor == color
                                  ? const Center(
                                child: Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              )
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),


                    const Text(
                      'Select Icon',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: availableIcons.map((icon) {
                          return GestureDetector(
                            onTap: () => setState(() => selectedIcon = icon),
                            child: Container(
                              width: 40,
                              height: 40,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: selectedIcon == icon
                                    ? selectedColor.withValues(alpha: 0.1)
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                                border: selectedIcon == icon
                                    ? Border.all(color: selectedColor)
                                    : null,
                              ),
                              child: Icon(
                                icon,
                                color: selectedIcon == icon
                                    ? selectedColor
                                    : Colors.grey.shade600,
                                size: 20,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),


                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              if (nameController.text.isNotEmpty) {
                                final categoryProvider = context.read<CategoryProvider>();

                                final newCategory = CategoryEntity(
                                  name: nameController.text,
                                  colorHex: selectedColor.value,
                                  iconName: selectedIcon.codePoint.toString(),
                                );

                                if (category != null) {
                                  newCategory.id = category.id;
                                  categoryProvider.updateCategory(newCategory);
                                } else {
                                  categoryProvider.addCategory(newCategory);
                                }

                                Navigator.pop(context);
                              }
                            },
                            child: Text(category == null ? 'Create' : 'Update'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _show_Delete_Dialog(
      BuildContext context,
      CategoryProvider provider,
      CategoryEntity category,
      ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
          'Are you sure you want to delete "${category.name}"?\n\n'
              'Items in this category will not be deleted but will become uncategorized.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deleteCategory(category.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${category.name} deleted'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
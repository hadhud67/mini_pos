
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/item_provider.dart';
import '../providers/category_provider.dart';
import '../providers/item_form_provider.dart';
import '../theme/app_theme.dart';


class ItemFormPage extends StatelessWidget {
  final int? itemId;
  const ItemFormPage({super.key, this.itemId});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ItemFormProvider()),
      ],
      child: _ItemFormPageContent(itemId: itemId),
    );
  }
}

class _ItemFormPageContent extends StatelessWidget {
  final int? itemId;
  const _ItemFormPageContent({this.itemId});

  @override
  Widget build(BuildContext context) {
    final formProvider = context.watch<ItemFormProvider>();


    if (itemId != null && formProvider.itemId == null && !formProvider.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _load_Item_Data(context);
      });
    }

    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      appBar: AppBar(
        title: Text(itemId == null ? 'New Item' : 'Edit Item'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _goBack(context),
          tooltip: 'Back',
        ),
        actions: [
          if (itemId != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _show_Delete_Dialog(context),
              tooltip: 'Delete Item',
            ),
        ],
      ),
      body: formProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _build_Form(context),
    );
  }


  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/items');
    }
  }

  Future<void> _load_Item_Data(BuildContext context) async {
    final formProvider = context.read<ItemFormProvider>();
    final itemProvider = context.read<ItemProvider>();

    formProvider.setLoading(true);


    await Future.delayed(const Duration(milliseconds: 100));

    try {
      final item = itemProvider.items.firstWhere(
            (item) => item.id == itemId,
        orElse: () => throw Exception('Item not found'),
      );

      formProvider.loadItem(item);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading item: $e'),
            backgroundColor: Colors.red,
          ),
        );
        _goBack(context);
      }
    }
  }

  Widget _build_Form(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: context.read<ItemFormProvider>().formKey,
        child: Consumer<ItemFormProvider>(
          builder: (context, formProvider, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      itemId == null
                          ? Icons.add_box_outlined
                          : Icons.edit_outlined,
                      size: 50,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 24),


                const Text(
                  'Item Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),


                TextFormField(
                  controller: formProvider.nameController,
                  decoration: const InputDecoration(
                    labelText: 'Item Name *',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                    hintText: 'e.g., Coca Cola',
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Item name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),


                TextFormField(
                  controller: formProvider.skuController,
                  decoration: const InputDecoration(
                    labelText: 'SKU (Optional)',
                    prefixIcon: Icon(Icons.qr_code),
                    hintText: 'e.g., SKU-001',
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'Category *',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                _build_Category_Dropdown(context),
                const SizedBox(height: 24),

                const Text(
                  'Pricing',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),


                _build_Price_Field(context, formProvider),


                if (formProvider.priceController.text.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formProvider.isTTCInput ? 'Price HT:' : 'Price TTC:',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                          ),
                        ),
                        Text(
                          formProvider.isTTCInput
                              ? '\$${formProvider.calculateOtherPrice().toStringAsFixed(2)} HT'
                              : '\$${formProvider.calculateOtherPrice().toStringAsFixed(2)} TTC',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),


                const Text(
                  'Status',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),


                _build_Status_Section(context, formProvider),
                const SizedBox(height: 32),


                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => _saveItem(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      itemId == null ? 'Create Item' : 'Update Item',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),


                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () => _goBack(context),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _build_Category_Dropdown(BuildContext context) {
    return Consumer2<CategoryProvider, ItemFormProvider>(
      builder: (context, categoryProvider, formProvider, child) {
        return Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonFormField<int>(
            value: formProvider.selectedCategoryId,
            isExpanded: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.category_outlined),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 8),
            ),
            hint: const Text('Select a category'),
            items: [
              ...categoryProvider.categories.map(
                    (c) => DropdownMenuItem(
                  value: c.id,
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(c.colorHex ?? 0xFF2563EB)
                              .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          c.iconName != null
                              ? IconData(int.parse(c.iconName!),
                              fontFamily: 'MaterialIcons')
                              : Icons.category,
                          size: 14,
                          color: Color(c.colorHex ?? 0xFF2563EB),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          c.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            onChanged: (val) => formProvider.setCategory(val),
            validator: (val) {
              if (val == null) {
                return 'Please select a category';
              }
              return null;
            },
          ),
        );
      },
    );
  }

  Widget _build_Price_Field(BuildContext context, ItemFormProvider formProvider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [

          TextFormField(
            controller: formProvider.priceController,
            decoration: InputDecoration(
              labelText: formProvider.isTTCInput ? 'Price TTC' : 'Price HT',
              prefixIcon: const Icon(Icons.attach_money),
              suffix: Text(
                formProvider.isTTCInput ? 'inc. VAT' : 'excl. VAT',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (val) {
              if (val == null || val.isEmpty) {
                return 'Price is required';
              }
              if (double.tryParse(val) == null) {
                return 'Please enter a valid number';
              }
              if (double.parse(val) <= 0) {
                return 'Price must be greater than 0';
              }
              return null;
            },
          ),


          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => formProvider.convertPrice(false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: !formProvider.isTTCInput
                                    ? AppTheme.primaryColor
                                    : Colors.grey.shade400,
                                width: 2,
                              ),
                            ),
                            child: !formProvider.isTTCInput
                                ? Center(
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                                : null,
                          ),
                          const Text(
                            'HT (excl. VAT)',
                            style: TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => formProvider.convertPrice(true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: formProvider.isTTCInput
                                    ? AppTheme.primaryColor
                                    : Colors.grey.shade400,
                                width: 2,
                              ),
                            ),
                            child: formProvider.isTTCInput
                                ? Center(
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                                : null,
                          ),
                          const Text(
                            'TTC (inc. VAT)',
                            style: TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _build_Status_Section(BuildContext context, ItemFormProvider formProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          SwitchListTile(
            title: const Text(
              'Active Item',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              formProvider.isActive
                  ? 'Item will be available in POS'
                  : 'Item will be hidden from POS',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            value: formProvider.isActive,
            onChanged: (val) => formProvider.toggleActive(val),
            activeColor: AppTheme.primaryColor,
            contentPadding: EdgeInsets.zero,
          ),

          if (!formProvider.isActive)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: Colors.orange.shade700,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Inactive items won\'t appear in the POS product grid',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _saveItem(BuildContext context) {
    final formProvider = context.read<ItemFormProvider>();

    if (!formProvider.validate()) return;

    if (formProvider.selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final item = formProvider.createItem();

    if (itemId != null) {
      item.id = itemId!;
      context.read<ItemProvider>().updateItem(item);
    } else {
      context.read<ItemProvider>().addItem(item);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(itemId == null
            ? 'Item created successfully'
            : 'Item updated successfully'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );

    _goBack(context);
  }

  void _show_Delete_Dialog(BuildContext context) {
    final formProvider = context.read<ItemFormProvider>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "${formProvider.itemName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (itemId != null) {
                context.read<ItemProvider>().deleteItem(itemId!);
                Navigator.pop(context); // Close dialog

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${formProvider.itemName} deleted'),
                    backgroundColor: Colors.green,
                  ),
                );

                _goBack(context);
              }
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
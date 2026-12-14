import 'package:flutter/material.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/categories/model/category_model.dart';

/// List tile representing a workspace category with delete action.
class CategoryListTile extends StatelessWidget {
  const CategoryListTile({
    super.key,
    required this.category,
    required this.onDelete,
  });

  final CategoryModel category;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsetsDirectional.only(bottom: AppSizes.v8),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.r12),
        border: Border.all(color: context.colorScheme.outline),
      ),
      child: ListTile(
        contentPadding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSizes.p16,
          vertical: AppSizes.v4,
        ),
        leading: Container(
          padding: EdgeInsets.all(AppSizes.p8),
          decoration: BoxDecoration(
            color: context.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppSizes.r8),
          ),
          child: Icon(
            AppIcons.category,
            color: context.colorScheme.primary,
            size: AppSizes.iconMedium,
          ),
        ),
        title: Text(
          category.name,
          style: TextStyle(
            fontSize: AppFonts.bodyLarge,
            fontWeight: AppFonts.medium,
            color: context.colorScheme.onSurface,
          ),
        ),
        trailing: IconButton(
          icon: Icon(
            AppIcons.delete,
            color: context.colorScheme.error,
            size: AppSizes.iconMedium,
          ),
          tooltip: context.l10n.deleteCategory,
          onPressed: () => _confirmDelete(context),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.deleteCategory),
        content: Text(context.l10n.confirmDeleteCategory),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colorScheme.error,
            ),
            onPressed: () {
              Navigator.of(ctx).pop(true);
              onDelete();
            },
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
  }
}

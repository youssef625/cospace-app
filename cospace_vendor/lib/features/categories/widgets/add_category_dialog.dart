import 'package:flutter/material.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/categories/model/categories_repository.dart';
import 'package:cospace_vendor/shared/custom_button.dart';
import 'package:cospace_vendor/shared/custom_text_field.dart';

/// Modal dialog / sheet to enter and submit a new workspace category.
class AddCategoryDialog extends StatefulWidget {
  const AddCategoryDialog({super.key, required this.onAdd});

  final Future<void> Function(String name) onAdd;

  static Future<void> show(
    BuildContext context, {
    required Future<void> Function(String name) onAdd,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddCategoryDialog(onAdd: onAdd),
    );
  }

  @override
  State<AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<AddCategoryDialog> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      await widget.onAdd(_controller.text.trim());
      if (mounted) {
        Navigator.of(context).pop();
        context.showSnackBar(context.l10n.categoryAddedSuccess);
      }
    } on DuplicateCategoryException {
      if (mounted) {
        context.showSnackBar(
          context.l10n.categoryAlreadyExists,
          isError: true,
        );
      }
    } catch (e) {
      if (mounted) {
        context.showSnackBar(e.toString(), isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: EdgeInsets.all(AppSizes.p24),
        decoration: BoxDecoration(
          color: context.colorScheme.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.r24),
          ),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: EdgeInsets.only(bottom: AppSizes.v16),
                  decoration: BoxDecoration(
                    color: context.colorScheme.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                context.l10n.addCategory,
                style: TextStyle(
                  fontSize: AppFonts.heading2,
                  fontWeight: AppFonts.bold,
                  color: context.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: AppSizes.v4),
              Text(
                context.l10n.addCategoryHint,
                style: TextStyle(
                  fontSize: AppFonts.bodySmall,
                  color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              SizedBox(height: AppSizes.v16),
              CustomTextField(
                controller: _controller,
                hintText: context.l10n.enterCategoryName,
                labelText: context.l10n.categoryName,
                prefixIcon: Icons.label_outline,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return context.l10n.fieldRequired;
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              SizedBox(height: AppSizes.v20),
              CustomButton(
                text: context.l10n.save,
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
              SizedBox(height: AppSizes.v8),
            ],
          ),
        ),
      ),
    );
  }
}

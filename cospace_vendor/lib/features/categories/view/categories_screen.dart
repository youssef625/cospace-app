import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/categories/view_model/categories_cubit.dart';
import 'package:cospace_vendor/features/categories/view_model/categories_state.dart';
import 'package:cospace_vendor/features/categories/widgets/add_category_dialog.dart';
import 'package:cospace_vendor/features/categories/widgets/category_list_tile.dart';
import 'package:cospace_vendor/shared/vendor_app_bar_actions.dart';
import 'package:cospace_vendor/shared/app_shimmer.dart';
import 'package:cospace_vendor/shared/empty_error_states.dart';

/// Screen where Vendor manages workspace categories (View, Add, Delete).
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.categories,
          style: TextStyle(
            fontSize: AppFonts.heading2,
            fontWeight: AppFonts.bold,
          ),
        ),
        actions: const [
          VendorAppBarActions(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddCategory(context),
        icon: const Icon(AppIcons.add),
        label: Text(context.l10n.addCategory),
      ),
      body: BlocConsumer<CategoriesCubit, CategoriesState>(
        listener: (context, state) {
          if (state is CategoriesLoaded && state.successMessage != null) {
            context.showSnackBar(state.successMessage!);
          } else if (state is CategoriesError) {
            context.showSnackBar(state.message, isError: true);
          }
        },
        builder: (context, state) {
          if (state is CategoriesLoading) {
            return _buildShimmerList();
          }

          if (state is CategoriesError) {
            return ErrorStateWidget(
              message: state.message,
              onRetry: () =>
                  context.read<CategoriesCubit>().listenToCategories(),
            );
          }

          if (state is CategoriesLoaded) {
            if (state.categories.isEmpty) {
              return EmptyStateWidget(
                message: context.l10n.noCategoriesYet,
                subtitle: context.l10n.addCategoryHint,
                icon: AppIcons.category,
                actionText: context.l10n.addCategory,
                onAction: () => _openAddCategory(context),
              );
            }

            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<CategoriesCubit>().listenToCategories(),
              child: ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSizes.p16,
                  vertical: AppSizes.v16,
                ),
                itemCount: state.categories.length,
                itemBuilder: (context, index) {
                  final category = state.categories[index];
                  return CategoryListTile(
                    category: category,
                    onDelete: () async {
                      try {
                        await context
                            .read<CategoriesCubit>()
                            .deleteCategory(category.id);
                      } catch (e) {
                        if (context.mounted) {
                          context.showSnackBar(e.toString(), isError: true);
                        }
                      }
                    },
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _openAddCategory(BuildContext context) {
    AddCategoryDialog.show(
      context,
      onAdd: (name) => context.read<CategoriesCubit>().addCategory(name),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.v16,
      ),
      itemCount: 5,
      itemBuilder: (context, index) => Padding(
        padding: EdgeInsets.only(bottom: AppSizes.v8),
        child: AppShimmer(
          width: double.infinity,
          height: 64,
          borderRadius: AppSizes.r12,
        ),
      ),
    );
  }
}

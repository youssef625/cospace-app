import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/categories/view_model/categories_cubit.dart';
import 'package:cospace_vendor/features/categories/view_model/categories_state.dart';
import 'package:cospace_vendor/features/venues/model/venue_model.dart';
import 'package:cospace_vendor/features/venues/view/add_venue_screen.dart';
import 'package:cospace_vendor/features/venues/view_model/venues_cubit.dart';
import 'package:cospace_vendor/features/venues/view_model/venues_state.dart';
import 'package:cospace_vendor/features/venues/widgets/venue_summary_card.dart';
import 'package:cospace_vendor/shared/vendor_app_bar_actions.dart';
import 'package:cospace_vendor/shared/app_shimmer.dart';
import 'package:cospace_vendor/shared/empty_error_states.dart';

/// Screen listing all workspace venues registered by the vendor.
class VenuesListScreen extends StatelessWidget {
  const VenuesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.venuesTab,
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
        onPressed: () => _navigateToAddVenue(context),
        icon: const Icon(AppIcons.add),
        label: Text(context.l10n.addVenue),
      ),
      body: BlocConsumer<VenuesCubit, VenuesState>(
        listener: (context, state) {
          if (state is VenuesLoaded && state.message != null) {
            context.showSnackBar(state.message!);
          } else if (state is VenuesError) {
            context.showSnackBar(state.message, isError: true);
          }
        },
        builder: (context, state) {
          if (state is VenuesLoading) {
            return _buildShimmerList();
          }

          if (state is VenuesError) {
            return ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<VenuesCubit>().listenToVenues(),
            );
          }

          if (state is VenuesLoaded) {
            if (state.venues.isEmpty) {
              return EmptyStateWidget(
                message: context.l10n.noVenuesYet,
                subtitle: context.l10n.addVenueHint,
                icon: AppIcons.venues,
                actionText: context.l10n.addVenue,
                onAction: () => _navigateToAddVenue(context),
              );
            }

            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<VenuesCubit>().listenToVenues(),
              child: BlocBuilder<CategoriesCubit, CategoriesState>(
                builder: (context, catState) {
                  final catMap = <String, String>{};
                  if (catState is CategoriesLoaded) {
                    for (final c in catState.categories) {
                      catMap[c.id] = c.name;
                    }
                  }

                  return ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.p16,
                      vertical: AppSizes.v16,
                    ),
                    itemCount: state.venues.length,
                    itemBuilder: (context, index) {
                      final venue = state.venues[index];
                      return VenueSummaryCard(
                        venue: venue,
                        categoryName: catMap[venue.categoryId],
                        onEdit: () => _navigateToEditVenue(context, venue),
                        onDelete: () => _confirmDelete(context, venue.id),
                      );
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

  void _navigateToAddVenue(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddVenueScreen()),
    );
  }

  void _navigateToEditVenue(BuildContext context, VenueModel venue) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddVenueScreen(venueToEdit: venue),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String venueId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.delete),
        content: Text(context.l10n.confirmDeleteVenue),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colorScheme.error,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                await context.read<VenuesCubit>().deleteVenue(venueId);
              } catch (e) {
                if (context.mounted) {
                  context.showSnackBar(e.toString(), isError: true);
                }
              }
            },
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.v16,
      ),
      itemCount: 3,
      itemBuilder: (context, index) => Padding(
        padding: EdgeInsets.only(bottom: AppSizes.v16),
        child: AppShimmer(
          width: double.infinity,
          height: 220,
          borderRadius: AppSizes.r16,
        ),
      ),
    );
  }
}

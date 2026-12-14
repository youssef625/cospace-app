import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/bookings/view/booking_details_sheet.dart';
import 'package:cospace_vendor/features/bookings/view_model/bookings_cubit.dart';
import 'package:cospace_vendor/features/bookings/view_model/bookings_state.dart';
import 'package:cospace_vendor/features/bookings/widgets/booking_card_widget.dart';
import 'package:cospace_vendor/features/venues/view_model/venues_cubit.dart';
import 'package:cospace_vendor/features/venues/view_model/venues_state.dart';
import 'package:cospace_vendor/shared/vendor_app_bar_actions.dart';
import 'package:cospace_vendor/shared/app_shimmer.dart';
import 'package:cospace_vendor/shared/empty_error_states.dart';

/// Screen displaying the live reservations and booked rooms across venues.
class BookingsDashboardScreen extends StatelessWidget {
  const BookingsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.bookedRooms,
          style: TextStyle(
            fontSize: AppFonts.heading2,
            fontWeight: AppFonts.bold,
          ),
        ),
        actions: const [
          VendorAppBarActions(),
        ],
      ),
      body: Column(
        children: [
          // Filter by venue chips / dropdown
          _buildVenueFilterHeader(context),
          Expanded(
            child: BlocBuilder<BookingsCubit, BookingsState>(
              builder: (context, state) {
                if (state is BookingsLoading) {
                  return _buildShimmerList();
                }

                if (state is BookingsError) {
                  return ErrorStateWidget(
                    message: state.message,
                    onRetry: () =>
                        context.read<BookingsCubit>().listenToBookings(),
                  );
                }

                if (state is BookingsLoaded) {
                  if (state.filteredBookings.isEmpty) {
                    return EmptyStateWidget(
                      message: context.l10n.noBookingsYet,
                      icon: AppIcons.bookings,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async =>
                        context.read<BookingsCubit>().listenToBookings(),
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSizes.p16,
                        vertical: AppSizes.v12,
                      ),
                      itemCount: state.filteredBookings.length,
                      itemBuilder: (context, index) {
                        final booking = state.filteredBookings[index];
                        return BookingCardWidget(
                          reservation: booking,
                          onTap: () =>
                              BookingDetailsSheet.show(context, booking),
                        );
                      },
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVenueFilterHeader(BuildContext context) {
    return BlocBuilder<VenuesCubit, VenuesState>(
      builder: (context, venueState) {
        if (venueState is! VenuesLoaded || venueState.venues.isEmpty) {
          return const SizedBox.shrink();
        }

        return BlocBuilder<BookingsCubit, BookingsState>(
          builder: (context, bookingState) {
            String? selectedVenueId;
            if (bookingState is BookingsLoaded) {
              selectedVenueId = bookingState.selectedVenueId;
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                horizontal: AppSizes.p16,
                vertical: AppSizes.v8,
              ),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text(context.l10n.allVenues),
                    selected: selectedVenueId == null,
                    onSelected: (_) =>
                        context.read<BookingsCubit>().filterByVenue(null),
                  ),
                  ...venueState.venues.map((venue) {
                    return Padding(
                      padding: EdgeInsetsDirectional.only(start: AppSizes.p8),
                      child: ChoiceChip(
                        label: Text(venue.name),
                        selected: selectedVenueId == venue.id,
                        onSelected: (_) => context
                            .read<BookingsCubit>()
                            .filterByVenue(venue.id),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.v16,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => Padding(
        padding: EdgeInsets.only(bottom: AppSizes.v12),
        child: AppShimmer(
          width: double.infinity,
          height: 100,
          borderRadius: AppSizes.r16,
        ),
      ),
    );
  }
}

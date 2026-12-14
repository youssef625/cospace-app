import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cospace_customer/core/constants/app_fonts.dart';
import 'package:cospace_customer/core/constants/app_icons.dart';
import 'package:cospace_customer/core/constants/app_sizes.dart';
import 'package:cospace_customer/core/services/maps_service.dart';
import 'package:cospace_customer/core/utils/extensions/context_extensions.dart';
import 'package:cospace_customer/features/auth/view_model/auth_cubit.dart';
import 'package:cospace_customer/features/auth/view_model/auth_state.dart';
import 'package:cospace_customer/features/home/model/venue_model.dart';
import 'package:cospace_customer/features/home/widgets/venue_image.dart';
import 'package:cospace_customer/features/reservation/view_model/reservation_cubit.dart';
import 'package:cospace_customer/features/reservation/view_model/reservation_state.dart';
import 'package:cospace_customer/features/reservation/widgets/guests_seat_counter.dart';
import 'package:cospace_customer/features/reservation/widgets/interactive_room_table_map.dart';
import 'package:cospace_customer/features/reservation/widgets/realtime_time_slots_wrap.dart';
import 'package:cospace_customer/features/reservation/widgets/reservation_date_picker.dart';
import 'package:cospace_customer/shared/custom_button.dart';

/// Venue details plus the live booking form (room map, seats, date, slots).
class VenueDetailsScreen extends StatefulWidget {
  const VenueDetailsScreen({super.key, required this.venue});

  final VenueModel venue;

  @override
  State<VenueDetailsScreen> createState() => _VenueDetailsScreenState();
}

class _VenueDetailsScreenState extends State<VenueDetailsScreen> {
  late final ReservationCubit _reservationCubit;

  @override
  void initState() {
    super.initState();
    _reservationCubit = context.read<ReservationCubit>();
    _reservationCubit.startBooking(
      venueId: widget.venue.id,
      roomsCount: widget.venue.roomsCount,
      maxSeats: widget.venue.seatsPerRoom,
    );
  }

  @override
  void dispose() {
    _reservationCubit.stopWatching();
    super.dispose();
  }

  String _noticeMessage(
    BuildContext context,
    BookingNotice notice,
    ReservationSlotsLoaded state,
  ) {
    switch (notice) {
      case BookingNotice.success:
        return context.l10n.bookingSuccess;
      case BookingNotice.slotTaken:
        return context.l10n.slotAlreadyBooked;
      case BookingNotice.incomplete:
        return state.selectedRoomNumber == null
            ? context.l10n.selectRoom
            : context.l10n.selectTimeSlot;
      case BookingNotice.invalidSeats:
        return context.l10n.maxSeatsReached;
      case BookingNotice.invalidSlot:
        return context.l10n.selectTimeSlot;
      case BookingNotice.loginRequired:
        return context.l10n.loginRequired;
      case BookingNotice.failed:
        return context.l10n.bookingFailed;
    }
  }

  void _confirm() {
    final authState = context.read<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final customerId = user?.uid ?? '';
    final customerName = (user?.fullName.trim().isNotEmpty ?? false)
        ? user!.fullName.trim()
        : (user?.email.trim().isNotEmpty ?? false)
            ? user!.email.trim()
            : 'Customer';
    context.read<ReservationCubit>().confirmRealtimeBooking(
          venueId: widget.venue.id,
          venueName: widget.venue.name,
          customerId: customerId,
          customerName: customerName,
        );
  }

  Future<void> _openMaps() async {
    final launched = await MapsService.instance
        .openInGoogleMaps(widget.venue.lat, widget.venue.lng);
    if (!launched && mounted) {
      context.showSnackBar(context.l10n.unableToOpenMaps, isError: true);
    }
  }

  Future<void> _openDirections() async {
    final launched = await MapsService.instance
        .openDirections(widget.venue.lat, widget.venue.lng);
    if (!launched && mounted) {
      context.showSnackBar(context.l10n.unableToOpenMaps, isError: true);
    }
  }

  Widget _sectionCard(
    BuildContext context, {
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsetsDirectional.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.colorScheme.outline.withValues(alpha: 0.6),
        ),
      ),
      child: child,
    );
  }

  Widget _buildVenueHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.venue.name,
          style: TextStyle(
            fontSize: AppFonts.heading2,
            fontWeight: AppFonts.bold,
            color: context.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: AppSizes.v8),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Tooltip(
              message: context.l10n.openInGoogleMaps,
              child: InkWell(
                onTap: _openMaps,
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: context.colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: context.colorScheme.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        AppIcons.location,
                        size: AppSizes.iconSmall,
                        color: context.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.venue.coordinatesLabel,
                        style: TextStyle(
                          fontSize: AppFonts.bodySmall,
                          fontWeight: AppFonts.semiBold,
                          color: context.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.open_in_new,
                        size: 14,
                        color: context.colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: _openDirections,
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              icon: const Icon(Icons.directions_outlined, size: 16),
              label: Text(context.l10n.getDirections),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: context.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AppIcons.room,
                    size: 14,
                    color: context.colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${widget.venue.roomsCount} ${context.l10n.rooms}',
                    style: TextStyle(
                      fontSize: AppFonts.caption,
                      fontWeight: AppFonts.semiBold,
                      color: context.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (widget.venue.description.trim().isNotEmpty) ...[
          SizedBox(height: AppSizes.v16),
          Text(
            context.l10n.description,
            style: TextStyle(
              fontSize: AppFonts.bodyLarge,
              fontWeight: AppFonts.semiBold,
              color: context.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: AppSizes.v4),
          Text(
            widget.venue.description,
            style: TextStyle(
              fontSize: AppFonts.bodyMedium,
              color: context.colorScheme.onSurface.withValues(alpha: 0.75),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRoomSection(
    BuildContext context,
    ReservationSlotsLoaded? loaded, {
    EdgeInsetsGeometry? cardPadding,
  }) {
    return _sectionCard(
      context,
      padding: cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.selectRoom,
            style: TextStyle(
              fontSize: AppFonts.bodyLarge,
              fontWeight: AppFonts.semiBold,
              color: context.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: AppSizes.v12),
          InteractiveRoomTableMap(
            roomsCount: widget.venue.roomsCount,
            selectedRoomNumber: loaded?.selectedRoomNumber,
            isRoomBooked: loaded == null ? null : loaded.isRoomFullyBooked,
            onRoomSelected: (roomNumber) {
              context.read<ReservationCubit>().selectRoomNumber(roomNumber);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBookingControlsSection(
    BuildContext context,
    ReservationSlotsLoaded? loaded, {
    EdgeInsetsGeometry? cardPadding,
  }) {
    return _sectionCard(
      context,
      padding: cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.reservationDate,
            style: TextStyle(
              fontSize: AppFonts.bodyLarge,
              fontWeight: AppFonts.semiBold,
              color: context.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: AppSizes.v8),
          ReservationDatePicker(
            selectedDate: loaded?.selectedDate,
            onDateSelected: (date) {
              context.read<ReservationCubit>().selectDate(date);
            },
          ),
          SizedBox(height: AppSizes.v20),
          Text(
            context.l10n.amountOfGuests,
            style: TextStyle(
              fontSize: AppFonts.bodyLarge,
              fontWeight: AppFonts.semiBold,
              color: context.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: AppSizes.v8),
          GuestsSeatCounter(
            currentCount: loaded?.seatsCount ?? 1,
            maxSeats: loaded?.maxSeats ?? widget.venue.seatsPerRoom,
            onIncrement: () =>
                context.read<ReservationCubit>().incrementGuestSeats(),
            onDecrement: () =>
                context.read<ReservationCubit>().decrementGuestSeats(),
          ),
          SizedBox(height: AppSizes.v20),
          Text(
            context.l10n.availableTimeSlots,
            style: TextStyle(
              fontSize: AppFonts.bodyLarge,
              fontWeight: AppFonts.semiBold,
              color: context.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: AppSizes.v8),
          RealtimeTimeSlotsWrap(
            state: loaded,
            onSlotSelected: (slot) {
              context.read<ReservationCubit>().selectTimeSlot(slot);
            },
          ),
          SizedBox(height: AppSizes.v24),
          CustomButton(
            text: context.l10n.confirmBooking,
            isLoading: loaded?.isSubmitting ?? false,
            onPressed: loaded == null ? null : _confirm,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.venueDetails),
        leading: IconButton(
          icon: const Icon(AppIcons.arrowBack),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: BlocConsumer<ReservationCubit, ReservationState>(
        listenWhen: (previous, current) {
          if (current is! ReservationSlotsLoaded) return false;
          if (previous is! ReservationSlotsLoaded) return current.notice != null;
          return current.noticeId != previous.noticeId;
        },
        listener: (context, state) {
          if (state is! ReservationSlotsLoaded || state.notice == null) return;
          final notice = state.notice!;
          context.showSnackBar(
            _noticeMessage(context, notice, state),
            isError: notice != BookingNotice.success,
          );
          if (notice == BookingNotice.success) {
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          final loaded = state is ReservationSlotsLoaded ? state : null;

          return LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 800;

              if (isWide) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VenueImage(
                            imageUrl: widget.venue.imageUrl,
                            width: double.infinity,
                            height: 240,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          const SizedBox(height: 20),
                          _sectionCard(
                            context,
                            padding: const EdgeInsets.all(20),
                            child: _buildVenueHeader(context),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 6,
                                child: _buildRoomSection(
                                  context,
                                  loaded,
                                  cardPadding: const EdgeInsets.all(20),
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 5,
                                child: _buildBookingControlsSection(
                                  context,
                                  loaded,
                                  cardPadding: const EdgeInsets.all(20),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VenueImage(
                      imageUrl: widget.venue.imageUrl,
                      width: double.infinity,
                      height: 200.h,
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.all(AppSizes.p16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildVenueHeader(context),
                          SizedBox(height: AppSizes.v16),
                          _buildRoomSection(context, loaded),
                          SizedBox(height: AppSizes.v16),
                          _buildBookingControlsSection(context, loaded),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:cospace_customer/core/constants/app_constants.dart';
import 'package:cospace_customer/core/constants/app_sizes.dart';
import 'package:cospace_customer/core/utils/extensions/context_extensions.dart';
import 'package:cospace_customer/core/utils/extensions/date_extensions.dart';
import 'package:cospace_customer/features/auth/view_model/auth_cubit.dart';
import 'package:cospace_customer/features/auth/view_model/auth_state.dart';
import 'package:cospace_customer/features/reservation/model/booking_model.dart';
import 'package:cospace_customer/features/reservation/model/reservation_repository.dart';
import 'package:cospace_customer/features/reservation/view_model/customer_bookings_cubit.dart';
import 'package:cospace_customer/features/reservation/view_model/customer_bookings_state.dart';

class EditBookingSheet extends StatefulWidget {
  final BookingModel booking;
  final ReservationRepository? reservationRepository;

  const EditBookingSheet({
    super.key,
    required this.booking,
    this.reservationRepository,
  });

  static Future<void> show(BuildContext context, BookingModel booking) {
    final cubit = context.read<CustomerBookingsCubit>();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlocProvider.value(
        value: cubit,
        child: EditBookingSheet(booking: booking),
      ),
    );
  }

  @override
  State<EditBookingSheet> createState() => _EditBookingSheetState();
}

class _EditBookingSheetState extends State<EditBookingSheet> {
  late int _seatsCount;
  late String _selectedDate;
  late String _selectedTimeSlot;
  bool _isRescheduling = false;
  StreamSubscription<List<BookingModel>>? _venueBookingsSub;
  List<BookingModel> _venueBookings = const [];

  @override
  void initState() {
    super.initState();
    _seatsCount = widget.booking.seatsCount;
    _selectedDate = widget.booking.date;
    _selectedTimeSlot = widget.booking.timeSlot;

    final repo = widget.reservationRepository ?? ReservationRepository();
    _venueBookingsSub = repo
        .watchVenueBookings(venueId: widget.booking.venueId)
        .listen((bookings) {
      if (!mounted) return;
      setState(() => _venueBookings = bookings);
    });
  }

  @override
  void dispose() {
    _venueBookingsSub?.cancel();
    super.dispose();
  }

  bool get _hasSeatsChanged => _seatsCount != widget.booking.seatsCount;
  bool get _hasSlotChanged =>
      _selectedDate != widget.booking.date ||
      _selectedTimeSlot != widget.booking.timeSlot;

  Set<String> get _bookedSlotsForSelectedDate {
    return _venueBookings
        .where((b) =>
            b.roomNumber == widget.booking.roomNumber &&
            b.date == _selectedDate &&
            !b.isCancelled &&
            b.id != widget.booking.id)
        .map((b) => b.timeSlot)
        .toSet();
  }

  String _noticeText(BuildContext context, CustomerBookingNotice notice) {
    switch (notice) {
      case CustomerBookingNotice.cancelledSuccess:
        return context.l10n.bookingCancelledSuccess;
      case CustomerBookingNotice.cancelFailed:
        return context.l10n.bookingCancelFailed;
      case CustomerBookingNotice.seatsUpdatedSuccess:
        return context.l10n.seatsUpdatedSuccess;
      case CustomerBookingNotice.seatsUpdateFailed:
        return context.l10n.seatsUpdateFailed;
      case CustomerBookingNotice.rescheduledSuccess:
        return context.l10n.bookingRescheduledSuccess;
      case CustomerBookingNotice.slotAlreadyBooked:
        return context.l10n.slotAlreadyBooked;
      case CustomerBookingNotice.rescheduleFailed:
        return context.l10n.bookingRescheduleFailed;
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDate = today.add(const Duration(days: 90));
    final parsed = DateTime.tryParse(_selectedDate);
    DateTime initialDate = parsed == null
        ? today
        : DateTime(parsed.year, parsed.month, parsed.day);
    if (initialDate.isBefore(today)) {
      initialDate = today;
    } else if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: lastDate,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _onSave(BuildContext context) async {
    final cubit = context.read<CustomerBookingsCubit>();
    final nav = Navigator.of(context);
    final authState = context.read<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final customerName = (user?.fullName.trim().isNotEmpty ?? false)
        ? user!.fullName.trim()
        : (user?.email.trim().isNotEmpty ?? false)
            ? user!.email.trim()
            : null;

    bool success = true;
    if (_hasSlotChanged) {
      success = await cubit.reschedule(
        oldBooking: widget.booking,
        newDate: _selectedDate,
        newTimeSlot: _selectedTimeSlot,
        newSeats: _seatsCount,
        customerName: customerName,
      );
    } else if (_hasSeatsChanged) {
      success = await cubit.updateSeatsCount(
        booking: widget.booking,
        newSeats: _seatsCount,
        customerName: customerName,
      );
    }

    if (success && mounted) {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = context.colorScheme.onSurface;

    return BlocBuilder<CustomerBookingsCubit, CustomerBookingsState>(
      builder: (context, state) {
        final isLoading = state.actionStatus == BookingActionStatus.loading;
        final bookedSlots = _bookedSlotsForSelectedDate;
        final selectedSlotUnavailable = _isRescheduling &&
            (bookedSlots.contains(_selectedTimeSlot) ||
                isTimeSlotInPast(_selectedDate, _selectedTimeSlot));
        final inlineError = state.actionStatus == BookingActionStatus.failure &&
                state.notice != null
            ? _noticeText(context, state.notice!)
            : null;

        return Container(
          decoration: BoxDecoration(
            color: context.colorScheme.surface,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(AppSizes.r24)),
          ),
          padding: EdgeInsets.only(
            left: AppSizes.p20,
            right: AppSizes.p20,
            top: AppSizes.v20,
            bottom: MediaQuery.of(context).viewInsets.bottom + AppSizes.v24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Handle
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    margin: EdgeInsets.only(bottom: AppSizes.v16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : Colors.black12,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),

                // Title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.editBooking,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: onSurface,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                SizedBox(height: AppSizes.v12),

                // Venue & Room Summary Card
                Container(
                  padding: EdgeInsets.all(AppSizes.p12),
                  decoration: BoxDecoration(
                    color: context.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppSizes.r12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.meeting_room_outlined,
                        color: context.colorScheme.primary,
                        size: 28.sp,
                      ),
                      SizedBox(width: AppSizes.p12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.booking.venueName,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: onSurface,
                              ),
                            ),
                            Text(
                              context.l10n.roomLabel(widget.booking.roomNumber),
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: onSurface.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSizes.v20),

                // 1. Edit Seats Count
                Text(
                  context.l10n.seatsGuestsLabel,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: onSurface,
                  ),
                ),
                SizedBox(height: AppSizes.v8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      icon: const Icon(Icons.remove),
                      onPressed: _seatsCount > AppConstants.minSeatsPerRoom
                          ? () => setState(() => _seatsCount--)
                          : null,
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSizes.p24),
                      child: Text(
                        context.l10n.seatsCountLabel(_seatsCount),
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: onSurface,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      icon: const Icon(Icons.add),
                      onPressed: _seatsCount < AppConstants.maxSeatsPerRoom
                          ? () => setState(() => _seatsCount++)
                          : null,
                    ),
                  ],
                ),
                SizedBox(height: AppSizes.v16),

                Divider(color: onSurface.withValues(alpha: 0.1)),
                SizedBox(height: AppSizes.v12),

                // 2. Reschedule Date & Time
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.rescheduleBooking,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: onSurface,
                      ),
                    ),
                    Switch(
                      value: _isRescheduling,
                      onChanged: (val) {
                        setState(() {
                          _isRescheduling = val;
                          if (!val) {
                            _selectedDate = widget.booking.date;
                            _selectedTimeSlot = widget.booking.timeSlot;
                          }
                        });
                      },
                    ),
                  ],
                ),

                if (_isRescheduling) ...[
                  SizedBox(height: AppSizes.v12),
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                      side: BorderSide(
                        color: onSurface.withValues(alpha: 0.2),
                      ),
                    ),
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: Text(context.l10n.bookingDateLabel(_selectedDate)),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: _pickDate,
                  ),
                  SizedBox(height: AppSizes.v16),

                  Text(
                    context.l10n.timeSlotLabel,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                  SizedBox(height: AppSizes.v8),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: AppConstants.dailyFixedTimeSlots.map((slot) {
                      final isUnavailable = bookedSlots.contains(slot) ||
                          isTimeSlotInPast(_selectedDate, slot);
                      final isSelected =
                          slot == _selectedTimeSlot && !isUnavailable;
                      return ChoiceChip(
                        label: Text(
                          slot,
                          style: isUnavailable
                              ? TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  color: onSurface.withValues(alpha: 0.4),
                                )
                              : null,
                        ),
                        selected: isSelected,
                        onSelected: isUnavailable
                            ? null
                            : (selected) {
                                if (selected) {
                                  setState(() => _selectedTimeSlot = slot);
                                }
                              },
                      );
                    }).toList(),
                  ),
                ],

                if (inlineError != null) ...[
                  SizedBox(height: AppSizes.v12),
                  Container(
                    padding: EdgeInsets.all(AppSizes.p12),
                    decoration: BoxDecoration(
                      color: context.colorScheme.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppSizes.r8),
                    ),
                    child: Text(
                      inlineError,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: context.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],

                SizedBox(height: AppSizes.v24),

                // Save Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                    ),
                    backgroundColor: context.colorScheme.primary,
                    foregroundColor: context.colorScheme.onPrimary,
                  ),
                  onPressed: (_hasSeatsChanged || _hasSlotChanged) &&
                          !isLoading &&
                          !selectedSlotUnavailable
                      ? () => _onSave(context)
                      : null,
                  child: isLoading
                      ? SizedBox(
                          height: 20.h,
                          width: 20.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: context.colorScheme.onPrimary,
                          ),
                        )
                      : Text(
                          _hasSlotChanged
                              ? context.l10n.confirmReschedule
                              : context.l10n.saveSeats,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

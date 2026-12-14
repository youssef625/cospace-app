import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cospace_customer/core/constants/app_sizes.dart';
import 'package:cospace_customer/core/services/firebase_service.dart';
import 'package:cospace_customer/core/utils/extensions/context_extensions.dart';
import 'package:cospace_customer/features/auth/view_model/auth_cubit.dart';
import 'package:cospace_customer/features/auth/view_model/auth_state.dart';
import 'package:cospace_customer/features/reservation/model/booking_model.dart';
import 'package:cospace_customer/features/reservation/view_model/customer_bookings_cubit.dart';
import 'package:cospace_customer/features/reservation/view_model/customer_bookings_state.dart';
import 'package:cospace_customer/features/reservation/widgets/edit_booking_sheet.dart';
import 'package:cospace_customer/shared/empty_error_states.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    String customerId = '';
    if (authState is AuthAuthenticated) {
      customerId = authState.user.uid;
    } else {
      customerId = FirebaseService.instance.currentUser?.uid ?? '';
    }

    return BlocProvider(
      create: (context) => CustomerBookingsCubit()..watchBookings(customerId),
      child: _MyBookingsView(customerId: customerId),
    );
  }
}

class _MyBookingsView extends StatelessWidget {
  const _MyBookingsView({required this.customerId});

  final String customerId;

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

  bool _isErrorNotice(CustomerBookingNotice notice) {
    return notice == CustomerBookingNotice.cancelFailed ||
        notice == CustomerBookingNotice.seatsUpdateFailed ||
        notice == CustomerBookingNotice.slotAlreadyBooked ||
        notice == CustomerBookingNotice.rescheduleFailed;
  }

  void _confirmCancel(BuildContext context, BookingModel booking) {
    final cubit = context.read<CustomerBookingsCubit>();
    final authState = context.read<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final customerName = (user?.fullName.trim().isNotEmpty ?? false)
        ? user!.fullName.trim()
        : (user?.email.trim().isNotEmpty ?? false)
            ? user!.email.trim()
            : null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.cancelBooking),
        content: Text(context.l10n.confirmCancelBooking(booking.venueName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(context.l10n.back),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: context.colorScheme.error,
              foregroundColor: context.colorScheme.onError,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              cubit.cancelBooking(booking, customerName: customerName);
            },
            child: Text(context.l10n.confirmCancel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = context.colorScheme.onSurface;
    final successColor =
        isDark ? Colors.green.shade300 : Colors.green.shade700;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.myBookings),
        centerTitle: true,
      ),
      body: BlocConsumer<CustomerBookingsCubit, CustomerBookingsState>(
        listenWhen: (previous, current) =>
            current.notice != null && current.noticeId != previous.noticeId,
        listener: (context, state) {
          final notice = state.notice;
          if (notice == null) return;
          context.showSnackBar(
            _noticeText(context, notice),
            isError: _isErrorNotice(notice),
          );
        },
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.hasLoadError && state.bookings.isEmpty) {
            return ErrorStateWidget(
              message: context.l10n.bookingsLoadFailed,
              onRetry: () => context
                  .read<CustomerBookingsCubit>()
                  .watchBookings(customerId),
            );
          }

          if (state.bookings.isEmpty) {
            return EmptyStateWidget(
              message: context.l10n.noBookingsYet,
              icon: Icons.event_busy_outlined,
            );
          }

          return ListView.separated(
            padding: EdgeInsets.symmetric(
              horizontal: AppSizes.p16,
              vertical: AppSizes.v16,
            ),
            itemCount: state.bookings.length,
            separatorBuilder: (context, index) =>
                SizedBox(height: AppSizes.v12),
            itemBuilder: (context, index) {
              final booking = state.bookings[index];
              final isCancelled = booking.isCancelled;
              final badgeColor =
                  isCancelled ? context.colorScheme.error : successColor;

              return Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.r16),
                  side: BorderSide(
                    color: isCancelled
                        ? context.colorScheme.error.withValues(alpha: 0.35)
                        : context.colorScheme.outline.withValues(alpha: 0.5),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.p16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row: Venue Name & Status Chip
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              booking.venueName,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: onSurface,
                                decoration: isCancelled
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: AppSizes.p8),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Text(
                              isCancelled
                                  ? context.l10n.cancelled
                                  : context.l10n.confirmed,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSizes.v8),

                      // Details: Room, Seats, Date, Time Slot
                      Wrap(
                        spacing: 12.w,
                        runSpacing: 6.h,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.meeting_room,
                                  size: 16.sp,
                                  color: context.colorScheme.primary),
                              SizedBox(width: 4.w),
                              Text(
                                context.l10n.roomLabel(booking.roomNumber),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: onSurface.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.people_outline,
                                  size: 16.sp,
                                  color: context.colorScheme.primary),
                              SizedBox(width: 4.w),
                              Text(
                                context.l10n.seatsCountLabel(booking.seatsCount),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: onSurface.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.calendar_today_outlined,
                                  size: 16.sp,
                                  color: context.colorScheme.primary),
                              SizedBox(width: 4.w),
                              Text(
                                booking.date,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: onSurface.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.access_time,
                                  size: 16.sp,
                                  color: context.colorScheme.primary),
                              SizedBox(width: 4.w),
                              Text(
                                booking.timeSlot,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: onSurface.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      if (!isCancelled) ...[
                        SizedBox(height: AppSizes.v12),
                        const Divider(),
                        SizedBox(height: AppSizes.v4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: context.colorScheme.error,
                              ),
                              icon: const Icon(Icons.cancel_outlined, size: 18),
                              label: Text(context.l10n.cancelBooking),
                              onPressed: () => _confirmCancel(context, booking),
                            ),
                            SizedBox(width: AppSizes.p8),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: context.colorScheme.primary,
                                foregroundColor: context.colorScheme.onPrimary,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppSizes.r8),
                                ),
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: Text(context.l10n.editBooking),
                              onPressed: () =>
                                  EditBookingSheet.show(context, booking),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

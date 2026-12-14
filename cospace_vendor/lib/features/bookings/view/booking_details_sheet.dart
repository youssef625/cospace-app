import 'package:flutter/material.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/bookings/model/reservation_model.dart';
import 'package:cospace_vendor/shared/custom_button.dart';

/// Bottom sheet displaying detailed breakdown of a customer booking.
class BookingDetailsSheet extends StatelessWidget {
  const BookingDetailsSheet({super.key, required this.reservation});

  final ReservationModel reservation;

  static void show(BuildContext context, ReservationModel reservation) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BookingDetailsSheet(reservation: reservation),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSizes.p24),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.r24),
        ),
      ),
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
          Row(
            children: [
              Icon(
                AppIcons.bookings,
                color: context.colorScheme.primary,
                size: AppSizes.iconMedium,
              ),
              SizedBox(width: AppSizes.p8),
              Text(
                context.l10n.bookingDetails,
                style: TextStyle(
                  fontSize: AppFonts.heading2,
                  fontWeight: AppFonts.bold,
                  color: context.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSizes.v16),
          _buildInfoRow(
            context,
            icon: AppIcons.venues,
            label: context.l10n.venuesTab,
            value: reservation.venueName,
          ),
          _buildInfoRow(
            context,
            icon: AppIcons.room,
            label: context.l10n.roomNumber(reservation.roomNumber),
            value: context.l10n.seatsBooked(reservation.seatsCount),
          ),
          _buildInfoRow(
            context,
            icon: AppIcons.date,
            label: context.l10n.date,
            value: reservation.reservationDate,
          ),
          _buildInfoRow(
            context,
            icon: AppIcons.time,
            label: context.l10n.time,
            value: reservation.timeSlot,
          ),
          if (reservation.displayCustomer.isNotEmpty)
            _buildInfoRow(
              context,
              icon: AppIcons.person,
              label: context.l10n.customer,
              value: reservation.displayCustomer,
            ),
          _buildInfoRow(
            context,
            icon: reservation.isCancelled
                ? Icons.cancel_outlined
                : Icons.check_circle_outline,
            label: context.l10n.status,
            value: reservation.isCancelled
                ? context.l10n.cancelled
                : context.l10n.confirmed,
          ),
          SizedBox(height: AppSizes.v20),
          CustomButton(
            text: context.l10n.close,
            onPressed: () => Navigator.of(context).pop(),
            backgroundColor: context.colorScheme.surfaceContainerHighest,
            foregroundColor: context.colorScheme.onSurface,
          ),
          SizedBox(height: AppSizes.v8),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSizes.v12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(AppSizes.p8),
            decoration: BoxDecoration(
              color: context.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.r8),
            ),
            child: Icon(
              icon,
              size: AppSizes.iconSmall,
              color: context.colorScheme.primary,
            ),
          ),
          SizedBox(width: AppSizes.p12),
          Text(
            label,
            style: TextStyle(
              fontSize: AppFonts.bodyMedium,
              color: context.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          SizedBox(width: AppSizes.p8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFonts.bodyMedium,
                fontWeight: AppFonts.semiBold,
                color: context.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

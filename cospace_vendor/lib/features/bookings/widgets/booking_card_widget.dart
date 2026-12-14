import 'package:flutter/material.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/bookings/model/reservation_model.dart';

/// Card displaying details of a customer's room reservation.
class BookingCardWidget extends StatelessWidget {
  const BookingCardWidget({
    super.key,
    required this.reservation,
    required this.onTap,
  });

  final ReservationModel reservation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsetsDirectional.only(bottom: AppSizes.v12),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: context.colorScheme.outline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        child: Padding(
          padding: EdgeInsets.all(AppSizes.p16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      reservation.venueName.isNotEmpty
                          ? reservation.venueName
                          : context.l10n.venuesTab,
                      style: TextStyle(
                        fontSize: AppFonts.bodyLarge,
                        fontWeight: AppFonts.bold,
                        color: context.colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (reservation.isCancelled) ...[
                    Container(
                      margin: EdgeInsetsDirectional.only(end: AppSizes.p8),
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSizes.p8,
                        vertical: AppSizes.v4,
                      ),
                      decoration: BoxDecoration(
                        color: context.colorScheme.error.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppSizes.r8),
                      ),
                      child: Text(
                        context.l10n.cancelled,
                        style: TextStyle(
                          fontSize: AppFonts.caption,
                          fontWeight: AppFonts.bold,
                          color: context.colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.p8,
                      vertical: AppSizes.v4,
                    ),
                    decoration: BoxDecoration(
                      color: context.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppSizes.r8),
                    ),
                    child: Text(
                      context.l10n.roomNumber(reservation.roomNumber),
                      style: TextStyle(
                        fontSize: AppFonts.caption,
                        fontWeight: AppFonts.semiBold,
                        color: context.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSizes.v8),
              const Divider(height: 1),
              SizedBox(height: AppSizes.v8),
              Row(
                children: [
                  Icon(
                    AppIcons.date,
                    size: AppSizes.iconSmall,
                    color: context.colorScheme.primary,
                  ),
                  SizedBox(width: AppSizes.p4),
                  Text(
                    reservation.reservationDate,
                    style: TextStyle(
                      fontSize: AppFonts.bodySmall,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    AppIcons.time,
                    size: AppSizes.iconSmall,
                    color: context.colorScheme.primary,
                  ),
                  SizedBox(width: AppSizes.p4),
                  Text(
                    reservation.timeSlot,
                    style: TextStyle(
                      fontSize: AppFonts.bodySmall,
                      fontWeight: AppFonts.semiBold,
                      color: context.colorScheme.primary,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    AppIcons.seat,
                    size: AppSizes.iconSmall,
                    color: context.colorScheme.primary,
                  ),
                  SizedBox(width: AppSizes.p4),
                  Text(
                    context.l10n.seatsBooked(reservation.seatsCount),
                    style: TextStyle(
                      fontSize: AppFonts.bodySmall,
                      color: context.colorScheme.onSurface,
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
}

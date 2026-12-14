import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cospace_customer/core/constants/app_icons.dart';
import 'package:cospace_customer/core/constants/app_sizes.dart';
import 'package:cospace_customer/core/constants/app_fonts.dart';
import 'package:cospace_customer/core/services/maps_service.dart';
import 'package:cospace_customer/core/utils/extensions/context_extensions.dart';
import 'package:cospace_customer/features/home/model/venue_model.dart';
import 'package:cospace_customer/features/home/widgets/venue_image.dart';
import 'package:cospace_customer/features/reservation/view/venue_details_screen.dart';

/// Card displaying a venue summary in the home list.
class CustomerVenueCard extends StatelessWidget {
  const CustomerVenueCard({super.key, required this.venue});

  final VenueModel venue;

  Future<void> _openMaps(BuildContext context) async {
    final launched =
        await MapsService.instance.openInGoogleMaps(venue.lat, venue.lng);
    if (!launched && context.mounted) {
      context.showSnackBar(context.l10n.unableToOpenMaps, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => VenueDetailsScreen(venue: venue),
          ),
        );
      },
      child: Container(
        margin: EdgeInsetsDirectional.only(bottom: AppSizes.v12),
        decoration: BoxDecoration(
          color: context.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSizes.r12),
          border: Border.all(color: context.colorScheme.outline),
        ),
        child: Row(
          children: [
            // Venue Image
            VenueImage(
              imageUrl: venue.imageUrl,
              width: 100.w,
              height: 100.w,
              borderRadius: BorderRadiusDirectional.horizontal(
                start: Radius.circular(AppSizes.r12),
              ),
            ),
            SizedBox(width: AppSizes.p12),
            // Venue Info
            Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  vertical: AppSizes.v12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      venue.name,
                      style: TextStyle(
                        fontSize: AppFonts.bodyLarge,
                        fontWeight: AppFonts.semiBold,
                        color: context.colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: AppSizes.v4),
                    Tooltip(
                      message: context.l10n.openInGoogleMaps,
                      child: InkWell(
                        onTap: () => _openMaps(context),
                        borderRadius: BorderRadius.circular(AppSizes.r8),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Icon(
                                AppIcons.location,
                                size: AppSizes.iconSmall,
                                color: context.colorScheme.primary,
                              ),
                              SizedBox(width: AppSizes.p4),
                              Flexible(
                                child: Text(
                                  venue.coordinatesLabel,
                                  style: TextStyle(
                                    fontSize: AppFonts.bodySmall,
                                    fontWeight: AppFonts.medium,
                                    color: context.colorScheme.primary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(width: AppSizes.p4),
                              Icon(
                                Icons.open_in_new,
                                size: 13,
                                color: context.colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: AppSizes.v4),
                    Row(
                      children: [
                        Icon(
                          AppIcons.room,
                          size: AppSizes.iconSmall,
                          color: context.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                        SizedBox(width: AppSizes.p4),
                        Text(
                          '${venue.roomsCount} ${context.l10n.rooms}',
                          style: TextStyle(
                            fontSize: AppFonts.bodySmall,
                            color: context.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.only(end: AppSizes.p12),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: AppSizes.iconSmall,
                color: context.colorScheme.onSurface.withValues(alpha: 0.38),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

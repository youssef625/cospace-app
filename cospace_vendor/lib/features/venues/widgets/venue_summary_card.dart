import 'package:flutter/material.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/services/location_service.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/venues/model/venue_model.dart';
import 'package:cospace_vendor/features/venues/widgets/venue_image_view.dart';

/// Card displaying venue summary in the venues list.
class VenueSummaryCard extends StatelessWidget {
  final VenueModel venue;
  final String? categoryName;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const VenueSummaryCard({
    super.key,
    required this.venue,
    this.categoryName,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsetsDirectional.only(bottom: AppSizes.v16),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: context.colorScheme.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Venue Image
          SizedBox(
            height: 160,
            width: double.infinity,
            child: _buildImage(context),
          ),
          Padding(
            padding: EdgeInsets.all(AppSizes.p16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        venue.name,
                        style: TextStyle(
                          fontSize: AppFonts.heading3,
                          fontWeight: AppFonts.bold,
                          color: context.colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (onEdit != null)
                          IconButton(
                            icon: Icon(
                              Icons.edit_outlined,
                              color: context.colorScheme.primary,
                              size: AppSizes.iconMedium,
                            ),
                            tooltip: context.l10n.edit,
                            onPressed: onEdit,
                          ),
                        if (onDelete != null)
                          IconButton(
                            icon: Icon(
                              AppIcons.delete,
                              color: context.colorScheme.error,
                              size: AppSizes.iconMedium,
                            ),
                            tooltip: context.l10n.delete,
                            onPressed: onDelete,
                          ),
                      ],
                    ),
                  ],
                ),
                if (categoryName != null) ...[
                  SizedBox(height: AppSizes.v4),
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
                      categoryName!,
                      style: TextStyle(
                        fontSize: AppFonts.caption,
                        fontWeight: AppFonts.medium,
                        color: context.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: AppSizes.v8),
                Text(
                  venue.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFonts.bodySmall,
                    color: context.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                SizedBox(height: AppSizes.v12),
                const Divider(height: 1),
                SizedBox(height: AppSizes.v12),
                Row(
                  children: [
                    Icon(
                      AppIcons.room,
                      size: AppSizes.iconSmall,
                      color: context.colorScheme.primary,
                    ),
                    SizedBox(width: AppSizes.p4),
                    Flexible(
                      child: Text(
                        '${venue.roomsCount} ${context.l10n.roomsCount}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFonts.bodySmall,
                          fontWeight: AppFonts.medium,
                          color: context.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    SizedBox(width: AppSizes.p8),
                    Flexible(
                      child: Tooltip(
                        message: context.l10n.openInGoogleMaps,
                        child: InkWell(
                          onTap: () => _openMaps(context),
                          borderRadius: BorderRadius.circular(AppSizes.r8),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSizes.p4,
                              vertical: AppSizes.v4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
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
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      fontSize: AppFonts.caption,
                                      fontWeight: AppFonts.medium,
                                      color: context.colorScheme.primary,
                                    ),
                                  ),
                                ),
                                SizedBox(width: AppSizes.p4),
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
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openMaps(BuildContext context) async {
    final launched =
        await LocationService.instance.openInGoogleMaps(venue.lat, venue.lng);
    if (!launched && context.mounted) {
      context.showSnackBar(context.l10n.unableToOpenMaps, isError: true);
    }
  }

  Widget _buildImage(BuildContext context) {
    return VenueImageView(
      imageUrl: venue.imageUrl,
      placeholder: Container(
        color: context.colorScheme.surfaceContainerHighest,
        child: Icon(
          AppIcons.venues,
          size: AppSizes.iconLarge * 1.5,
          color: context.colorScheme.onSurface.withValues(alpha: 0.38),
        ),
      ),
      errorWidget: Container(
        color: context.colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.broken_image),
      ),
    );
  }
}

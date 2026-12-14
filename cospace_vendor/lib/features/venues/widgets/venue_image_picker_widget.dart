import 'package:flutter/material.dart';
import 'package:cospace_vendor/core/constants/app_enums.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/services/image_picker_service.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/venues/widgets/venue_image_view.dart';

/// Reusable widget allowing the vendor to pick a venue image via Camera or Gallery.
class VenueImagePickerWidget extends StatefulWidget {
  const VenueImagePickerWidget({
    super.key,
    required this.onImageSelected,
    this.initialImagePath,
  });

  final ValueChanged<String> onImageSelected;
  final String? initialImagePath;

  @override
  State<VenueImagePickerWidget> createState() => _VenueImagePickerWidgetState();
}

class _VenueImagePickerWidgetState extends State<VenueImagePickerWidget> {
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _imagePath = widget.initialImagePath;
  }

  Future<void> _pick(ImageSourceType source) async {
    try {
      final path =
          await ImagePickerService.instance.pickImage(source: source);
      if (path != null && mounted) {
        setState(() => _imagePath = path);
        widget.onImageSelected(path);
      }
    } catch (e) {
      if (mounted) {
        context.showSnackBar(e.toString(), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.venueImage,
          style: TextStyle(
            fontSize: AppFonts.bodyMedium,
            fontWeight: AppFonts.semiBold,
            color: context.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: AppSizes.v8),
        Container(
          width: double.infinity,
          height: 180,
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(AppSizes.r16),
            border: Border.all(color: context.colorScheme.outline),
          ),
          clipBehavior: Clip.antiAlias,
          child: _imagePath != null && _imagePath!.trim().isNotEmpty
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    VenueImageView(
                      imageUrl: _imagePath!,
                      placeholder: _buildPlaceholder(),
                      errorWidget: _buildErrorWidget(),
                    ),
                    PositionedDirectional(
                      bottom: AppSizes.p8,
                      end: AppSizes.p8,
                      child: GestureDetector(
                        onTap: () => _pick(ImageSourceType.gallery),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSizes.p12,
                            vertical: AppSizes.v4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(AppSizes.r8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 16,
                              ),
                              SizedBox(width: AppSizes.p4),
                              Text(
                                context.l10n.changeImage,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: AppFonts.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : _buildPlaceholder(),
        ),
        SizedBox(height: AppSizes.v8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pick(ImageSourceType.camera),
                icon: const Icon(AppIcons.camera),
                label: Text(context.l10n.takeFromCamera),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.r8),
                  ),
                ),
              ),
            ),
            SizedBox(width: AppSizes.p8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pick(ImageSourceType.gallery),
                icon: const Icon(AppIcons.gallery),
                label: Text(context.l10n.pickFromGallery),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.r8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            AppIcons.gallery,
            size: AppSizes.iconLarge * 1.5,
            color: context.colorScheme.onSurface.withValues(alpha: 0.38),
          ),
          SizedBox(height: AppSizes.v8),
          Text(
            context.l10n.pleaseSelectImage,
            style: TextStyle(
              fontSize: AppFonts.bodySmall,
              color: context.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image_outlined,
            size: AppSizes.iconLarge * 1.5,
            color: context.colorScheme.error,
          ),
          SizedBox(height: AppSizes.v8),
          Text(
            context.l10n.imageLoadError,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFonts.bodySmall,
              color: context.colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }
}

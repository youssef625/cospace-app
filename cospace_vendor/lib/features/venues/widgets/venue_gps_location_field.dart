import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cospace_vendor/core/constants/app_colors.dart';
import 'package:cospace_vendor/core/constants/app_enums.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/services/location_service.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';

/// Field ensuring automatic GPS location capture for the workspace.
/// Manual coordinate typing is strictly prohibited per vendor business rules.
class VenueGpsLocationField extends StatefulWidget {
  const VenueGpsLocationField({
    super.key,
    required this.onLocationCaptured,
    this.initialCoordinates,
  });

  final void Function(double lat, double lng) onLocationCaptured;
  final GpsCoordinates? initialCoordinates;

  @override
  State<VenueGpsLocationField> createState() => _VenueGpsLocationFieldState();
}

class _VenueGpsLocationFieldState extends State<VenueGpsLocationField> {
  LocationStatus _status = LocationStatus.initial;
  GpsCoordinates? _coordinates;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.initialCoordinates != null) {
      _coordinates = widget.initialCoordinates;
      _status = LocationStatus.success;
    }
  }

  Future<void> _captureLocation() async {
    setState(() {
      _status = LocationStatus.fetching;
      _errorMessage = null;
    });

    try {
      final coords = await LocationService.instance.getCurrentLocation();
      if (!mounted) return;

      setState(() {
        _coordinates = coords;
        _status = LocationStatus.success;
      });

      widget.onLocationCaptured(coords.latitude, coords.longitude);
      context.showSnackBar(context.l10n.locationCapturedSuccess);
    } on LocationServiceDisabledException {
      if (!mounted) return;
      setState(() {
        _status = LocationStatus.serviceDisabled;
        _errorMessage = context.l10n.locationError;
      });
      _promptEnableLocation();
    } on LocationPermissionDeniedException {
      if (!mounted) return;
      setState(() {
        _status = LocationStatus.permissionDenied;
        _errorMessage = context.l10n.locationError;
      });
    } on LocationPermissionPermanentlyDeniedException {
      if (!mounted) return;
      setState(() {
        _status = LocationStatus.permissionDenied;
        _errorMessage = context.l10n.locationError;
      });
      _promptOpenSettings();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = LocationStatus.error;
        _errorMessage = context.l10n.locationError;
      });
    }
  }

  Future<void> _openCapturedMaps() async {
    final coords = _coordinates;
    if (coords == null) return;
    final launched = await LocationService.instance
        .openInGoogleMaps(coords.latitude, coords.longitude);
    if (!launched && mounted) {
      context.showSnackBar(context.l10n.unableToOpenMaps, isError: true);
    }
  }

  void _promptEnableLocation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.gpsCoordinates),
        content: Text(context.l10n.locationError),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(kIsWeb ? context.l10n.close : context.l10n.cancel),
          ),
          if (!kIsWeb)
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                LocationService.instance.openLocationSettings();
              },
              child: Text(context.l10n.settings),
            ),
        ],
      ),
    );
  }

  void _promptOpenSettings() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.gpsCoordinates),
        content: Text(context.l10n.locationError),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(kIsWeb ? context.l10n.close : context.l10n.cancel),
          ),
          if (!kIsWeb)
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                LocationService.instance.openAppSettings();
              },
              child: Text(context.l10n.settings),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final successColor =
        isDark ? AppColors.darkSuccess : AppColors.lightSuccess;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              AppIcons.location,
              size: AppSizes.iconMedium,
              color: context.colorScheme.primary,
            ),
            SizedBox(width: AppSizes.p8),
            Text(
              context.l10n.gpsCoordinates,
              style: TextStyle(
                fontSize: AppFonts.bodyMedium,
                fontWeight: AppFonts.semiBold,
                color: context.colorScheme.onSurface,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSizes.v4),
        Text(
          context.l10n.gpsAutoNotice,
          style: TextStyle(
            fontSize: AppFonts.caption,
            color: context.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        SizedBox(height: AppSizes.v8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(AppSizes.p16),
          decoration: BoxDecoration(
            color: _status == LocationStatus.success
                ? successColor.withValues(alpha: 0.08)
                : context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(AppSizes.r12),
            border: Border.all(
              color: _status == LocationStatus.success
                  ? successColor
                  : context.colorScheme.outline,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_coordinates != null) ...[
                Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: successColor,
                      size: 20,
                    ),
                    SizedBox(width: AppSizes.p8),
                    Expanded(
                      child: Text(
                        _coordinates!.formatted,
                        style: TextStyle(
                          fontSize: AppFonts.bodyMedium,
                          fontWeight: AppFonts.semiBold,
                          color: context.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSizes.v8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _openCapturedMaps,
                    icon: const Icon(Icons.map_outlined),
                    label: Text(context.l10n.openInGoogleMaps),
                  ),
                ),
                SizedBox(height: AppSizes.v8),
              ],
              if (_errorMessage != null) ...[
                Row(
                  children: [
                    Icon(
                      AppIcons.error,
                      color: context.colorScheme.error,
                      size: 18,
                    ),
                    SizedBox(width: AppSizes.p8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          fontSize: AppFonts.caption,
                          color: context.colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSizes.v8),
              ],
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: _status == LocationStatus.fetching
                      ? null
                      : _captureLocation,
                  icon: _status == LocationStatus.fetching
                      ? SizedBox(
                          width: AppSizes.iconSmall,
                          height: AppSizes.iconSmall,
                          child: const CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(AppIcons.myLocation),
                  label: Text(
                    _status == LocationStatus.fetching
                        ? context.l10n.fetchingLocation
                        : _coordinates != null
                            ? context.l10n.captureLocation
                            : context.l10n.captureLocation,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

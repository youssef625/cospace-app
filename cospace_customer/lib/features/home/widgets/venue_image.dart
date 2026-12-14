import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cospace_customer/core/constants/app_icons.dart';
import 'package:cospace_customer/core/constants/app_sizes.dart';
import 'package:cospace_customer/core/utils/extensions/context_extensions.dart';

/// Renders a venue photo from a network URL or a Base64 string.
class VenueImage extends StatefulWidget {
  const VenueImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BorderRadiusGeometry? borderRadius;

  @override
  State<VenueImage> createState() => _VenueImageState();
}

class _VenueImageState extends State<VenueImage> {
  Uint8List? _decodedBytes;

  @override
  void initState() {
    super.initState();
    _decodeIfNeeded();
  }

  @override
  void didUpdateWidget(covariant VenueImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _decodeIfNeeded();
    }
  }

  void _decodeIfNeeded() {
    _decodedBytes = null;
    final trimmed = widget.imageUrl.trim();
    if (trimmed.isEmpty) return;

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) return;

    try {
      final payload = trimmed.contains(',') ? trimmed.split(',').last : trimmed;
      _decodedBytes = base64Decode(payload);
    } on FormatException {
      _decodedBytes = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _buildImage(context);
    if (widget.borderRadius == null) return image;
    return ClipRRect(borderRadius: widget.borderRadius!, child: image);
  }

  Widget _buildImage(BuildContext context) {
    final trimmed = widget.imageUrl.trim();
    if (trimmed.isEmpty) return _placeholder(context);

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return Image.network(
        trimmed,
        width: widget.width,
        height: widget.height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(context),
      );
    }

    if (_decodedBytes != null) {
      return Image.memory(
        _decodedBytes!,
        width: widget.width,
        height: widget.height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(context),
      );
    }

    return _placeholder(context);
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      color: context.colorScheme.surfaceContainerHighest,
      child: Icon(
        AppIcons.room,
        size: AppSizes.iconLarge,
        color: context.colorScheme.onSurface.withValues(alpha: 0.38),
      ),
    );
  }
}

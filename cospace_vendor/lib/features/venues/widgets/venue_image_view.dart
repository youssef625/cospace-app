import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';

/// Renders a venue photo from an HTTP URL, Base64 data URI, or legacy local file path.
class VenueImageView extends StatefulWidget {
  const VenueImageView({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  final String imageUrl;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  @override
  State<VenueImageView> createState() => _VenueImageViewState();
}

class _VenueImageViewState extends State<VenueImageView> {
  Uint8List? _decodedBytes;

  @override
  void initState() {
    super.initState();
    _decodeIfNeeded();
  }

  @override
  void didUpdateWidget(covariant VenueImageView oldWidget) {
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

    final isDataUri = lower.startsWith('data:image');
    final looksLikeFilePath =
        trimmed.startsWith('/') || trimmed.contains(':\\');
    if (!isDataUri && looksLikeFilePath) return;

    try {
      final payload = trimmed.contains(',') ? trimmed.split(',').last : trimmed;
      _decodedBytes = base64Decode(payload);
    } on FormatException {
      _decodedBytes = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = widget.imageUrl.trim();
    if (trimmed.isEmpty) {
      return widget.placeholder ?? _defaultPlaceholder(context);
    }

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return Image.network(
        trimmed,
        fit: widget.fit,
        errorBuilder: (_, _, _) =>
            widget.errorWidget ?? _defaultErrorWidget(context),
      );
    }

    if (_decodedBytes != null) {
      return Image.memory(
        _decodedBytes!,
        fit: widget.fit,
        errorBuilder: (_, _, _) =>
            widget.errorWidget ?? _defaultErrorWidget(context),
      );
    }

    if (!kIsWeb && !lower.startsWith('data:image')) {
      return Image.file(
        File(trimmed),
        fit: widget.fit,
        errorBuilder: (_, _, _) =>
            widget.errorWidget ?? _defaultErrorWidget(context),
      );
    }

    return widget.errorWidget ?? _defaultErrorWidget(context);
  }

  Widget _defaultPlaceholder(BuildContext context) {
    return Container(
      color: context.colorScheme.surfaceContainerHighest,
      child: Icon(
        AppIcons.venues,
        size: AppSizes.iconLarge * 1.5,
        color: context.colorScheme.onSurface.withValues(alpha: 0.38),
      ),
    );
  }

  Widget _defaultErrorWidget(BuildContext context) {
    return Container(
      color: context.colorScheme.surfaceContainerHighest,
      child: const Icon(Icons.broken_image),
    );
  }
}

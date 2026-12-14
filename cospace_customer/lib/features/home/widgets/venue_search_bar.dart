import 'package:flutter/material.dart';
import 'package:cospace_customer/core/constants/app_icons.dart';
import 'package:cospace_customer/core/constants/app_sizes.dart';
import 'package:cospace_customer/core/utils/extensions/context_extensions.dart';

/// Search bar for searching venues by name.
class VenueSearchBar extends StatefulWidget {
  const VenueSearchBar({
    super.key,
    required this.onSearch,
    this.query = '',
  });

  final ValueChanged<String> onSearch;
  final String query;

  @override
  State<VenueSearchBar> createState() => _VenueSearchBarState();
}

class _VenueSearchBarState extends State<VenueSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
  }

  @override
  void didUpdateWidget(covariant VenueSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != oldWidget.query && _controller.text != widget.query) {
      // Clear visible field when external state resets searchQuery (e.g. selecting a category).
      _controller.value = TextEditingValue(
        text: widget.query,
        selection: TextSelection.collapsed(offset: widget.query.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    setState(() {});
    widget.onSearch('');
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: (value) {
        setState(() {});
        widget.onSearch(value);
      },
      decoration: InputDecoration(
        hintText: context.l10n.searchByVenueName,
        prefixIcon: const Icon(AppIcons.search),
        suffixIcon: _controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: _clear,
              )
            : null,
        filled: true,
        fillColor: context.colorScheme.surface,
        contentPadding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSizes.p16,
          vertical: AppSizes.v12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.r24),
          borderSide: BorderSide(color: context.colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.r24),
          borderSide: BorderSide(color: context.colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.r24),
          borderSide: BorderSide(color: context.colorScheme.primary),
        ),
      ),
    );
  }
}

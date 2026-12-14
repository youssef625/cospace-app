import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/theme/theme_cubit.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/core/utils/locale_cubit.dart';

/// Common actions (Theme toggle & Language toggle) for app bars across the Vendor App.
class VendorAppBarActions extends StatelessWidget {
  const VendorAppBarActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, mode) {
            final isDark = mode == ThemeMode.dark;
            return IconButton(
              icon: Icon(isDark ? AppIcons.lightMode : AppIcons.darkMode),
              tooltip: isDark ? context.l10n.lightMode : context.l10n.darkMode,
              onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            );
          },
        ),
        BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) {
            final isArabic = locale.languageCode == 'ar';
            return TextButton(
              onPressed: () => context.read<LocaleCubit>().toggleLocale(),
              child: Text(
                isArabic ? 'EN' : 'عربي',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            );
          },
        ),
      ],
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/theme/app_theme.dart';
import 'package:cospace_vendor/core/theme/theme_cubit.dart';
import 'package:cospace_vendor/core/utils/locale_cubit.dart';
import 'package:cospace_vendor/features/bookings/view_model/bookings_cubit.dart';
import 'package:cospace_vendor/features/categories/view_model/categories_cubit.dart';
import 'package:cospace_vendor/features/main/vendor_main_screen.dart';
import 'package:cospace_vendor/features/notifications/view_model/notifications_cubit.dart';
import 'package:cospace_vendor/features/venues/view_model/venues_cubit.dart';
import 'package:cospace_vendor/l10n/app_localizations.dart';

/// Root widget of the Co-Working Space Vendor App.
class CoSpaceVendorApp extends StatelessWidget {
  const CoSpaceVendorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => LocaleCubit()),
        BlocProvider(create: (_) => CategoriesCubit()..listenToCategories()),
        BlocProvider(create: (_) => VenuesCubit()..listenToVenues()),
        BlocProvider(create: (_) => BookingsCubit()..listenToBookings()),
        BlocProvider(
          create: (_) => NotificationsCubit()..listenToNotifications(),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(
          AppSizes.designWidth,
          AppSizes.designHeight,
        ),
        minTextAdapt: true,
        splitScreenMode: true,
        enableScaleWH: () => !kIsWeb,
        enableScaleText: () => !kIsWeb,
        builder: (context, child) {
          return BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              return BlocBuilder<LocaleCubit, Locale>(
                builder: (context, locale) {
                  return MaterialApp(
                    debugShowCheckedModeBanner: false,
                    title: 'CoSpace Vendor',

                    // ── Theme ──
                    theme: AppTheme.lightTheme,
                    darkTheme: AppTheme.darkTheme,
                    themeMode: themeMode,

                    // ── Localization ──
                    locale: locale,
                    supportedLocales: AppLocalizations.supportedLocales,
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,

                    // ── Lock text scaling ──
                    builder: (context, child) {
                      return MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                          textScaler: TextScaler.noScaling,
                        ),
                        child: child!,
                      );
                    },

                    // ── Vendor App has NO authentication: direct entry ──
                    home: const VendorMainScreen(),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

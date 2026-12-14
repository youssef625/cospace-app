import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/services/notification_service.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/bookings/view/bookings_dashboard_screen.dart';
import 'package:cospace_vendor/features/categories/view/categories_screen.dart';
import 'package:cospace_vendor/features/notifications/view/notifications_screen.dart';
import 'package:cospace_vendor/features/notifications/view_model/notifications_cubit.dart';
import 'package:cospace_vendor/features/notifications/view_model/notifications_state.dart';
import 'package:cospace_vendor/features/venues/view/venues_list_screen.dart';

/// Main navigation shell hosting the 4 core tabs of the Vendor App.
/// Since authentication is not required for vendors, this is the root screen.
class VendorMainScreen extends StatefulWidget {
  const VendorMainScreen({super.key});

  @override
  State<VendorMainScreen> createState() => _VendorMainScreenState();
}

class _VendorMainScreenState extends State<VendorMainScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService.instance.requestPermission();
    });
  }

  static const List<Widget> _tabs = [
    VenuesListScreen(),
    CategoriesScreen(),
    BookingsDashboardScreen(),
    NotificationsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocListener<NotificationsCubit, NotificationsState>(
      listenWhen: (previous, current) =>
          kIsWeb &&
          current is NotificationsLoaded &&
          current.latestIncoming != null &&
          (previous is! NotificationsLoaded ||
              current.incomingAlertId != previous.incomingAlertId),
      listener: (context, state) {
        if (state is! NotificationsLoaded || state.latestIncoming == null) {
          return;
        }
        final item = state.latestIncoming!;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        AppIcons.notifications,
                        size: AppSizes.iconSmall,
                        color: context.colorScheme.onInverseSurface,
                      ),
                      SizedBox(width: AppSizes.p8),
                      Expanded(
                        child: Text(
                          item.localizedTitle(context.l10n),
                          style: TextStyle(
                            fontSize: AppFonts.bodyMedium,
                            fontWeight: AppFonts.bold,
                            color: context.colorScheme.onInverseSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSizes.v4),
                  Text(
                    item.localizedMessage(context.l10n),
                    style: TextStyle(
                      fontSize: AppFonts.bodySmall,
                      color: context.colorScheme.onInverseSurface,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              action: SnackBarAction(
                label: context.l10n.notificationsTab,
                onPressed: () {
                  if (mounted) {
                    setState(() => _currentIndex = 3);
                  }
                },
              ),
            ),
          );
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _tabs,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(AppIcons.venues),
              label: context.l10n.venuesTab,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.categories),
              label: context.l10n.categoriesTab,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.bookings),
              label: context.l10n.bookingsTab,
            ),
            NavigationDestination(
              icon: BlocBuilder<NotificationsCubit, NotificationsState>(
                builder: (context, state) {
                  final unread =
                      state is NotificationsLoaded ? state.unreadCount : 0;
                  if (unread > 0) {
                    return Badge(
                      label: Text('$unread'),
                      child: const Icon(AppIcons.notifications),
                    );
                  }
                  return const Icon(AppIcons.notifications);
                },
              ),
              label: context.l10n.notificationsTab,
            ),
          ],
        ),
      ),
    );
  }
}

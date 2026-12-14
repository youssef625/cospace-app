import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/notifications/view_model/notifications_cubit.dart';
import 'package:cospace_vendor/features/notifications/view_model/notifications_state.dart';
import 'package:cospace_vendor/features/notifications/widgets/notification_card.dart';
import 'package:cospace_vendor/shared/vendor_app_bar_actions.dart';
import 'package:cospace_vendor/shared/app_shimmer.dart';
import 'package:cospace_vendor/shared/empty_error_states.dart';

/// Screen displaying the real-time stream of incoming booking alerts.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.notificationsTab,
          style: TextStyle(
            fontSize: AppFonts.heading2,
            fontWeight: AppFonts.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notification_add_outlined),
            tooltip: context.l10n.sendTestNotification,
            onPressed: () async {
              await context.read<NotificationsCubit>().sendTestNotification();
              if (context.mounted) {
                context.showSnackBar(context.l10n.testNotificationSent);
              }
            },
          ),
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              if (state is NotificationsLoaded && state.unreadCount > 0) {
                return TextButton(
                  onPressed: () =>
                      context.read<NotificationsCubit>().markAllAsRead(),
                  child: Text(context.l10n.markAllAsRead),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const VendorAppBarActions(),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          if (state is NotificationsLoading) {
            return _buildShimmerList();
          }

          if (state is NotificationsError) {
            return ErrorStateWidget(
              message: state.message,
              onRetry: () =>
                  context.read<NotificationsCubit>().listenToNotifications(),
            );
          }

          if (state is NotificationsLoaded) {
            if (state.notifications.isEmpty) {
              return EmptyStateWidget(
                message: context.l10n.noNotificationsYet,
                icon: AppIcons.notifications,
                actionText: context.l10n.sendTestNotification,
                onAction: () async {
                  await context.read<NotificationsCubit>().sendTestNotification();
                  if (context.mounted) {
                    context.showSnackBar(context.l10n.testNotificationSent);
                  }
                },
              );
            }

            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<NotificationsCubit>().listenToNotifications(),
              child: ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSizes.p16,
                  vertical: AppSizes.v16,
                ),
                itemCount: state.notifications.length,
                itemBuilder: (context, index) {
                  final item = state.notifications[index];
                  return NotificationCard(
                    notification: item,
                    onTap: () {
                      if (!item.isRead) {
                        context.read<NotificationsCubit>().markAsRead(item.id);
                      }
                    },
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.v16,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => Padding(
        padding: EdgeInsets.only(bottom: AppSizes.v8),
        child: AppShimmer(
          width: double.infinity,
          height: 80,
          borderRadius: AppSizes.r12,
        ),
      ),
    );
  }
}

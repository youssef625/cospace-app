import 'package:flutter/material.dart';
import 'package:cospace_vendor/core/constants/app_fonts.dart';
import 'package:cospace_vendor/core/constants/app_icons.dart';
import 'package:cospace_vendor/core/constants/app_sizes.dart';
import 'package:cospace_vendor/core/utils/extensions/context_extensions.dart';
import 'package:cospace_vendor/features/notifications/model/vendor_notification_model.dart';

/// Card presenting a real-time booking notification.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final VendorNotificationModel notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color themeColor = context.colorScheme.primary;
    Color onThemeColor = context.colorScheme.onPrimary;
    IconData iconData = AppIcons.bookings;

    if (notification.isCancellation) {
      themeColor = context.colorScheme.error;
      onThemeColor = context.colorScheme.onError;
      iconData = Icons.cancel_outlined;
    } else if (notification.isRescheduled) {
      themeColor = isDark ? Colors.orange.shade300 : Colors.orange.shade800;
      onThemeColor = isDark ? Colors.black : Colors.white;
      iconData = Icons.edit_calendar_outlined;
    } else if (notification.isSeatsUpdated) {
      themeColor = isDark ? Colors.teal.shade300 : Colors.teal.shade700;
      onThemeColor = isDark ? Colors.black : Colors.white;
      iconData = Icons.people_alt_outlined;
    }

    return Container(
      margin: EdgeInsetsDirectional.only(bottom: AppSizes.v8),
      decoration: BoxDecoration(
        color: isUnread
            ? themeColor.withValues(alpha: 0.08)
            : context.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.r12),
        border: Border.all(
          color: isUnread
              ? themeColor.withValues(alpha: 0.3)
              : context.colorScheme.outline,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSizes.p16,
          vertical: AppSizes.v8,
        ),
        leading: CircleAvatar(
          backgroundColor: isUnread
              ? themeColor
              : context.colorScheme.surfaceContainerHighest,
          child: Icon(
            iconData,
            color: isUnread
                ? onThemeColor
                : context.colorScheme.onSurface.withValues(alpha: 0.6),
            size: AppSizes.iconMedium,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                notification.localizedTitle(context.l10n),
                style: TextStyle(
                  fontSize: AppFonts.bodyMedium,
                  fontWeight: isUnread ? AppFonts.bold : AppFonts.medium,
                  color: notification.isCancellation
                      ? context.colorScheme.error
                      : context.colorScheme.onSurface,
                ),
              ),
            ),
            if (isUnread)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: themeColor,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: AppSizes.v4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.localizedMessage(context.l10n),
                style: TextStyle(
                  fontSize: AppFonts.bodySmall,
                  color: context.colorScheme.onSurface.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

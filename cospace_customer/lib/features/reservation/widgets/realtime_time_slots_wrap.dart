import 'package:flutter/material.dart';
import 'package:cospace_customer/core/constants/app_constants.dart';
import 'package:cospace_customer/core/constants/app_fonts.dart';
import 'package:cospace_customer/core/utils/extensions/context_extensions.dart';
import 'package:cospace_customer/features/reservation/view_model/reservation_state.dart';

/// Fixed daily slots. Slots already booked or in the past are disabled.
class RealtimeTimeSlotsWrap extends StatelessWidget {
  const RealtimeTimeSlotsWrap({
    super.key,
    required this.state,
    required this.onSlotSelected,
  });

  final ReservationSlotsLoaded? state;
  final ValueChanged<String> onSlotSelected;

  @override
  Widget build(BuildContext context) {
    final roomNumber = state?.selectedRoomNumber;
    if (roomNumber == null) {
      return Text(
        context.l10n.selectRoom,
        style: TextStyle(
          fontSize: AppFonts.bodySmall,
          color: context.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: AppConstants.dailyFixedTimeSlots.map((slot) {
        final isBooked = state?.isSlotBooked(roomNumber, slot) ?? false;
        final isPast = state?.isSlotPast(slot) ?? false;
        final isDisabled = isBooked || isPast;
        final isSelected = state?.selectedTimeSlot == slot && !isDisabled;

        final background = isSelected
            ? context.colorScheme.primary
            : isDisabled
                ? context.colorScheme.surfaceContainerHighest
                : context.colorScheme.surface;
        final foreground = isSelected
            ? context.colorScheme.onPrimary
            : isDisabled
                ? context.colorScheme.onSurface.withValues(alpha: 0.38)
                : context.colorScheme.onSurface;

        return Material(
          color: background,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: !isDisabled ? () => onSlotSelected(slot) : null,
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? context.colorScheme.primary
                      : context.colorScheme.outline,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isDisabled) ...[
                    Icon(
                      isBooked ? Icons.lock_outline : Icons.schedule,
                      size: 14,
                      color: foreground,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    slot,
                    style: TextStyle(
                      fontSize: AppFonts.bodyMedium,
                      fontWeight: isSelected ? AppFonts.bold : AppFonts.medium,
                      color: foreground,
                      decoration:
                          isDisabled ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

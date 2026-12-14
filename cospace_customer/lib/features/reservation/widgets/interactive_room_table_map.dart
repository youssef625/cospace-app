import 'package:flutter/material.dart';
import 'package:cospace_customer/core/constants/app_fonts.dart';
import 'package:cospace_customer/core/constants/app_sizes.dart';
import 'package:cospace_customer/core/utils/extensions/context_extensions.dart';

/// Compact floor-plan room map (Figure 3). Each tile shows a table with 6 chairs
/// and indicates when a room is fully booked for the selected date.
class InteractiveRoomTableMap extends StatelessWidget {
  const InteractiveRoomTableMap({
    super.key,
    required this.roomsCount,
    required this.selectedRoomNumber,
    required this.onRoomSelected,
    this.isRoomBooked,
  });

  final int roomsCount;
  final int? selectedRoomNumber;
  final ValueChanged<int> onRoomSelected;
  final bool Function(int roomNumber)? isRoomBooked;

  @override
  Widget build(BuildContext context) {
    final count = roomsCount < 1 ? 1 : roomsCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            _LegendDot(
              color: context.colorScheme.primary,
              label: context.l10n.selected,
            ),
            _LegendDot(
              color: context.colorScheme.outline,
              label: context.l10n.available,
            ),
            _LegendDot(
              color: context.colorScheme.error,
              label: context.l10n.booked,
            ),
          ],
        ),
        SizedBox(height: AppSizes.v12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List.generate(count, (index) {
            final roomNumber = index + 1;
            final isSelected = selectedRoomNumber == roomNumber;
            final isFullyBooked = isRoomBooked?.call(roomNumber) ?? false;

            return _RoomTableTile(
              roomNumber: roomNumber,
              isSelected: isSelected,
              isFullyBooked: isFullyBooked,
              onTap: () => onRoomSelected(roomNumber),
            );
          }),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: AppFonts.caption,
            color: context.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

class _RoomTableTile extends StatelessWidget {
  const _RoomTableTile({
    required this.roomNumber,
    required this.isSelected,
    required this.isFullyBooked,
    required this.onTap,
  });

  final int roomNumber;
  final bool isSelected;
  final bool isFullyBooked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    final errorColor = context.colorScheme.error;

    final borderColor = isSelected
        ? primary
        : isFullyBooked
            ? errorColor.withValues(alpha: 0.45)
            : context.colorScheme.outline;
    final cardBg = isSelected
        ? primary.withValues(alpha: 0.08)
        : context.colorScheme.surface;
    final tableColor = isSelected
        ? primary
        : isFullyBooked
            ? errorColor.withValues(alpha: 0.14)
            : context.colorScheme.surfaceContainerHighest;
    final chairColor = isSelected
        ? primary
        : isFullyBooked
            ? errorColor.withValues(alpha: 0.45)
            : context.colorScheme.outline;

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(AppSizes.r12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r12),
        child: Container(
          width: 140,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.r12),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 1.8 : 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ChairRow(color: chairColor),
              const SizedBox(height: 4),
              Container(
                width: 68,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tableColor,
                  borderRadius: BorderRadius.circular(AppSizes.r8),
                  border: Border.all(
                    color: isSelected
                        ? primary
                        : isFullyBooked
                            ? errorColor.withValues(alpha: 0.5)
                            : context.colorScheme.outline,
                  ),
                ),
                child: Text(
                  '$roomNumber',
                  style: TextStyle(
                    fontSize: AppFonts.bodyMedium,
                    fontWeight: AppFonts.bold,
                    color: isSelected
                        ? context.colorScheme.onPrimary
                        : isFullyBooked
                            ? errorColor
                            : context.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              _ChairRow(color: chairColor),
              const SizedBox(height: 8),
              Text(
                context.l10n.roomLabel(roomNumber),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFonts.caption,
                  fontWeight: isSelected ? AppFonts.bold : AppFonts.semiBold,
                  color: context.colorScheme.onSurface,
                ),
              ),
              if (isFullyBooked) ...[
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: errorColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    context.l10n.booked,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: AppFonts.semiBold,
                      color: errorColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ChairRow extends StatelessWidget {
  const _ChairRow({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Chair(color: color),
        const SizedBox(width: 6),
        _Chair(color: color),
        const SizedBox(width: 6),
        _Chair(color: color),
      ],
    );
  }
}

class _Chair extends StatelessWidget {
  const _Chair({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

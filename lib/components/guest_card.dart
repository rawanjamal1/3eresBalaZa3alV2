import 'package:flutter/material.dart';
import '../models/guest.dart';
import '../theme/colors.dart';
import '../theme/styles.dart';

class GuestCard extends StatelessWidget {
  final Guest guest;
  final VoidCallback? onEdit;
  final VoidCallback? onMove;
  final VoidCallback? onDelete;
  final VoidCallback? onOpenTable;

  const GuestCard({
    super.key,
    required this.guest,
    required this.onEdit,
    required this.onMove,
    required this.onDelete,
  }) : onOpenTable = null;

  const GuestCard.directory({
    super.key,
    required this.guest,
    required this.onOpenTable,
  }) : onEdit = null,
       onMove = null,
       onDelete = null;

  bool get isDirectory => onOpenTable != null;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isDirectory ? AppColors.surface : AppColors.background,

      shape: isDirectory
          ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
          : null,

      child: ListTile(
        onTap: onEdit,

        leading: Icon(
          isDirectory ? Icons.person_outline : Icons.person,
          color: AppColors.turquoise,
        ),

        title: Text(guest.name, style: AppTextStyles.body),

        subtitle: isDirectory
            ? Text(
                guest.group.isEmpty
                    ? 'طاولة رقم ${guest.tableNumber}'
                    : 'طاولة رقم ${guest.tableNumber} • ${guest.group}',
                style: AppTextStyles.goldText,
              )
            : null,

        trailing: isDirectory
            ? IconButton(
                onPressed: onOpenTable,
                tooltip: 'دلّني عالمطرح',
                icon: const Icon(
                  Icons.event_seat_outlined,
                  color: AppColors.gold,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: onEdit,
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: AppColors.gold,
                    ),
                    tooltip: 'تعديل المعزوم',
                  ),
                  IconButton(
                    onPressed: onMove,
                    icon: const Icon(Icons.swap_horiz, color: AppColors.gold),
                    tooltip: 'نقل المعزوم',
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.danger,
                    ),
                    tooltip: 'حذف المعزوم',
                  ),
                ],
              ),
      ),
    );
  }
}

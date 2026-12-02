import 'package:flutter/material.dart';
import '../models/guest.dart';
import '../theme/colors.dart';
import '../theme/styles.dart';

class GuestCard extends StatelessWidget {
  final Guest guest;
  final VoidCallback onEdit;
  final VoidCallback onMove;
  final VoidCallback onDelete;

  const GuestCard({
    super.key,
    required this.guest,
    required this.onEdit,
    required this.onMove,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.background,
      child: ListTile(
        onTap: onEdit,
        leading: const Icon(Icons.person, color: AppColors.turquoise),
        title: Text(guest.name, style: AppTextStyles.body),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, color: AppColors.gold),
              tooltip: 'تعديل المعزوم',
            ),
            IconButton(
              onPressed: onMove,
              icon: const Icon(Icons.swap_horiz, color: AppColors.gold),
              tooltip: 'نقل المعزوم',
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, color: AppColors.danger),
              tooltip: 'حذف المعزوم',
            ),
          ],
        ),
      ),
    );
  }
}

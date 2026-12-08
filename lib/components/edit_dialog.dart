import 'package:flutter/material.dart';
import '../models/guest.dart';
import '../theme/styles.dart';
import 'input.dart';
import 'button.dart';
import 'toast.dart';

class EditData {
  final String firstName;
  final String lastName;
  final String group;

  const EditData({
    required this.firstName,
    required this.lastName,
    required this.group,
  });
}

class EditDialog extends StatefulWidget {
  final Guest guest;

  const EditDialog({super.key, required this.guest});

  @override
  State<EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<EditDialog> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController firstController;
  late final TextEditingController lastController;
  late final TextEditingController groupController;

  @override
  void initState() {
    super.initState();

    firstController = TextEditingController(text: widget.guest.firstName);

    lastController = TextEditingController(text: widget.guest.lastName);

    groupController = TextEditingController(text: widget.guest.group);
  }

  @override
  void dispose() {
    firstController.dispose();
    lastController.dispose();
    groupController.dispose();

    super.dispose();
  }

  void save() {
    if (!formKey.currentState!.validate()) {
      AppToast.warning(context, 'الاسم والشهرة إجباريين!');
      return;
    }

    Navigator.pop(
      context,
      EditData(
        firstName: firstController.text.trim(),
        lastName: lastController.text.trim(),
        group: groupController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: colors.surface,

      title: Text(
        'بدنا نعدّل شي؟',
        textAlign: TextAlign.center,
        style: AppTextStyles.goldText.copyWith(color: colors.primary),
      ),

      content: Directionality(
        textDirection: TextDirection.rtl,

        child: Form(
          key: formKey,

          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomInput(
                  label: 'الاسم الأول',
                  controller: firstController,
                  requiredField: true,
                ),

                const SizedBox(height: 12),

                CustomInput(
                  label: 'الشهرة',
                  controller: lastController,
                  requiredField: true,
                ),

                const SizedBox(height: 12),

                CustomInput(
                  label: 'المجموعة (اختياري)',
                  controller: groupController,
                  textInputAction: TextInputAction.done,
                ),
              ],
            ),
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'إلغاء',
            style: AppTextStyles.goldText.copyWith(color: colors.primary),
          ),
        ),

        CustomButton(label: 'احفظ التعديل', onPressed: save),
      ],
    );
  }
}

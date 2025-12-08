import 'package:flutter/material.dart';

import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../../../core/ui/forms/custom_text_form_field.dart';

class BasicInfoSection extends StatelessWidget {
  const BasicInfoSection({
    super.key,
    required this.theme,
    required this.nameController,
    required this.birthDateController,
    required this.selectedGender,
    required this.onBirthDateTap,
    required this.onGenderSelected,
  });

  final AppTheme theme;
  final TextEditingController nameController;
  final TextEditingController birthDateController;
  final String selectedGender;
  final VoidCallback onBirthDateTap;
  final Function(String) onGenderSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(theme.spacing.large),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: theme.shape.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '닉네임',
                style: theme.typo.body1.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.color.textPrimary,
                ),
              ),
              SizedBox(height: theme.spacing.medium),
              CustomTextFormField(
                controller: nameController,
                hintText: '예: 아들',
                maxLength: 5,
                prefixIcon: Icon(
                  Icons.person,
                  color: theme.color.textSecondary,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.all(theme.spacing.large),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: theme.shape.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '생년월일',
                style: theme.typo.body1.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.color.textPrimary,
                ),
              ),
              SizedBox(height: theme.spacing.medium),
              GestureDetector(
                onTap: onBirthDateTap,
                child: AbsorbPointer(
                  child: CustomTextFormField(
                    controller: birthDateController,
                    hintText: '탭해서 선택하기',
                    readOnly: true,
                    prefixIcon: Icon(
                      Icons.calendar_today,
                      color: theme.color.textSecondary,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../../../core/ui/forms/custom_text_form_field.dart';
import '../../../../../gen/assets.gen.dart';

/// 기본 정보 입력 섹션 위젯
class BasicInfoWidget extends StatelessWidget {
  const BasicInfoWidget({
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
        _buildNameSection(),
        _buildBirthDateSection(),
        _buildGenderSection(),
      ],
    );
  }

  Widget _buildNameSection() {
    return _buildSectionContainer(
      title: '이름',
      child: CustomTextFormField(
        controller: nameController,
        hintText: '예: 한준이',
        prefixIcon: Icon(
          Icons.person,
          color: theme.color.textSecondary,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildBirthDateSection() {
    return _buildSectionContainer(
      title: '생년월일',
      child: GestureDetector(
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
    );
  }

  Widget _buildGenderSection() {
    return _buildSectionContainer(
      title: '성별',
      child: GenderRadioButtons(
        theme: theme,
        selectedGender: selectedGender,
        onGenderSelected: onGenderSelected,
      ),
    );
  }

  Widget _buildSectionContainer({
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: EdgeInsets.all(theme.spacing.large),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: theme.shape.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.typo.body1.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
          SizedBox(height: theme.spacing.medium),
          child,
        ],
      ),
    );
  }
}

/// 성별 라디오 버튼 위젯
class GenderRadioButtons extends StatelessWidget {
  const GenderRadioButtons({
    super.key,
    required this.theme,
    required this.selectedGender,
    required this.onGenderSelected,
  });

  final AppTheme theme;
  final String selectedGender;
  final Function(String) onGenderSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // 남 라디오 버튼
        InkWell(
          onTap: () => onGenderSelected('male'),
          borderRadius: theme.shape.md,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Radio<String>(
                value: 'male',
                groupValue: selectedGender.isEmpty ? null : selectedGender,
                onChanged: (value) {
                  if (value != null) onGenderSelected(value);
                },
                activeColor: theme.color.textPrimary,
                fillColor: WidgetStateProperty.all(theme.color.textPrimary),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              Assets.images.states.smile.image(
                width: 24,
                height: 24,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.boy,
                    size: 24,
                    color: theme.color.textSecondary,
                  );
                },
              ),
              SizedBox(width: theme.spacing.small),
              Text(
                '남자',
                style: theme.typo.body1.copyWith(
                  color: theme.color.textPrimary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: theme.spacing.large),
        // 여 라디오 버튼
        InkWell(
          onTap: () => onGenderSelected('female'),
          borderRadius: theme.shape.md,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Radio<String>(
                value: 'female',
                fillColor: WidgetStateProperty.all(theme.color.textPrimary),
                groupValue: selectedGender.isEmpty ? null : selectedGender,
                onChanged: (value) {
                  if (value != null) onGenderSelected(value);
                },
                activeColor: theme.color.textPrimary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              Assets.images.states.smileGirl.image(
                width: 24,
                height: 24,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.girl,
                    size: 24,
                    color: theme.color.textSecondary,
                  );
                },
              ),
              SizedBox(width: theme.spacing.small),
              Text(
                '여자',
                style: theme.typo.body1.copyWith(
                  color: theme.color.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../utils/avatar_utils.dart';

/// 아바타 선택 섹션 위젯
class AvatarSelectionWidget extends StatelessWidget {
  const AvatarSelectionWidget({
    super.key,
    required this.theme,
    required this.selectedGender,
    required this.selectedAvatar,
    required this.availableAvatars,
    required this.avatarBaseOptions,
    required this.onAvatarSelected,
  });

  final AppTheme theme;
  final String selectedGender;
  final String selectedAvatar;
  final List<String> availableAvatars;
  final Map<String, List<String>> avatarBaseOptions;
  final Function(String) onAvatarSelected;

  @override
  Widget build(BuildContext context) {
    if (selectedGender.isEmpty) return const SizedBox.shrink();

    final currentGenderAvatars = avatarBaseOptions[selectedGender]!;

    return Container(
      padding: EdgeInsets.all(theme.spacing.large),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: theme.shape.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle(),
          SizedBox(height: theme.spacing.medium),
          _buildAvatarGrid(currentGenderAvatars),
          _buildWarningMessage(currentGenderAvatars),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      '아바타',
      style: theme.typo.body1.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.color.textPrimary,
      ),
    );
  }

  Widget _buildAvatarGrid(List<String> avatars) {
    return Wrap(
      spacing: theme.spacing.small,
      runSpacing: theme.spacing.small,
      children: avatars.map((avatar) => _buildAvatarItem(avatar)).toList(),
    );
  }

  Widget _buildAvatarItem(String avatar) {
    final isSelected = avatar == selectedAvatar;
    final isAvailable = availableAvatars.contains(avatar);
    final canSelect = isAvailable || isSelected;

    return GestureDetector(
      onTap: canSelect ? () => onAvatarSelected(avatar) : null,
      child: Container(
        width: 50,
        height: 50,
        decoration: _buildAvatarDecoration(isSelected, canSelect),
        child: ClipOval(
          child: Stack(
            children: [
              _buildAvatarImage(avatar, canSelect),
              if (!canSelect) _buildLockedOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildAvatarDecoration(bool isSelected, bool canSelect) {
    return BoxDecoration(
      color: isSelected
          ? theme.color.textPrimary.withValues(alpha: 0.1)
          : canSelect
              ? theme.color.hintBackground
              : theme.color.hintBackground.withValues(alpha: 0.3),
      shape: BoxShape.circle,
      border: isSelected
          ? Border.all(color: theme.color.textPrimary, width: 2)
          : canSelect
              ? Border.all(
                  color: theme.color.textPrimary.withValues(alpha: 0.3),
                  width: 1,
                )
              : null,
    );
  }

  Widget _buildAvatarImage(String avatar, bool canSelect) {
    return Image.asset(
      AvatarUtils.getDefaultAvatar(avatar),
      fit: BoxFit.cover,
      width: 50,
      height: 50,
      color: canSelect ? null : Colors.grey,
      colorBlendMode: canSelect ? null : BlendMode.saturation,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: theme.color.hintBackground,
          child: const Icon(Icons.person),
        );
      },
    );
  }

  Widget _buildLockedOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.5),
        child: Icon(
          Icons.lock,
          color: Colors.white,
          size: 12,
        ),
      ),
    );
  }

  Widget _buildWarningMessage(List<String> currentGenderAvatars) {
    if (availableAvatars.isEmpty &&
        !currentGenderAvatars.contains(selectedAvatar)) {
      return Padding(
        padding: EdgeInsets.only(top: theme.spacing.small),
        child: Text(
          '다른 자녀들이 모든 아바타를 사용 중입니다',
          style: theme.typo.body2.copyWith(color: Colors.orange),
          textAlign: TextAlign.center,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

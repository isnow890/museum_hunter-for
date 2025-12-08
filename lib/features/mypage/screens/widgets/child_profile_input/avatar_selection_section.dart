import 'package:flutter/material.dart';

import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../utils/avatar_utils.dart';

class AvatarSelectionSection extends StatelessWidget {
  const AvatarSelectionSection({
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
    // 모든 아바타를 하나의 리스트로 통합
    final allAvatars = [
      ...avatarBaseOptions['female']!,
      ...avatarBaseOptions['male']!,
    ];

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
            '아바타',
            style: theme.typo.body1.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
          SizedBox(height: theme.spacing.medium),
          // 모든 아바타를 wrap으로 나열
          Wrap(
            spacing: theme.spacing.small,
            runSpacing: theme.spacing.small,
            children: allAvatars.map((avatar) {
              return _buildAvatarItem(avatar);
            }).toList(),
          ),
          if (availableAvatars.isEmpty && selectedAvatar.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: theme.spacing.small),
              child: Text(
                '다른 자녀들이 모든 아바타를 사용 중입니다',
                style: theme.typo.body2.copyWith(color: Colors.orange),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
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
        decoration: BoxDecoration(
          color: isSelected
              ? theme.color.primary.withValues(alpha: 0.2)
              : canSelect
                  ? theme.color.hintBackground
                  : theme.color.hintBackground.withValues(alpha: 0.3),
          shape: BoxShape.circle,
          border: isSelected
              ? Border.all(color: theme.color.primary, width: 2.5)
              : canSelect
                  ? Border.all(
                      color: theme.color.textPrimary.withValues(
                        alpha: 0.3,
                      ),
                      width: 1,
                    )
                  : null,
        ),
        child: ClipOval(
          child: Stack(
            children: [
              Image.asset(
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
              ),
              if (!canSelect)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.5),
                    child: Icon(
                      Icons.lock,
                      color: Colors.white,
                      size: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

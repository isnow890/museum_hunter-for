import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../../auth/models/auth.dart';

class ProfileSection extends ConsumerWidget {
  final User? userData;

  const ProfileSection({required this.userData, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Row(
      children: [
        _buildProfileImage(context, theme),
        SizedBox(width: theme.spacing.large),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (() {
                  final email = userData?.email ?? '';
                  final isReview = email.toLowerCase() == 'testme@hotmail.com';
                  final nickname = userData?.nickname;
                  if (isReview) return '심사용 계정';
                  return (nickname == null || nickname.isEmpty)
                      ? '사용자'
                      : nickname;
                })(),
                style: theme.typo.headline5.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: theme.spacing.extraSmall),
              Text(
                userData?.email ?? '',
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileImage(BuildContext context, AppTheme theme) {
    return GestureDetector(
      onTap: () {
        // if (userData?.imageUrl != null && userData!.imageUrl.isNotEmpty) {
        //   _openProfileImageViewer(context, userData.imageUrl);
        // }
      },
      child: userData?.imageUrl != null && userData!.imageUrl.isNotEmpty
          ? CircleAvatar(
              // radius: 32,
              backgroundColor: theme.color.accentLightGray,
              backgroundImage: null,
              child: CustomCachedNetworkImageWidget(
                imageUrl: userData!.imageUrl,
                width: 64,
                height: 64,
              ),
            )
          : CircleAvatar(
              // radius: 32,
              backgroundColor: theme.color.disabledBackground,
              child: Icon(
                Icons.person,
                size: 36,
                color: theme.color.textTertiary,
              ),
            ),
    );
  }
}

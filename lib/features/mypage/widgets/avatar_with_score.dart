import 'package:flutter/material.dart';
import '../utils/avatar_utils.dart';

/// 점수에 따라 표정이 변하는 아바타 위젯
class AvatarWithScore extends StatelessWidget {
  const AvatarWithScore({
    super.key,
    required this.avatarBaseId,
    this.score,
    this.size = 36,
  });

  /// 아바타 베이스 ID (예: 'm1')
  final String avatarBaseId;
  
  /// 추천 점수 (0~100, null인 경우 기본 표정)
  final double? score;
  
  /// 아바타 크기
  final double size;

  @override
  Widget build(BuildContext context) {
    if (avatarBaseId.isEmpty) {
      return _buildFallbackIcon();
    }

    // 점수에 따른 아바타 이미지 경로 결정
    final String avatarPath = score != null 
        ? AvatarUtils.getAvatarByScore(avatarBaseId, score!)
        : AvatarUtils.getDefaultAvatar(avatarBaseId);

    if (avatarPath.isEmpty) {
      return _buildFallbackIcon();
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.withValues(alpha: 0.1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: Image.asset(
          avatarPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildFallbackIcon();
          },
        ),
      ),
    );
  }

  /// 이미지 로드 실패 시 대체 아이콘
  Widget _buildFallbackIcon() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.withValues(alpha: 0.1),
      ),
      child: Icon(
        Icons.person,
        size: size * 0.6,
        color: Colors.grey,
      ),
    );
  }
}
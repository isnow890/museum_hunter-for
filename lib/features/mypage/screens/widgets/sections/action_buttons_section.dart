import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/ui/buttons/common/button.dart';

class AuthActionButtonsSection extends ConsumerWidget {
  final VoidCallback onLogout;
  final VoidCallback onDeleteUser;

  const AuthActionButtonsSection({
    required this.onLogout,
    required this.onDeleteUser,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Button(
            onPressed: onLogout,
            text: '로그아웃',
            width: double.infinity,
            type: ButtonType.flat,
          ),
          const SizedBox(height: 12.0),
          Button(onPressed: onDeleteUser, text: '회원탈퇴', width: double.infinity),
        ],
      ),
    );
  }
}

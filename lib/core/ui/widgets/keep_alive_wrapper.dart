import 'package:flutter/material.dart';

/// 탭 내용을 캐시하여 재빌드 방지 (KeepAlive)
/// TabBarView에서 탭 전환 시 상태를 유지하기 위해 사용
class KeepAliveWrapper extends StatefulWidget {
  final Widget child;

  const KeepAliveWrapper({super.key, required this.child});

  @override
  State<KeepAliveWrapper> createState() => _KeepAliveWrapperState();
}

class _KeepAliveWrapperState extends State<KeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // KeepAlive를 위해 반드시 호출
    return widget.child;
  }
}

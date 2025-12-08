import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'encouragements_list_provider.g.dart';

@riverpod
List<String> encouragementsList(Ref ref) {
  return [
    '오늘도 아이와 특별한 추억을 만들어보세요',
    '박물관에서 아이의 호기심을 키워주세요',
    '아이와의 문화 체험은 평생의 자산이 됩니다',
    '오늘은 어떤 박물관을 탐험해볼까요?',
    '하루 한 번, 아이의 세계를 넓혀주세요',
    '문화 체험은 아이의 창의력을 자극합니다',
    '아이와 함께하는 시간이 가장 소중합니다',
    '박물관은 살아있는 교과서입니다',
    '아이의 눈으로 세상을 바라보는 시간을 가져보세요',
    '오늘의 체험이 내일의 꿈이 됩니다',
    '아이와 나누는 대화가 최고의 교육입니다',
    '호기심은 배움의 시작입니다',
    '작은 경험이 아이의 큰 꿈을 만듭니다',
    '오늘도 아이의 성장을 응원합니다',
    '매일 새로운 것을 발견하는 기쁨을 선물하세요',
    '아이와 함께 성장하는 부모가 되세요',
    '함께하는 시간이 가장 아름다운 선물입니다',
    '아이의 질문에 귀 기울이는 하루 되세요',
    '문화는 평생의 양식입니다',
    '아이에게 다양한 경험을 선물해주세요',
  ];
}

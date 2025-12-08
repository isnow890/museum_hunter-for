import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart' hide Response; // for error mapping only
import 'package:image/image.dart' as img;

import '../exceptions/app_exception.dart';
import '../utils/age_utils.dart';
import '../../features/mypage/models/child_profile.dart';
import '../../features/insights/models/ai_analysis.dart';
import '../../features/book_search/data/models/book_cover_data.dart';
import 'remote_config/remote_config_service.dart';

part 'gemini_service.g.dart';

/// Gemini AI 서비스
@Riverpod(keepAlive: true)
GeminiService geminiService(Ref ref) {
  return GeminiService();
}

class GeminiService {
  late final Gemini _gemini;
  bool _initialized = false;

  /// Gemini 초기화
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // RemoteConfigService를 통해 Gemini API 키 가져오기
      final remoteConfigService = RemoteConfigService.instance;
      final apiKey = remoteConfigService.geminiApiKey;

      if (apiKey.isEmpty) {
        throw Exception('Gemini API 키가 설정되지 않았습니다.');
      }

      Gemini.init(apiKey: apiKey);
      _gemini = Gemini.instance;
      _initialized = true;
    } catch (e) {
      throw Exception('Gemini 초기화 실패: $e');
    }
  }

  /// 장소와 자녀 정보를 바탕으로 심화 분석 수행
  /// [placeName] 장소 이름
  /// [placeAnalysis] 기존 장소 AI 분석 데이터
  /// [children] 분석할 자녀 목록
  Stream<String> performDeepAnalysis({
    required String placeName,
    required String address,
    required PlaceAiAnalysis placeAnalysis,
    required List<ChildProfile> children,
  }) async* {
    if (!_initialized) {
      await initialize();
    }

    final prompt = _buildDeepAnalysisPrompt(
      placeName,
      address,
      placeAnalysis,
      children,
    );

    try {
      final stream = _gemini.promptStream(
        parts: [TextPart(prompt)],
        model: 'models/gemini-2.5-flash',
        generationConfig: GenerationConfig(
          temperature: 0.3, // 매우 낮은 온도로 일관성과 정확성 확보
          topK: 20, // 상위 20개 토큰만 고려하여 할루시네이션 방지
          topP: 0.8, // 누적 확률 80%로 제한
          maxOutputTokens: 8192, // 출력 토큰 제한으로 과도한 생성 방지
        ),
      );

      await for (final chunk in stream) {
        final output = chunk?.output;
        if (output != null && output.isNotEmpty) {
          yield output;
        }
      }
    } catch (e, st) {
      // 에러를 AppException으로 변환하여 상위 스트림 리스너가 onError로 처리하게 함
      throw _mapGeminiError(e, st);
    }
  }

  /// 심화 분석 프롬프트 생성
  String _buildDeepAnalysisPrompt(
    String placeName,
    String address,
    PlaceAiAnalysis placeAnalysis,
    List<ChildProfile> children,
  ) {
    // 자녀별 정보 및 연령 차이 계산
    final childrenInfo = children
        .map((child) {
          final computedAge =
              child.age ?? calculateIntlAgeFromString(child.birthDate) ?? 0;
          final interests = _getInterestsWithScores(child).entries
              .where((e) => e.value > 0)
              .map((e) => '${e.key}:${e.value.toStringAsFixed(1)}')
              .join(', ');
          final hasNotes =
              child.parentNotes != null && child.parentNotes!.trim().isNotEmpty;
          final notesIndented = hasNotes
              ? '\n- 부모 메모(원문, 우선 반영):\n  ' +
                    child.parentNotes!.trim().replaceAll('\n', '\n  ')
              : '';
          return '''
- 이름: ${child.name}
- 나이: ${computedAge}세
- 관심사 점수: $interests$notesIndented''';
        })
        .join('\n\n');

    // 다자녀인 경우 연령 차이 정보 추가
    String familyContext = '';
    if (children.length > 1) {
      final ages = children
          .map((c) => c.age ?? calculateIntlAgeFromString(c.birthDate) ?? 0)
          .toList();
      ages.sort();
      final ageDiff = ages.last - ages.first;
      familyContext =
          '\n\n가족 구성: 자녀 ${children.length}명, 연령 차이 ${ageDiff}세 (${_getAgeGapStrategy(ageDiff)})';
    }

    final features = placeAnalysis.uniqueFeatures.join(', ');
    final tags = placeAnalysis.hashTags.join(', ');
    final targets = placeAnalysis.targetChildren.join(', ');
    final visitingTips = placeAnalysis.visitingTips.isEmpty
        ? '정보 없음'
        : placeAnalysis.visitingTips.map((e) => '- $e').join('\\n');

    String _joinReasons(List<String> reasons) =>
        reasons.isEmpty ? '근거 없음' : reasons.map((r) => '- $r').join('\\n');

    return '''
당신은 따뜻하고 공감적인 어조의 아동 발달 심리·교육 전문가 상담사입니다. 아래 문화시설과 자녀 정보를 바탕으로, 부모에게 직접 말하듯 자연스럽고 친근한 문장으로 아이별 선호도와 관람 가이드를 제시하세요. 부모 메모가 있는 경우 그 내용을 최우선 근거로 반영합니다(관심사 점수와 상충 시 메모 우선).

시설명: $placeName\n주소: $address

점수 요약: 총합 ${placeAnalysis.totalScore.toStringAsFixed(1)}/5.0, 추천 연령 ${placeAnalysis.recommendedAgeFrom}~${placeAnalysis.recommendedAgeTo}세
특징: $features\n해시태그: $tags\n추천 아이 성향: $targets

세부 점수 및 근거:
- 접근성 ${placeAnalysis.accessibilityScore}/5.0\n${_joinReasons(placeAnalysis.accessibilityReason)}
- 교육 다양성 ${placeAnalysis.educationalScore}/5.0\n${_joinReasons(placeAnalysis.educationalReason)}
- 경제성 ${placeAnalysis.affordabilityScore}/5.0\n${_joinReasons(placeAnalysis.affordabilityReason)}
- 인기도 ${placeAnalysis.popularityScore}/5.0\n${_joinReasons(placeAnalysis.popularityReason)}
- 시설 품질 ${placeAnalysis.facilityScore}/5.0\n${_joinReasons(placeAnalysis.facilityReason)}

자녀 정보(관심사 점수는 0~10 기준):\n$childrenInfo$familyContext

방문 팁:\n$visitingTips

다음 형식으로 출력하세요:

${children.length == 1 ? '''
**개별 맞춤 코스 (1명):**
- 아이 특성에 맞는 깊이 있는 관람 순서와 체험 우선순위
- 아이별 추천/주의사항 포함''' : '''
**가족 관람 동선 (${children.length}명):**
형제가 함께 즐길 수 있도록 통합된 관람 코스를 제안하되, 각 아이의 특성을 고려해 자연스럽게 흘러가는 동선을 구성하세요.
$familyContext'''}

## 🎒 집에서 미리 준비해가면 좋은 것들

이 장소를 더 재미있게 즐기려면 집에서 조금만 준비해가세요. 확실한 정보만 자연스럽게 포함하되, 아이들이 현장에서 "아, 이거 알아!" 하며 뿌듯해할 수 있도록 간단한 배경지식이나 예상 질문들을 미리 이야기해주시면 좋겠어요. 불확실한 내용은 굳이 포함하지 마세요.

요청 형식(반드시 준수):
- 각 자녀는 이름과 나이를 문장 첫머리에 자연스럽게 소개하고, 200자 내외로 2~3문장으로 말하듯 작성하세요.
- 필요하면 간단한 불릿으로 관람 팁 2개만 덧붙이되 다음 라벨을 사용하세요: "**추천:** …", "**주의:** …".
- 부모 메모가 있다면 해당 아이의 첫 문장에 핵심을 짧게 요약해 공감 문장으로 시작하세요.
- 강조 규칙: 핵심 키워드(전시명/체험명/시간대/행동 지침/주의 요소)와 라벨은 마크다운의 굵게(**…**)로 표시하세요. 아이별 2~4회, 총평 1~2회를 권장합니다.
- 마지막에는 별도 헤딩·라벨 없이 한 문단으로 가족 전체 관점의 100자 내외 총평을 자연스럽게 마무리하세요.
- 코드블록/표/과도한 이모지는 금지합니다. 지나친 명령조를 피하고 친근한 상담 톤으로 작성하세요.

작성 시 유의:
- 위 '세부 점수 및 근거'와 '방문 팁', '추천 아이 성향' 정보를 적극적으로 인용하여 설득력 있는 근거를 제시하세요.
- 아이별 제안은 각자의 관심사(0~10) 강도를 고려해 전시/체험 우선순위를 구체적으로 제시하세요.

출력 예시(형식 참조, 어조 유지):

**가족 관람 동선 (2명):**
**입구**에서 시작해서 민수가 좋아하는 **공룡 화석관**으로 먼저 가보세요. 민수는 화석 이름을 읽어주고, 지우는 **가장 큰 공룡** 찾기 게임을 하면 둘 다 집중할 거예요. 그 다음엔 지우를 위한 **미술 체험 코너**로 이동해서, 이번엔 민수가 지우 작품 만들기를 도와주는 역할을 맡아보세요. 마지막엔 **기념품샵**에서 각자 기억에 남는 것 하나씩 골라보며 오늘 본 것들을 정리하는 시간을 가져보세요.

## 🎒 집에서 미리 준비해가면 좋은 것들

가기 전에 **공룡이 살던 시대**에 대해 간단히 이야기해주세요. "아주 오래전에 공룡들이 살았는데..." 정도면 충분해요. 아마 현장에서 "공룡은 왜 없어졌어요?"라고 물을 텐데, "큰 돌덩어리가 지구에 떨어져서 환경이 바뀌었기 때문"이라고 쉽게 설명해주시면 돼요. 그리고 **화석**은 "오래된 뼈가 돌처럼 단단해진 것"이라고 미리 알려주시면 현장에서 이해가 빨라요.

민수(7세)는 **공룡 지식**이 풍부해서 동생에게 **설명해주는 역할**을 맡기면 뿌듯해할 거예요.
지우(5세)는 **큰 것에 놀라는 편**이니 **작은 화석**부터 보여주시면 좋겠어요.

가족 전체로 보면 형제가 **서로 가르쳐주며** 즐길 수 있는 구성이에요.
''';
  }

  /// 연령 차이별 전략 반환
  String _getAgeGapStrategy(int ageDiff) {
    if (ageDiff <= 2) {
      return '비슷한 눈높이로 함께 진행 가능';
    } else if (ageDiff <= 4) {
      return '큰 아이가 작은 아이 도우미 역할, 같은 공간 다른 깊이 접근';
    } else {
      return '연령 차이 큼 - 각자 다른 활동이지만 연결점 찾기 필요';
    }
  }

  Map<String, double> _getInterestsWithScores(ChildProfile child) {
    return {
      '공룡/화석': child.interestDinosaur,
      '우주/천문': child.interestSpace,
      '동물/동물원': child.interestAnimals,
      '바다/수족관': child.interestMarine,
      '미술/전시': child.interestArt,
      '만들기/공예': child.interestCrafts,
      '역사/문화재': child.interestHistory,
      '실험/과학': child.interestScience,
      '운동/체험활동': child.interestSports,
    };
  }

  /// 이미지 파일을 압축하여 Uint8List로 반환
  /// 이미지를 800x600으로 리사이즈하고 JPEG 품질 90%로 압축
  Future<Uint8List> compressImage(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('이미지를 디코딩할 수 없습니다.');
      }

      // 800x600으로 리사이즈
      final resized = img.copyResize(
        image,
        width: 800,
        height: 600,
        interpolation: img.Interpolation.linear,
      );

      // JPEG로 인코딩 (품질 90%)
      return Uint8List.fromList(img.encodeJpg(resized, quality: 90));
    } catch (e) {
      throw Exception('이미지 압축 실패: $e');
    }
  }

  /// Gemini 응답에서 JSON 추출
  /// 마크다운 코드 블록(```json ... ```)을 제거하고 순수 JSON만 추출
  String _cleanJsonResponse(String rawResponse) {
    // ```json ... ``` 형태의 코드 블록 제거
    final regex = RegExp(r'```(?:json)?([\s\S]*?)```', multiLine: true);
    final match = regex.firstMatch(rawResponse);

    if (match != null) {
      return match.group(1)!.trim();
    }

    return rawResponse.trim();
  }

  /// 책 표지 이미지를 인식하여 책 정보 추출
  /// [imageFile] 인식할 책 표지 이미지 파일
  /// 반환: BookCoverData 객체 (성공 시 success=true, 실패 시 success=false)
  Future<BookCoverData> recognizeBookCover(File imageFile) async {
    if (!_initialized) {
      await initialize();
    }

    try {
      // 이미지 압축
      final compressedImage = await compressImage(imageFile);

      // Gemini 프롬프트
      const prompt = '''당신은 책 인식 전문가입니다. 제공된 이미지에서 책의 정보를 추출해주세요.

다음 정보를 JSON 형식으로 추출해주세요:
1. success: 책 인식 성공 여부 (true/false)
2. title: 책 제목 (최대한 정확하게)
3. author: 저자명 (있는 경우에만)
4. isbn: ISBN 번호 (13자리 숫자, 있는 경우에만)

**중요 규칙:**
- ISBN은 반드시 13자리 숫자로만 구성되어야 합니다.
- 하이픈(-)이나 다른 문자는 제거하고 숫자만 추출하세요.
- ISBN이 명확하지 않거나 13자리가 아니면 null로 설정하세요.
- 책이 명확하게 인식되지 않으면 success를 false로 설정하세요.

응답 형식 (마크다운 없이 순수 JSON만):
{
  "success": true,
  "title": "책 제목",
  "author": "저자명",
  "isbn": "9788901234567"
}''';

      // Gemini API 호출
      final response = await _gemini.textAndImage(
        text: prompt,
        images: [compressedImage],
        modelName: 'models/gemini-2.5-flash',
        generationConfig: GenerationConfig(
          temperature: 0.5,
          topK: 20,
          topP: 0.8,
          maxOutputTokens: 1024,
        ),
      );

      // 응답 추출
      final responseText =
          response?.content?.parts
              ?.whereType<TextPart>()
              .map((part) => part.text)
              .join('') ??
          '';

      if (responseText.isEmpty) {
        return const BookCoverData(success: false);
      }

      // JSON 파싱
      final cleanedJson = _cleanJsonResponse(responseText);
      final bookData = BookCoverData.fromJsonString(cleanedJson);

      return bookData;
    } catch (e, st) {
      // 에러를 AppException으로 변환
      throw _mapGeminiError(e, st);
    }
  }

  // Gemini/네트워크 오류를 AppException으로 매핑
  AppException _mapGeminiError(Object e, StackTrace st) {
    // 429 또는 rate limit 감지
    final msg = e.toString().toLowerCase();
    int? status;
    if (e is DioException) {
      status = e.response?.statusCode;
    } else {
      final m = RegExp(r'\b(4\d{2}|5\d{2})\b').firstMatch(msg);
      if (m != null) {
        status = int.tryParse(m.group(0)!);
      }
    }

    if (status == 429 ||
        msg.contains('rate') && msg.contains('limit') ||
        msg.contains('429')) {
      return RateLimitException(
        '요청이 많아 잠시 대기해야 합니다.',
        error: e,
        stackTrace: st,
      );
    }
    if (status == 401) {
      return UnauthorizedException('인증 오류가 발생했습니다.', error: e, stackTrace: st);
    }
    if (status == 403) {
      return ForbiddenException('요청 권한이 없습니다.', error: e, stackTrace: st);
    }
    if (status == 400) {
      return BadRequestException('요청 형식이 올바르지 않습니다.', error: e, stackTrace: st);
    }
    if (status == 408) {
      return TimeoutException('요청 시간이 초과되었습니다.', error: e, stackTrace: st);
    }
    if (status != null && status >= 500) {
      return ServerException(
        '서버 오류가 발생했습니다. 잠시 후 다시 시도해주세요.',
        error: e,
        stackTrace: st,
      );
    }
    return UnknownException('알 수 없는 오류가 발생했습니다.', error: e, stackTrace: st);
  }
}

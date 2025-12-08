// import 'package:flutter/material.dart';
// import '../../../../../core/theme/foundation/app_theme.dart';
// import '../../../utils/interest_utils.dart';
// import '../../../models/interest_scores.dart';

// /// 관심사 선택 섹션 위젯
// class InterestsWidget extends StatelessWidget {
//   const InterestsWidget({
//     super.key,
//     required this.theme,
//     required this.selectedInterests,
//     required this.onInterestToggle,
//   });

//   final AppTheme theme;
//   final List<String> selectedInterests;
//   final Function(String) onInterestToggle;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(theme.spacing.large),
//       decoration: BoxDecoration(
//         color: Colors.transparent,
//         borderRadius: theme.shape.lg,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             '관심사 (최소 1개 선택)',
//             style: theme.typo.body1.copyWith(
//               fontWeight: FontWeight.bold,
//               color: theme.color.textPrimary,
//             ),
//           ),
//           SizedBox(height: theme.spacing.large),
//           Wrap(
//             spacing: theme.spacing.small,
//             runSpacing: theme.spacing.small,
//             children: allInterests.map((interest) {
//               final isSelected = selectedInterests.contains(interest.key);
//               return InkWell(
//                 onTap: () => onInterestToggle(interest.key),
//                 borderRadius: theme.shape.xxl,
//                 child: Container(
//                   height: 40,
//                   padding: EdgeInsets.symmetric(
//                     horizontal: theme.spacing.medium,
//                     vertical: theme.spacing.small,
//                   ),
//                   decoration: BoxDecoration(
//                     borderRadius: theme.shape.xxl,
//                     color: isSelected
//                         ? theme.color.textPrimary
//                         : Colors.transparent,
//                     border: Border.all(
//                       color: isSelected
//                           ? theme.color.textPrimary
//                           : theme.color.disabledText.withValues(alpha: 0.3),
//                       width: 1,
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Image.asset(
//                         interest.imagePath,
//                         width: 20,
//                         height: 20,
//                         errorBuilder: (context, error, stackTrace) {
//                           return Icon(
//                             Icons.help_outline,
//                             size: 20,
//                             color: isSelected
//                                 ? theme.color.onPrimary
//                                 : theme.color.textSecondary,
//                           );
//                         },
//                       ),
//                       SizedBox(width: theme.spacing.small),
//                       Text(
//                         interest.label,
//                         style: theme.typo.body1.copyWith(
//                           fontWeight: FontWeight.bold,
//                           color: isSelected
//                               ? theme.color.onPrimary
//                               : theme.color.textPrimary,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             }).toList(),
//           ),
//         ],
//       ),
//     );
//   }
// }

// /// 관심사 설정 네비게이션 섹션 위젯
// class InterestNavigationWidget extends StatelessWidget {
//   const InterestNavigationWidget({
//     super.key,
//     required this.theme,
//     required this.interestScores,
//     required this.onNavigateToInterests,
//   });

//   final AppTheme theme;
//   final InterestScores interestScores;
//   final VoidCallback onNavigateToInterests;

//   @override
//   Widget build(BuildContext context) {
//     // 설정된 관심사 개수 계산
//     final setInterestsCount = _countSetInterests(interestScores);

//     return Container(
//       padding: EdgeInsets.all(theme.spacing.large),
//       decoration: BoxDecoration(
//         color: Colors.transparent,
//         borderRadius: theme.shape.lg,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 '관심사',
//                 style: theme.typo.body1.copyWith(
//                   fontWeight: FontWeight.bold,
//                   color: theme.color.textPrimary,
//                 ),
//               ),
//               if (setInterestsCount > 0)
//                 Container(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: theme.spacing.small,
//                     vertical: theme.spacing.extraSmall,
//                   ),
//                   decoration: BoxDecoration(
//                     color: theme.color.primary.withValues(alpha: 0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     '$setInterestsCount개 설정됨',
//                     style: theme.typo.body2.copyWith(
//                       color: theme.color.primary,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//           SizedBox(height: theme.spacing.medium),

//           // 관심사 설정 버튼
//           InkWell(
//             onTap: onNavigateToInterests,
//             borderRadius: BorderRadius.circular(12),
//             child: Container(
//               width: double.infinity,
//               padding: EdgeInsets.all(theme.spacing.large),
//               decoration: BoxDecoration(
//                 color: theme.color.hintBackground,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: theme.color.borderColor.withValues(alpha: 0.2),
//                   width: 1,
//                 ),
//               ),
//               child: Column(
//                 children: [
//                   Icon(
//                     Icons.tune_outlined,
//                     size: 32,
//                     color: theme.color.textSecondary,
//                   ),
//                   SizedBox(height: theme.spacing.small),
//                   Text(
//                     setInterestsCount > 0 ? '관심사 수정하기' : '관심사 설정하기',
//                     style: theme.typo.body1.copyWith(
//                       color: theme.color.textPrimary,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   SizedBox(height: theme.spacing.extraSmall),
//                   Text(
//                     setInterestsCount > 0
//                         ? '슬라이더로 관심도를 조절할 수 있어요'
//                         : '아이가 좋아하는 분야를 설정해주세요',
//                     style: theme.typo.body2.copyWith(
//                       color: theme.color.textSecondary,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           // 설정된 관심사가 있으면 미리보기 표시
//           if (setInterestsCount > 0) ...[
//             SizedBox(height: theme.spacing.medium),
//             _buildInterestPreview(),
//           ],
//         ],
//       ),
//     );
//   }

//   /// 설정된 관심사 개수 계산
//   int _countSetInterests(InterestScores scores) {
//     int count = 0;
//     if (scores.dinosaur > 0) count++;
//     if (scores.space > 0) count++;
//     if (scores.animals > 0) count++;
//     if (scores.marine > 0) count++;
//     if (scores.art > 0) count++;
//     if (scores.crafts > 0) count++;
//     if (scores.history > 0) count++;
//     if (scores.science > 0) count++;
//     if (scores.sports > 0) count++;
//     return count;
//   }

//   /// 설정된 관심사 미리보기
//   Widget _buildInterestPreview() {
//     final setInterests = <String>[];

//     if (interestScores.dinosaur > 0) setInterests.add('공룡/화석');
//     if (interestScores.space > 0) setInterests.add('우주/천문');
//     if (interestScores.animals > 0) setInterests.add('동물/동물원');
//     if (interestScores.marine > 0) setInterests.add('바다/수족관');
//     if (interestScores.art > 0) setInterests.add('미술/전시');
//     if (interestScores.crafts > 0) setInterests.add('만들기/공예');
//     if (interestScores.history > 0) setInterests.add('역사/문화재');
//     if (interestScores.science > 0) setInterests.add('실험/과학');
//     if (interestScores.sports > 0) setInterests.add('운동/체험활동');

//     return Wrap(
//       spacing: theme.spacing.small,
//       runSpacing: theme.spacing.small,
//       children: setInterests.map((interest) {
//         return Container(
//           padding: EdgeInsets.symmetric(
//             horizontal: theme.spacing.medium,
//             vertical: theme.spacing.small,
//           ),
//           decoration: BoxDecoration(
//             color: theme.color.primary.withValues(alpha: 0.1),
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(
//               color: theme.color.primary.withValues(alpha: 0.3),
//               width: 1,
//             ),
//           ),
//           child: Text(
//             interest,
//             style: theme.typo.body2.copyWith(
//               color: theme.color.primary,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         );
//       }).toList(),
//     );
//   }
// }

// /// 직접 관심사 선택 섹션 위젯 (별도 화면 없이 바로 표시)
// class DirectInterestsWidget extends StatelessWidget {
//   const DirectInterestsWidget({
//     super.key,
//     required this.theme,
//     required this.interestScores,
//     required this.onInterestChanged,
//   });

//   final AppTheme theme;
//   final InterestScores interestScores;
//   final Function(String category, double score) onInterestChanged;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(theme.spacing.large),
//       decoration: BoxDecoration(
//         color: Colors.transparent,
//         borderRadius: theme.shape.lg,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             '관심사 (최소 1개 선택)',
//             style: theme.typo.body1.copyWith(
//               fontWeight: FontWeight.bold,
//               color: theme.color.textPrimary,
//             ),
//           ),
//           SizedBox(height: theme.spacing.medium),

//           // 9개 관심사를 슬라이더로 표시
//           ...allInterests.map((interestInfo) {
//             final score = interestScores.getScore(interestInfo.key);

//             return Padding(
//               padding: EdgeInsets.only(bottom: theme.spacing.large),
//               child: Column(
//                 children: [
//                   // 상단: 관심사 이미지, 이름, 점수
//                   Row(
//                     children: [
//                       // 관심사 이미지
//                       Container(
//                         width: 32,
//                         height: 32,
//                         padding: const EdgeInsets.all(4),
//                         decoration: BoxDecoration(
//                           color: score > 0
//                               ? theme.color.primary.withValues(alpha: 0.1)
//                               : theme.color.hintBackground,
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(4),
//                           child: Image.asset(
//                             interestInfo.imagePath,
//                             fit: BoxFit.cover,
//                             errorBuilder: (context, error, stackTrace) {
//                               return Icon(
//                                 Icons.help_outline,
//                                 size: 16,
//                                 color: theme.color.textSecondary,
//                               );
//                             },
//                           ),
//                         ),
//                       ),
//                       SizedBox(width: theme.spacing.medium),

//                       // 관심사 이름
//                       Expanded(
//                         child: Text(
//                           interestInfo.label,
//                           style: theme.typo.body1.copyWith(
//                             color: theme.color.textPrimary,
//                             fontWeight: score > 0
//                                 ? FontWeight.w600
//                                 : FontWeight.normal,
//                           ),
//                         ),
//                       ),

//                       // 점수 표시
//                       Container(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: theme.spacing.small,
//                           vertical: theme.spacing.extraSmall,
//                         ),
//                         decoration: BoxDecoration(
//                           color: _getScoreColor(
//                             theme,
//                             score,
//                           ).withValues(alpha: 0.1),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Text(
//                           _getScoreLabel(score),
//                           style: theme.typo.body2.copyWith(
//                             color: _getScoreColor(theme, score),
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),

//                   // 하단: 배터리 스타일 슬라이더
//                   _buildBatterySlider(theme, interestInfo.key, score),
//                 ],
//               ),
//             );
//           }).toList(),
//         ],
//       ),
//     );
//   }

//   /// 배터리 스타일 바 위젯 (부드러운 드래그, 핸들 없음)
//   Widget _buildBatterySlider(
//     AppTheme theme,
//     String category,
//     double currentScore,
//   ) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         return GestureDetector(
//           // 드래그 시작
//           onPanStart: (details) {
//             final containerWidth = constraints.maxWidth - 20; // 패딩 고려
//             final localPosition = (details.localPosition.dx - 10).clamp(
//               0.0,
//               containerWidth.toDouble(),
//             ); // 패딩 고려

//             double newValue = (localPosition / containerWidth) * 10.0;
//             newValue = newValue.clamp(0.0, 10.0);

//             onInterestChanged(category, newValue);
//           },
//           // 드래그 중
//           onPanUpdate: (details) {
//             final containerWidth = constraints.maxWidth - 20; // 패딩 고려
//             final localPosition = (details.localPosition.dx - 10).clamp(
//               0.0,
//               containerWidth.toDouble(),
//             ); // 패딩 고려

//             double newValue = (localPosition / containerWidth) * 10.0;
//             newValue = newValue.clamp(0.0, 10.0);

//             onInterestChanged(category, newValue);
//           },
//           // 탭
//           onTapDown: (details) {
//             final containerWidth = constraints.maxWidth - 20; // 패딩 고려
//             final localPosition = (details.localPosition.dx - 10).clamp(
//               0.0,
//               containerWidth.toDouble(),
//             ); // 패딩 고려

//             double newValue = (localPosition / containerWidth) * 10.0;
//             newValue = newValue.clamp(0.0, 10.0);

//             onInterestChanged(category, newValue);
//           },
//           child: Container(
//             height: 40, // 터치 영역을 더 넓게
//             width: double.infinity,
//             child: Stack(
//               clipBehavior: Clip.none, // overflow 허용
//               alignment: Alignment.center,
//               children: [
//                 // 배경 바 (마진으로 핸들 공간 확보)
//                 Container(
//                   height: 6, // 얇은 배터리바
//                   width: double.infinity,
//                   margin: const EdgeInsets.symmetric(horizontal: 10),
//                   decoration: BoxDecoration(
//                     color: theme.color.hintBackground,
//                     borderRadius: BorderRadius.circular(3),
//                   ),
//                 ),
//                 // 채워진 부분 (배터리 상태바 스타일)
//                 Positioned(
//                   left: 10,
//                   child: Container(
//                     width: (constraints.maxWidth - 20) * (currentScore / 10.0),
//                     height: 6,
//                     decoration: BoxDecoration(
//                       color: _getScoreColor(theme, currentScore),
//                       borderRadius: BorderRadius.circular(3),
//                     ),
//                   ),
//                 ),
//                 // 드래그 핸들 (overflow로 항상 보이게)
//                 Positioned(
//                   left:
//                       10 +
//                       ((constraints.maxWidth - 40) *
//                           (currentScore / 10.0)), // 바 영역 내에서 위치
//                   child: Container(
//                     width: 20,
//                     height: 20,
//                     decoration: BoxDecoration(
//                       color: theme.color.onPrimary,
//                       shape: BoxShape.circle,
//                       border: Border.all(
//                         color: _getScoreColor(theme, currentScore),
//                         width: 2,
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: theme.color.textPrimary.withValues(alpha: 0.1),
//                           blurRadius: 4,
//                           offset: const Offset(0, 1),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   /// 점수를 한국어 라벨로 변환
//   String _getScoreLabel(double score) {
//     if (score == 0.0) return '미설정';
//     if (score >= 9.0) return '아주 좋아함';
//     if (score >= 7.0) return '좋아함';
//     if (score >= 5.0) return '보통';
//     if (score > 0.0) return '관심 있음';
//     return '미설정';
//   }

//   /// 점수에 따른 색상 결정 (추천 점수 구조와 동일)
//   Color _getScoreColor(AppTheme theme, double score) {
//     if (score >= 9.0) return Colors.green; // 아주 좋아함
//     if (score >= 7.0) return Colors.blue; // 좋아함
//     if (score >= 5.0) return Colors.orange; // 보통
//     if (score > 0.0) return Colors.red; // 관심 있음
//     return theme.color.textTertiary; // 미설정
//   }
// }

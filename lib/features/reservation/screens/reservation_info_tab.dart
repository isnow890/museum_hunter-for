import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/ui/base/app_card.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../../core/ui/refresh/common_refresh_wrapper.dart';
import '../../../gen/assets.gen.dart';
import '../../places/models/places.dart';
import '../../common/widgets/basic_request_card_widget.dart';
import '../../home/screens/widgets/reservation_calendar.dart';
import '../../details/models/details.dart';
import '../providers/place_reservation_status_provider.dart';
import '../providers/reservation_calendar_provider.dart';
import '../../common/widgets/async_value_widget.dart';
import '../widgets/reservation_section_card.dart';

class ReservationInfoTab extends ConsumerStatefulWidget {
  final FetchPlacesResponse model;
  const ReservationInfoTab({required this.model, super.key});

  @override
  ConsumerState<ReservationInfoTab> createState() => _ReservationInfoTabState();
}

class _ReservationInfoTabState extends ConsumerState<ReservationInfoTab> {
  DateTime? _selectedDay;
  Map<String, bool> _markedDates = {};
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _fetchCalendarData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final status = ref.watch(
      placeReservationStatusProvider(
        placeNo: widget.model.placeNo,
        date: _selectedDay!,
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: theme.color.onSurface,
          child: CommonRefreshWrapper(
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                bottom:
                    (widget.model.reservationUrl != null &&
                        widget.model.reservationUrl!.isNotEmpty)
                    ? theme.spacing.extraLarge * 2
                    : theme.spacing.large,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCalendarSection(theme, status),
                  _buildReservationSection(theme, status),
                  SizedBox(height: theme.spacing.large),
                ],
              ),
            ),
          ),
        ),
        if (widget.model.reservationUrl != null &&
            widget.model.reservationUrl!.isNotEmpty)
          _buildReservationButton(theme),
      ],
    );
  }

  Future<void> _onRefresh() async {
    // 캘린더 데이터를 다시 불러옵니다
    await _fetchCalendarData();

    // 예약 상태를 다시 불러옵니다
    final _ = ref.refresh(
      placeReservationStatusProvider(
        placeNo: widget.model.placeNo,
        date: _selectedDay!,
      ),
    );
  }

  Future<void> _fetchCalendarData() async {
    if (!mounted) return;

    final data = await ref.read(
      reservationCalendarProvider(placeNo: widget.model.placeNo).future,
    );
    if (mounted) {
      setState(() {
        _markedDates = Map.fromEntries(
          data.map((e) => MapEntry(e.date, e.canReservation)),
        );
      });
    }
  }

  Widget _buildCalendarSection(
    AppTheme theme,
    AsyncValue<List<FetchReservationStatusResponse>> status,
  ) {
    if (!mounted) return const SizedBox.shrink();

    return Container(
      color: theme.color.onSurface,
      padding: EdgeInsets.only(
        top: 0,
        bottom: theme.spacing.small,
        left: theme.spacing.medium,
        right: theme.spacing.medium,
      ),
      child: AsyncValueWidget<List<FetchReservationStatusResponse>>(
        value: status,
        dataBuilder: (data) {
          final list = data as List?;
          if (list?.isEmpty ?? true) {
            // 데이터가 아예 없는 경우 (서버 오류 등) - 달력 비활성화
            return Column(
              children: [
                AbsorbPointer(
                  child: Opacity(opacity: 0.5, child: _buildCalendar()),
                ),
                _buildUnavailableMessage(theme),
              ],
            );
          }

          // "수집중" 상태에서도 달력은 활성화되어야 함
          // 달력 비활성화는 정말 데이터가 없는 경우에만 적용

          // 하나라도 데이터가 수집된 상태면 달력 활성화
          return _buildCalendar();
        },
        error: const SizedBox.shrink(),
        loading: _buildCalendar(),
      ),
    );
  }

  Widget _buildCalendar() {
    if (!mounted) return const SizedBox.shrink();

    final theme = ref.watch(themeServiceProvider);
    return Column(
      children: [
        ReservationCalendar(
          selectedDay: _selectedDay,
          onDaySelected: (selectedDay, focusedDay) {
            if (mounted) {
              setState(() {
                _selectedDay = selectedDay;
              });
            }
          },
          showFormatButton: false,
          markerBuilder: (context, date, events) {
            if (!mounted) return null;

            final dateString =
                "${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}";
            if (_markedDates[dateString] == true) {
              return Stack(
                children: [
                  Positioned(
                    top: theme.spacing.medium,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
            return null;
          },
        ),
        Padding(
          padding: EdgeInsets.only(right: theme.spacing.large),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green,
                ),
              ),
              SizedBox(width: theme.spacing.small),
              Text(
                '예약 가능',
                style: theme.typo.body2.copyWith(
                  color: theme.color.subtextLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUnavailableMessage(AppTheme theme) {
    if (!mounted) return const SizedBox.shrink();

    // 메시지를 표시하지 않도록 빈 위젯 반환
    return const SizedBox.shrink();
  }

  // 변경: 전달받은 AppTheme를 그대로 사용하여 일관성 유지
  Widget _buildReservationSection(
    AppTheme theme,
    AsyncValue<List<FetchReservationStatusResponse>?> status,
  ) {
    if (!mounted) return const SizedBox.shrink();
    return AsyncValueWidget<List<FetchReservationStatusResponse>?>(
      value: status,
      dataBuilder: (data) {
        if (data?.isEmpty ?? true) {
          return Column(
            children: [
              SizedBox(height: theme.spacing.large),
              AppCard(
                type: AppCardType.flat,
                child: BasicRequestCardWidget(
                  imageAssetPath: Assets.images.states.cannotSupportReservation.path,
                  title: '예약 정보가 없습니다',
                  subtitle: widget.model.isReservationRequired
                      ? '웹사이트에서 확인해주세요.'
                      : '해당 시설은 예약 정보를 제공하지 않습니다.',
                ),
              ),
            ],
          );
          // return _buildNoDataMessage(theme);
        }

        // FetchReservationStatusResponse를 ReservationSection으로 변환
        final reservationSections = data!
            .map(
              (e) => ReservationSection(
                seq: e.seq,
                sectionName: e.sectionName,
                canReservation: e.canReservation,
                isNotificationEnabled: e.isNotificationEnabled,
                reservationUrl: widget.model.reservationUrl ?? '',
                details: e.details != null && e.details!.isNotEmpty
                    ? [
                        ReservationDetail(
                          date:
                              "${_selectedDay!.year}${_selectedDay!.month.toString().padLeft(2, '0')}${_selectedDay!.day.toString().padLeft(2, '0')}",
                          canReservation: e.canReservation,
                          items: e.details!
                              .map(
                                (timeSlot) => TimeSlotItem(
                                  operatingTime: timeSlot.operatingTime,
                                  maxCapacity: timeSlot.maxCapacity,
                                  canReservation: timeSlot.canReservation,
                                ),
                              )
                              .toList(),
                        ),
                      ]
                    : null,
              ),
            )
            .toList();

        return Container(
          padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
          child: Column(
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 4,
                  childAspectRatio: 1.2,
                ),
                itemCount: reservationSections.length,
                itemBuilder: (context, index) {
                  final section = reservationSections[index];
                  final availableCount = _getAvailableTimeSlotCount(section);
                  return ReservationSectionCard(
                    section: section,
                    availableCount: availableCount,
                    placeNo: widget.model.placeNo,
                    selectedDate: _selectedDay!,
                    reservationUrl: widget.model.reservationUrl ?? '',
                  );
                },
              ),
              // 상세 화면에서는 버튼을 표시하지 않음 (하단 고정 버튼 사용)
            ],
          ),
        );
      },
      error: const SizedBox.shrink(),
      loading: const SizedBox.shrink(),
    );
  }

  int _getAvailableTimeSlotCount(ReservationSection section) {
    if (section.details == null || section.details!.isEmpty) return 0;
    return section.details!.first.items
        .where((item) => item.canReservation)
        .length;
  }

  Widget _buildReservationButton(AppTheme theme) {
    if (!mounted) return const SizedBox.shrink();

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.large,
          vertical: theme.spacing.small,
        ),
        decoration: BoxDecoration(color: theme.color.onSurface),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Button(
              text: widget.model.isReservationRequired ? '예약하러 가기' : '프로그램확인',
              width: double.infinity,
              onPressed: () async {
                if (!mounted) return;
                final url = Uri.parse(widget.model.reservationUrl!);
                await launchUrl(url);
              },
            ),
            SizedBox(height: theme.spacing.small),
          ],
        ),
      ),
    );
  }
}

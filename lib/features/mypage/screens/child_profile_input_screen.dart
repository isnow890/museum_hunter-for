import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/ui/dialogs/continue_registration_dialog.dart';
import '../../auth/providers/global_notifier_provider.dart';
import '../models/child_profile.dart';
import '../models/interest_scores.dart';
import '../providers/child_profile_provider.dart';
import '../widgets/korean_date_picker.dart';
import 'widgets/child_profile_input_widgets.dart';
import '../../home/screens/home_screen.dart';

/// 자녀 프로필 입력/수정 화면
class ChildProfileInputScreen extends ConsumerStatefulWidget {
  const ChildProfileInputScreen({
    super.key,
    this.childProfile,
    this.isMultipleRegistrationMode = false,
  });

  /// 수정할 자녀 프로필 (null이면 새로 등록)
  final ChildProfile? childProfile;

  /// 여러 자녀 연속 등록 모드 여부
  final bool isMultipleRegistrationMode;

  static String get routeName => 'child_profile_input';

  @override
  ConsumerState<ChildProfileInputScreen> createState() =>
      _ChildProfileInputScreenState();
}

class _ChildProfileInputScreenState
    extends ConsumerState<ChildProfileInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedGender = '0';
  String _selectedAvatar = '';
  InterestScores _interestScores = const InterestScores();
  DateTime? _selectedBirthDate;
  int _registeredChildrenCount = 0;

  // 중복 저장 방지용 플래그
  bool _isSaving = false;

  // 아바타 베이스 ID 목록 (성별 구분 없이 모두 사용 가능)
  final Map<String, List<String>> _avatarBaseOptions = {
    'male': ['m1', 'm2', 'm3', 'm4'],
    'female': ['f1', 'f2', 'f3', 'f4'],
  };

  bool get _isEditMode => widget.childProfile != null;
  bool get _isMultipleMode => widget.isMultipleRegistrationMode;

  @override
  void initState() {
    super.initState();

    if (_isEditMode) {
      _initializeWithExistingData();
    } else {
      // 새로 등록하는 경우 성별은 항상 '0'으로 고정
      _selectedGender = '0';
      _selectedAvatar = '';

      // 연속 등록 모드인 경우 등록된 자녀 수 가져오기
      if (_isMultipleMode) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _updateRegisteredChildrenCount();
        });
      }
    }
  }

  void _initializeWithExistingData() {
    final child = widget.childProfile!;
    _nameController.text = child.name;
    _notesController.text = child.parentNotes ?? '';
    _selectedGender = '0'; // 성별은 항상 '0'으로 고정
    _selectedAvatar = child.selectedAvatar?.isNotEmpty == true
        ? child.selectedAvatar!
        : child.avatarUrl?.isNotEmpty == true
        ? child.avatarUrl!
        : 'f1'; // 기본 아바타
    _interestScores = InterestScores(
      dinosaur: child.interestDinosaur,
      space: child.interestSpace,
      animals: child.interestAnimals,
      marine: child.interestMarine,
      art: child.interestArt,
      crafts: child.interestCrafts,
      history: child.interestHistory,
      science: child.interestScience,
      sports: child.interestSports,
    );

    // Parse birth date and format to Korean
    try {
      _selectedBirthDate = DateTime.parse(child.birthDate);
      _birthDateController.text =
          '${_selectedBirthDate!.year}년 ${_selectedBirthDate!.month}월 ${_selectedBirthDate!.day}일';
    } catch (e) {
      _selectedBirthDate = null;
      _birthDateController.text =
          child.birthDate; // fallback to original format
    }
  }

  void _updateRegisteredChildrenCount() {
    final children = ref.read(childProfileNotifierProvider);
    setState(() {
      _registeredChildrenCount = children.length;
    });
  }

  void _resetForm() {
    _nameController.clear();
    _birthDateController.clear();
    _notesController.clear();
    setState(() {
      _selectedGender = '0';
      _selectedAvatar = '';
      _interestScores = const InterestScores();
      _selectedBirthDate = null;
    });
  }

  List<String> _getAvailableAvatars() {
    final existingChildren = ref.read(childProfileNotifierProvider);
    final usedAvatars = existingChildren
        .where(
          (child) => _isEditMode ? child.id != widget.childProfile!.id : true,
        )
        .map((child) => child.avatarUrl)
        .where((avatar) => avatar != null && avatar.isNotEmpty)
        .cast<String>()
        .toList();

    // 모든 아바타 목록 (성별 구분 없이)
    final allAvatars = [
      ..._avatarBaseOptions['female']!,
      ..._avatarBaseOptions['male']!,
    ];

    return allAvatars.where((avatar) => !usedAvatars.contains(avatar)).toList();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: DefaultLayout.withTitle(
        canBack: true,
        title: _buildTitle(),
        layout: LayoutConfig(backgroundColor: theme.color.onSurface),
        child: Column(
          children: [
            _buildScrollableContent(theme),
            _buildBottomActionBar(context, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollableContent(AppTheme theme) {
    return Expanded(
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.small,
            vertical: theme.spacing.large,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BasicInfoSection(
                theme: theme,
                nameController: _nameController,
                birthDateController: _birthDateController,
                selectedGender: _selectedGender,
                onBirthDateTap: _selectBirthDate,
                onGenderSelected: (value) {},
              ),
              SizedBox(height: theme.spacing.medium),
              AvatarSelectionSection(
                theme: theme,
                selectedGender: _selectedGender,
                selectedAvatar: _selectedAvatar,
                availableAvatars: _getAvailableAvatars(),
                avatarBaseOptions: _avatarBaseOptions,
                onAvatarSelected: (avatar) {
                  setState(() {
                    _selectedAvatar = avatar;
                  });
                },
              ),
              SizedBox(height: theme.spacing.medium),
              DirectInterestsSection(
                theme: theme,
                interestScores: _interestScores,
                onInterestChanged: (category, score) {
                  setState(() {
                    _interestScores = _interestScores.updateScore(
                      category,
                      score,
                    );
                  });
                },
              ),
              SizedBox(height: theme.spacing.medium),
              NotesSection(theme: theme, notesController: _notesController),
              SizedBox(height: theme.spacing.large),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActionBar(BuildContext context, AppTheme theme) {
    return Container(
      padding: EdgeInsets.all(theme.spacing.large),
      decoration: BoxDecoration(
        color: theme.color.onSurface,
        border: Border(
          top: BorderSide(
            color: theme.color.borderColor.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: ActionButtonsSection(
        theme: theme,
        isEditMode: _isEditMode,
        isSaving: _isSaving,
        onCancel: () => _handleCancel(context),
        onSave: _saveChildProfile,
      ),
    );
  }

  void _handleCancel(BuildContext context) {
    if (_isMultipleMode) {
      context.goNamed(HomeScreen.routeName);
    } else {
      if (Navigator.of(context).canPop()) {
        context.pop();
      } else {
        context.goNamed(HomeScreen.routeName);
      }
    }
  }

  Future<void> _selectBirthDate() async {
    // 먼저 현재 포커스를 해제
    FocusScope.of(context).unfocus();

    final now = DateTime.now();

    // 초기값 설정: 기존 선택된 날짜가 있으면 그 날짜, 없으면 만 5세 기준 날짜
    DateTime initialDate;
    if (_selectedBirthDate != null) {
      initialDate = _selectedBirthDate!;
    } else {
      // 만 5세 기준 날짜 계산
      initialDate = DateTime(now.year - 5, now.month, now.day);
      // 만약 오늘 날짜보다 미래라면 하루 전으로 조정
      if (initialDate.isAfter(now)) {
        initialDate = initialDate.subtract(const Duration(days: 1));
      }
    }

    // 새로운 날짜 선택기 위젯 사용
    await KoreanDatePicker.show(
      context: context,
      initialDate: initialDate,
      onDateSelected: (DateTime selectedDate) {
        setState(() {
          _selectedBirthDate = selectedDate;
          _birthDateController.text =
              '${selectedDate.year}년 ${selectedDate.month}월 ${selectedDate.day}일';
        });
        // 날짜 선택 후 포커스가 다른 필드로 가지 않도록 명시적으로 해제
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            FocusScope.of(context).unfocus();
          }
        });
      },
    );
  }

  void _saveChildProfile() async {
    // 중복 저장 방지
    if (_isSaving) {
      return;
    }

    // 이름 검증
    if (_nameController.text.trim().isEmpty) {
      showToastMessage(context, '닉네임을 입력해주세요');
      return;
    }
    if (_nameController.text.trim().length > 5) {
      showToastMessage(context, '닉네임은 5자 이내로 입력해주세요');
      return;
    }

    // 생년월일 검증
    if (_selectedBirthDate == null) {
      showToastMessage(context, '생년월일을 선택해주세요');
      return;
    }

    // 아바타 검증
    if (_selectedAvatar.isEmpty) {
      showToastMessage(context, '아바타를 선택해주세요');
      return;
    }

    // 관심사 검증: 모든 관심사가 0.0이면 저장 불가
    if (_areAllInterestsZero(_interestScores)) {
      showToastMessage(context, '최소 1개 이상의 관심사를 설정해주세요');
      return;
    }

    final global = ref.read(globalNotifierProvider);
    if (global == null) {
      showToastMessage(context, '로그인이 필요합니다');
      return;
    }

    // 저장 시작 플래그 설정
    setState(() {
      _isSaving = true;
    });

    try {
      // 생년월일을 서버 형식(YYYY-MM-DD)으로 변환
      String birthDateForServer = '';
      if (_selectedBirthDate != null) {
        birthDateForServer =
            '${_selectedBirthDate!.year}-${_selectedBirthDate!.month.toString().padLeft(2, '0')}-${_selectedBirthDate!.day.toString().padLeft(2, '0')}';
      }

      // 아바타 ID 기반으로 성별 결정 (f로 시작하면 female, m으로 시작하면 male)
      final gender = _selectedAvatar.startsWith('f') ? 'female' : 'male';

      if (_isEditMode) {
        // 개별 수정
        final childUpdateDto = ChildUpdateDto(
          name: _nameController.text.trim(),
          birthDate: birthDateForServer,
          gender: gender,
          interestDinosaur: _interestScores.dinosaur,
          interestSpace: _interestScores.space,
          interestAnimals: _interestScores.animals,
          interestMarine: _interestScores.marine,
          interestArt: _interestScores.art,
          interestCrafts: _interestScores.crafts,
          interestHistory: _interestScores.history,
          interestScience: _interestScores.science,
          interestSports: _interestScores.sports,
          selectedAvatar: _selectedAvatar,
          parentNotes: _notesController.text.trim().isNotEmpty
              ? _notesController.text.trim()
              : null,
        );

        await ref
            .read(childProfileNotifierProvider.notifier)
            .updateChild(widget.childProfile!.id!, childUpdateDto, global.uid);

        if (mounted) {
          showToastMessage(context, '${_nameController.text} 정보가 수정되었습니다');
          context.pop();
        }
      } else {
        // 개별 추가
        final childCreateDto = ChildCreateDto(
          uid: global.uid,
          name: _nameController.text.trim(),
          birthDate: birthDateForServer,
          gender: gender,
          interestDinosaur: _interestScores.dinosaur,
          interestSpace: _interestScores.space,
          interestAnimals: _interestScores.animals,
          interestMarine: _interestScores.marine,
          interestArt: _interestScores.art,
          interestCrafts: _interestScores.crafts,
          interestHistory: _interestScores.history,
          interestScience: _interestScores.science,
          interestSports: _interestScores.sports,
          selectedAvatar: _selectedAvatar,
          parentNotes: _notesController.text.trim().isNotEmpty
              ? _notesController.text.trim()
              : null,
        );

        await ref
            .read(childProfileNotifierProvider.notifier)
            .createChild(childCreateDto);

        if (mounted) {
          showToastMessage(context, '${_nameController.text} 정보가 저장되었습니다');

          if (_isMultipleMode) {
            // 연속 등록 모드인 경우 추가 등록 여부 확인
            _showContinueRegistrationDialog();
          } else {
            context.pop();
          }
        }
      }
    } catch (e) {
      debugPrint('자녀 프로필 저장 오류: $e');
      if (mounted) {
        showToastMessage(context, '저장 중 오류가 발생했습니다');
      }
    } finally {
      // 저장 완료 후 플래그 해제
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  /// 모든 관심사 점수가 0.0인지 확인
  bool _areAllInterestsZero(InterestScores scores) {
    return scores.dinosaur == 0.0 &&
        scores.space == 0.0 &&
        scores.animals == 0.0 &&
        scores.marine == 0.0 &&
        scores.art == 0.0 &&
        scores.crafts == 0.0 &&
        scores.history == 0.0 &&
        scores.science == 0.0 &&
        scores.sports == 0.0;
  }

  String _buildTitle() {
    if (_isEditMode) {
      return '자녀 정보 수정';
    } else if (_isMultipleMode) {
      return _registeredChildrenCount == 0 ? '자녀 정보 입력' : '추가 자녀 정보 입력';
    } else {
      return '자녀 정보 입력';
    }
  }

  void _showContinueRegistrationDialog() {
    ContinueRegistrationDialog.show(context, _registeredChildrenCount + 1).then(
      (shouldContinue) {
        if (shouldContinue == true) {
          // 폼 초기화하고 다음 자녀 등록 계속
          _resetForm();
          _updateRegisteredChildrenCount();
        } else {
          // 등록 완료, 화면 닫기
          context.pop();
        }
      },
    );
  }
}

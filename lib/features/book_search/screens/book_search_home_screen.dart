import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../../core/ui/forms/custom_text_form_field.dart';
import '../../../core/services/permission/permission_types.dart';
import '../../../core/ui/dialogs/permission_dialogs.dart';
import '../../common/providers/scroll_controller_provider.dart';
import '../data/models/naver_book_models.dart';
import '../providers/book_search_providers.dart';
import '../widgets/recent_books_section.dart';
import '../widgets/favorite_books_section.dart';
import '../widgets/hot_trend_books_section.dart';
import '../widgets/nearby_library_new_books_section.dart';
import 'book_search_live_screen.dart';
import 'book_detail_screen.dart';
import 'barcode_scan_screen.dart';
import 'book_cover_capture_screen.dart';
import '../../../gen/assets.gen.dart';

class BookSearchHomeScreen extends ConsumerStatefulWidget {
  const BookSearchHomeScreen({super.key});

  static const String routeName = 'book-search-home';

  @override
  ConsumerState<BookSearchHomeScreen> createState() =>
      _BookSearchHomeScreenState();
}

class _BookSearchHomeScreenState extends ConsumerState<BookSearchHomeScreen>
    with TickerProviderStateMixin {
  late final TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final initialQuery = ref.read(bookSearchQueryProvider);
    _controller = TextEditingController(text: initialQuery);

    _controller.addListener(_onQueryChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.removeListener(_onQueryChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 600), () {
      ref.read(bookSearchQueryProvider.notifier).update(_controller.text);
    });
  }

  void _handleBookSelect(NaverBookItemModel book) {
    context.pushNamed(BookDetailScreen.routeName, extra: book);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final scrollController = ref.watch(
      scrollControllerProvider(TabId.bookSearch),
    );

    return Scaffold(
      backgroundColor: theme.color.onSurface,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: CustomScrollView(
          controller: scrollController,
          slivers: [
            _buildAppBar(theme),
            _buildSearchSection(theme),
            _buildSectionSliver(
              theme,
              NearbyLibraryNewBooksSection(onSelect: _handleBookSelect),
            ),
            _buildSectionSliver(
              theme,
              HotTrendBooksSection(onSelect: _handleBookSelect),
            ),
            _buildSectionSliver(
              theme,
              RecentBooksSection(onSelect: _handleBookSelect),
            ),
            _buildSectionSliver(
              theme,
              FavoriteBooksSection(onSelect: _handleBookSelect),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(AppTheme theme) {
    return SliverAppBar(
      floating: false,
      pinned: false,
      snap: false,
      backgroundColor: theme.color.onSurface,
      elevation: 0,
      expandedHeight: 60,
      flexibleSpace: FlexibleSpaceBar(
        background: Padding(
          padding: EdgeInsets.fromLTRB(
            theme.spacing.large,
            MediaQuery.of(context).padding.top + theme.spacing.small,
            theme.spacing.large,
            0,
          ),
          child: Row(
            children: [
              Assets.images.states.cobook.image(
                height: 40,
                fit: BoxFit.contain,
              ),
              SizedBox(width: theme.spacing.xSmall),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '책과 함께',
                    style: theme.typo.headline5.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.color.textPrimary,
                    ),
                  ),
                  Text(
                    '책과 함께 성장하는 우리 아이🎈',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSection(AppTheme theme) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          theme.spacing.large,
          0,
          theme.spacing.large,
          theme.spacing.large,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchField(theme),
            SizedBox(height: theme.spacing.medium),
            _buildActionButtons(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField(AppTheme theme) {
    return GestureDetector(
      onTap: () => context.pushNamed(BookSearchLiveScreen.routeName),
      child: AbsorbPointer(
        child: Stack(
          children: [
            CustomTextFormField(
              controller: _controller,
              hintText: '책 제목/작가명/ISBN을 입력하세요',
              readOnly: true,
            ),
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.only(right: theme.spacing.medium),
                  child: Icon(
                    Icons.search,
                    color: theme.color.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(AppTheme theme) {
    return Row(
      children: [
        Expanded(
          child: Button(
            type: ButtonType.flat,
            text: 'ISBN 스캔',
            pngPath: Assets.images.states.barcodeScanner.path,
            backgroundColor: theme.color.cardBackground,
            borderColor: theme.color.borderColor,
            color: theme.color.textPrimary,
            onPressed: () => _handleBarcodeScan(),
          ),
        ),
        SizedBox(width: theme.spacing.small),
        Expanded(
          child: Button(
            type: ButtonType.flat,
            text: '표지 인식',
            pngPath: Assets.images.states.aiImage.path,
            backgroundColor: theme.color.cardBackground,
            borderColor: theme.color.borderColor,
            color: theme.color.textPrimary,
            onPressed: () => _handleCoverCapture(),
          ),
        ),
      ],
    );
  }

  Future<void> _handleBarcodeScan() async {
    final granted = await requestPermissionWithDialog(
      context: context,
      ref: ref,
      permissionType: AppPermissionType.camera,
    );
    if (granted && mounted) {
      context.pushNamed(BarcodeScanScreen.routeName);
    }
  }

  Future<void> _handleCoverCapture() async {
    final granted = await requestPermissionWithDialog(
      context: context,
      ref: ref,
      permissionType: AppPermissionType.camera,
    );
    if (granted && mounted) {
      context.pushNamed(BookCoverCaptureScreen.routeName);
    }
  }

  Widget _buildSectionSliver(AppTheme theme, Widget child) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          theme.spacing.large,
          0,
          theme.spacing.large,
          theme.spacing.large,
        ),
        child: child,
      ),
    );
  }
}

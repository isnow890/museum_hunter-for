import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/system_ui_overlay.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../auth/providers/child_registration_check_provider.dart';
import '../../auth/providers/global_notifier_provider.dart';
import '../../book_search/providers/nearest_library_provider.dart';
import '../../library/data/local/library_database.dart';
import '../../library/providers/data4_library_provider.dart';
import '../../mypage/providers/child_profile_provider.dart';
import '../../mypage/widgets/child_registration_welcome_dialog.dart';
import '../providers/selected_screen_provider.dart';
import 'widgets/main_dashboard.dart';
import 'widgets/museum_main.dart';
import '../../../features/common/providers/scroll_controller_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  static String get routeName => 'home';

  const HomeScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final ScrollController _homeScrollController;
  late final ScrollController _reservationScrollController;
  ProviderSubscription<AsyncValue<Library?>>? _nearestLibrarySubscription;
  String? _prefetchedLibraryCode;

  @override
  void initState() {
    super.initState();
    _homeScrollController = ref.read(scrollControllerProvider(TabId.home));
    _reservationScrollController =
        ref.read(scrollControllerProvider(TabId.reservation));
    _setupNearestLibraryPrefetch();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkChildRegistrationNeeded();
    });
  }

  void _setupNearestLibraryPrefetch() {
    _nearestLibrarySubscription = ref.listenManual<AsyncValue<Library?>>(
      nearestLibraryProvider,
      (previous, next) => _handleNearestLibrary(next),
    );
    _handleNearestLibrary(ref.read(nearestLibraryProvider));
  }

  void _handleNearestLibrary(AsyncValue<Library?> value) {
    value.whenData((library) {
      if (library == null) return;
      if (_prefetchedLibraryCode == library.code) return;
      _prefetchedLibraryCode = library.code;
      unawaited(
        ref
            .read(
              data4LibraryNewArrivalBooksNotifierProvider(
                libCode: library.code,
              ).future,
            )
            .catchError((_) => null),
      );
    });
  }

  @override
  void dispose() {
    _nearestLibrarySubscription?.close();
    super.dispose();
  }

  void _checkChildRegistrationNeeded() {
    final globalUser = ref.read(globalNotifierProvider);
    if (globalUser == null) return;

    final needsChildRegistration = ref.read(
      childRegistrationCheckNotifierProvider,
    );
    final childProfiles = ref.read(childProfileNotifierProvider);
    final hasChildProfiles = childProfiles.isNotEmpty;

    if (needsChildRegistration || !hasChildProfiles) {
      if (needsChildRegistration) {
        ref
            .read(childRegistrationCheckNotifierProvider.notifier)
            .clearChildRegistrationDialog();
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ChildRegistrationWelcomeDialog.show(context);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedScreen = ref.watch(selectedScreenProvider);
    final theme = ref.watch(themeServiceProvider);

    final overlayStyle = buildSystemUiOverlayStyle(
      brightness: theme.brightness,
      systemNavigationBarColor: theme.color.cardBackground,
    );

    SystemChrome.setSystemUIOverlayStyle(overlayStyle);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: DefaultLayout.noAppBar(
        key: const Key('home_screen'),
        child: _buildScreenContent(selectedScreen),
      ),
    );
  }

  Widget _buildScreenContent(String screenType) {
    return IndexedStack(
      index: screenType == 'reservation' ? 1 : 0,
      children: [
        MainDashboard(scrollController: _homeScrollController),
        MuseumMain(scrollController: _reservationScrollController),
      ],
    );
  }
}

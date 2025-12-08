import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

import '../models/selected_images_model.dart';

import '../theme/theme_provider.dart';
import 'layouts/default_layout.dart';
import 'skeletons/app_skeletonizer.dart';

class CustomImageViewer extends ConsumerStatefulWidget {
  const CustomImageViewer({
    required this.images,
    super.key,
    this.initialIndex = 0,
  });

  final List<SelectedImagesModel> images;
  static String get routeName => 'image_viewer';
  final int initialIndex;

  @override
  ConsumerState<CustomImageViewer> createState() => _CustomImageViewerState();
}

class _CustomImageViewerState extends ConsumerState<CustomImageViewer> {
  late PageController _pageController;
  late int currentIndex;

  bool isVisible = true;
  bool isPreviousVisible = false;
  bool isNextVisible = false;

  void _previousNextVisiblity() {
    setState(() {
      isPreviousVisible = !(widget.images.length == 1 || currentIndex == 0);
      isNextVisible =
          !(widget.images.length == 1 ||
              (currentIndex == widget.images.length - 1));
    });
  }

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: currentIndex);
    _previousNextVisiblity();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DefaultLayout.noAppBar(
        layout: LayoutConfig(
          backgroundColor: Theme.of(context).colorScheme.surface,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            _buildGallery(context),
            _buildPreviousButton(context),
            _buildNextButton(context),
            _buildCloseButton(context),
            _buildPageIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildGallery(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => isVisible = !isVisible),
      child: PhotoViewGallery.builder(
        pageController: _pageController,
        itemCount: widget.images.length,
        onPageChanged: (int index) {
          setState(() {
            currentIndex = index;
            _previousNextVisiblity();
          });
        },
        builder: (context, index) => _buildGalleryPage(index),
        backgroundDecoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
        ),
        loadingBuilder: (context, event) => _buildLoadingIndicator(),
        scaleStateChangedCallback: (state) {},
        scrollPhysics: const BouncingScrollPhysics(),
        allowImplicitScrolling: true,
      ),
    );
  }

  PhotoViewGalleryPageOptions _buildGalleryPage(int index) {
    final image = widget.images[index];
    final ImageProvider imageProvider;

    if (image.storedType == StoredType.uploaded) {
      imageProvider = CachedNetworkImageProvider(image.imagePath!);
    } else {
      imageProvider = FileImage(File(image.imagePath!));
    }

    return PhotoViewGalleryPageOptions(
      imageProvider: imageProvider,
      minScale: PhotoViewComputedScale.contained,
      maxScale: PhotoViewComputedScale.covered * 2,
      initialScale: PhotoViewComputedScale.contained,
      heroAttributes: PhotoViewHeroAttributes(tag: 'image_$index'),
      basePosition: Alignment.center,
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: AppSkeletonizer(
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviousButton(BuildContext context) {
    return _visibilityHelper(
      isVisible: isVisible && isPreviousVisible,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: opacityBorderHelper(
            isCircle: true,
            widget: GestureDetector(
              onTap: () => _pageController.previousPage(
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeIn,
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton(BuildContext context) {
    return _visibilityHelper(
      isVisible: isVisible && isNextVisible,
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: opacityBorderHelper(
            isCircle: true,
            widget: GestureDetector(
              onTap: () => _pageController.nextPage(
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeIn,
              ),
              child: Icon(
                Icons.arrow_forward_ios,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return _visibilityHelper(
      isVisible: isVisible,
      child: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.only(top: 16.0, left: 16.0),
          child: opacityBorderHelper(
            widget: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Icon(
                Icons.arrow_back_ios,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return _visibilityHelper(
      isVisible: isVisible,
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 16.0),
          child: Center(
            child: _CustomNumberIndicatorWidget(
              length: widget.images.length,
              currentPage: currentIndex + 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomNumberIndicatorWidget extends ConsumerWidget {
  const _CustomNumberIndicatorWidget({
    required this.length,
    required this.currentPage,
  });

  final int currentPage;
  final int length;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Column(
      children: [
        if (length > 1)
          opacityBorderHelper(
            widget: Text(
              '$currentPage / $length',
              style: theme.typo.headline6.copyWith(
                color: theme.color.onPrimary,
              ),
            ),
          ),
      ],
    );
  }
}

Container opacityBorderHelper({
  required Widget widget,
  bool? isCircle = false,
}) {
  final isDark =
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
      Brightness.dark;
  var opacity = BoxDecoration(
    color: isDark
        ? Colors.white.withValues(alpha: 0.5)
        : Colors.black.withValues(alpha: 0.5),
  );

  if (isCircle == true) {
    opacity = opacity.copyWith(shape: BoxShape.circle);
  } else {
    opacity = opacity.copyWith(borderRadius: BorderRadius.circular(12));
  }

  return Container(
    decoration: opacity,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
      child: widget,
    ),
  );
}

Visibility _visibilityHelper({required bool isVisible, required Widget child}) {
  return Visibility(
    visible: isVisible,
    maintainAnimation: true,
    maintainState: true,
    child: AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      curve: Curves.fastOutSlowIn,
      opacity: isVisible ? 1 : 0,
      child: child,
    ),
  );
}

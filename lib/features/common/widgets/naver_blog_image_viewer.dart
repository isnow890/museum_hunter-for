import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../core/services/naver/naver_blog_image_provider.dart';

class NaverBlogImageViewer extends ConsumerWidget {
  final String blogUrl;
  final double width;
  final double height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const NaverBlogImageViewer({
    Key? key,
    required this.blogUrl,
    this.width = 300,
    this.height = 200,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageUrlAsync = ref.watch(naverBlogImageUrlProvider(blogUrl));

    return imageUrlAsync.when(
      data: (url) {
        if (url == null || url.isEmpty) {
          if (errorWidget != null) {
            return SizedBox(width: width, height: height, child: errorWidget);
          }
        }
        return CustomCachedNetworkImageWidget(
          imageUrl: url,
          width: width,
          height: height,
          fit: fit,
        );
      },
      loading: () => SizedBox(
        width: width,
        height: height,
        child: placeholder ?? const InlineLoadingIndicator(),
      ),
      error: (_, __) => SizedBox(
        width: width,
        height: height,
        child: errorWidget ?? const SizedBox.shrink(),
      ),
    );
  }
}


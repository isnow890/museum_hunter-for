import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../utils/naver_blog_image_utils.dart';

part 'naver_blog_image_provider.g.dart';

/// Provides the first content image URL for a given Naver blog post URL.
@riverpod
Future<String?> naverBlogImageUrl(Ref ref, String blogUrl) async {
  if (blogUrl.isEmpty) return null;
  return await fetchNaverBlogImage(blogUrl);
}

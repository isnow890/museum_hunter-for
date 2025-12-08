/// 보호된 라우트 경로 상수화
const List<String> protectedRoutes = ['/my_page', '/notification', '/favorite'];

bool isProtectedRoute(String location) {
  return protectedRoutes.any((route) => location.startsWith(route));
}

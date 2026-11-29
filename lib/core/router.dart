import 'package:animeproject/screens/login_page.dart';
import 'package:animeproject/services/auth_service.dart';
import 'package:go_router/go_router.dart';

import '../screens/home_page.dart';
import '../screens/fav_page.dart';

final AuthService _authService = AuthService();
final router = GoRouter(
  initialLocation: "/login",
  refreshListenable: _authService,
  redirect: (context, state) {
    final loggedIn = _authService.isLoggedIn;
    final isLoginPage = state.matchedLocation == '/login';
    if (!loggedIn && !isLoginPage) {
      return '/login';
    }
    if (loggedIn && isLoginPage) {
      return '/home';
    }

    return null;
  },
  routes: [
    GoRoute(path: "/login", builder: (context, state) => const LoginPage()),
    GoRoute(path: "/home", builder: (context, state) => const HomePage()),
    GoRoute(path: "/fav", builder: (context, state) => const FavPage()),
  ],
);

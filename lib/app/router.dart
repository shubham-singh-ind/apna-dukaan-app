import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account/presentation/account_screen.dart';
import '../features/account/presentation/change_password_screen.dart';
import '../features/auth/application/session_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/shops/presentation/shop_form_screen.dart';
import '../features/shops/presentation/shop_home_screen.dart';
import '../features/shops/presentation/shops_list_screen.dart';

/// Routes (see docs/ARCHITECTURE.md §2.3). Auth gating lives only in [redirect].
final routerProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<AsyncValue<Session>>(ref.read(sessionProvider));
  ref.listen(sessionProvider, (_, next) => session.value = next);
  ref.onDispose(session.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: session,
    redirect: (context, state) {
      final s = session.value;
      final loc = state.matchedLocation;
      // Still checking the saved token, or offline at startup → splash.
      if (!s.hasValue) return loc == '/splash' ? null : '/splash';
      if (s.value is! SignedIn) return loc == '/login' ? null : '/login';
      if (loc == '/login' || loc == '/splash') return '/shops';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: '/shops',
        builder: (_, state) => ShopsListScreen(showAll: state.uri.queryParameters['all'] == '1'),
        routes: [GoRoute(path: 'new', builder: (_, _) => const ShopFormScreen())],
      ),
      GoRoute(
        path: '/shop/:id',
        builder: (_, state) => ShopHomeScreen(shopId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'details',
            builder: (_, state) => ShopFormScreen(shopId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/account',
        builder: (_, _) => const AccountScreen(),
        routes: [GoRoute(path: 'password', builder: (_, _) => const ChangePasswordScreen())],
      ),
    ],
  );
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account/presentation/account_screen.dart';
import '../features/account/presentation/change_password_screen.dart';
import '../features/auth/application/session_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/shops/presentation/location_picker_screen.dart';
import '../features/shops/presentation/opening_hours_screen.dart';
import '../features/shops/presentation/photos_screen.dart';
import '../features/shops/presentation/shop_form_screen.dart';
import '../features/shops/presentation/shop_home_screen.dart';
import '../features/shops/presentation/shop_submitted_screen.dart';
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
      // Still checking the saved token, or offline at startup → splash, remembering
      // where the user was going (deep links, browser refresh on web).
      if (!s.hasValue) {
        return loc == '/splash'
            ? null
            : Uri(path: '/splash', queryParameters: {'from': state.uri.toString()}).toString();
      }
      if (s.value is! SignedIn) return loc == '/login' ? null : '/login';
      if (loc == '/splash') {
        final from = state.uri.queryParameters['from'];
        return from != null && from.startsWith('/') && !from.startsWith('/splash') && !from.startsWith('/login')
            ? from
            : '/shops';
      }
      if (loc == '/login') return '/shops';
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
          // `?onboarding=1` = steps 2 and 3 of adding a shop (see ShopFormScreen).
          GoRoute(
            path: 'photos',
            builder: (_, state) => PhotosScreen(
              shopId: state.pathParameters['id']!,
              onboarding: state.uri.queryParameters['onboarding'] == '1',
            ),
          ),
          GoRoute(
            path: 'location',
            builder: (_, state) => LocationPickerScreen(
              shopId: state.pathParameters['id']!,
              onboarding: state.uri.queryParameters['onboarding'] == '1',
            ),
          ),
          GoRoute(
            path: 'hours',
            builder: (_, state) => OpeningHoursScreen(shopId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'submitted',
            builder: (_, state) => ShopSubmittedScreen(shopId: state.pathParameters['id']!),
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

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../shared/widgets/main_navigation.dart';
import '../storage/local_storage.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ValueNotifier<bool>(false);
  ref.listen<AuthState>(
    authControllerProvider,
    (_, __) => notifier.value = !notifier.value,
  );

  return GoRouter(
    initialLocation: '/',
    refreshListenable: notifier,
    redirect: (context, state) async {
      final seenOnboarding = await LocalStorage.instance.hasSeenOnboarding();
      final authed = ref.read(authControllerProvider).isAuthenticated;
      final loc = state.matchedLocation;

      final onAuthRoute =
          loc == '/auth/login' || loc == '/auth/register';

      if (!seenOnboarding) {
        return loc == '/onboarding' ? null : '/onboarding';
      }
      if (!authed) {
        return onAuthRoute ? null : '/auth/login';
      }
      if (loc == '/onboarding' || onAuthRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const MainNavigation(),
      ),
    ],
  );
});
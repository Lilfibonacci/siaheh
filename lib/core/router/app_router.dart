import 'package:go_router/go_router.dart';
import 'package:siaheh/presentation/screens/dashboard_screen.dart';
import 'package:siaheh/presentation/screens/loading_screen.dart';
import 'package:siaheh/presentation/screens/onboarding_screen.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      name: LoadingScreen.routeName,
      builder: (context, state) => const LoadingScreen(),
    ),
    GoRoute(
      path: '/OnboardingScreen',
      name: OnboardingScreen.routeName,
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/DashboardScreen',
      name: DashboardScreen.routeName,
      builder: (context, state) => const DashboardScreen(),
    ),
  ],
);

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_theme.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/domain/repositories/onboarding_repository.dart';
import 'package:siaheh/domain/usecases/onboarding/get_onboarding_completed_usecase.dart';
import 'package:siaheh/domain/usecases/onboarding/set_onboarding_completed_usecase.dart';
import 'package:siaheh/presentation/bloc/onboarding/onboarding_bloc.dart';
import 'package:siaheh/presentation/screens/dashboard_screen.dart';
import 'package:siaheh/presentation/screens/onboarding_screen.dart';

class _FakeOnboardingRepository implements OnboardingRepository {
  _FakeOnboardingRepository({this.storedValue = false});

  bool storedValue;

  @override
  bool isOnboardingCompleted() => storedValue;

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    storedValue = completed;
  }
}

Widget _wrapOnboardingApp({
  required OnboardingBloc bloc,
  required ThemeMode mode,
  bool isReplay = false,
}) {
  final GoRouter router = GoRouter(
    initialLocation: isReplay ? '/settings' : OnboardingScreen.routeName,
    routes: [
      GoRoute(
        path: OnboardingScreen.routeName,
        name: OnboardingScreen.routeName,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: DashboardScreen.routeName,
        name: DashboardScreen.routeName,
        builder: (_, _) => const Scaffold(
          body: Center(child: Text('داشبورد آماده')),
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, _) => Scaffold(
          body: Center(
            child: SiahehPrimaryGlassButton(
              label: 'باز کردن راهنما',
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const OnboardingScreen(isReplay: true),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  return LiquidGlassWidgets.wrap(
    brightnessResolver: Theme.maybeBrightnessOf,
    theme: SiahehGlass.themeData,
    child: BlocProvider.value(
      value: bloc,
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: mode,
        themeAnimationDuration: Duration.zero,
        routerConfig: router,
        builder: (_, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
      ),
    ),
  );
}

void main() {
  group('OnboardingBloc', () {
    test('reads initial completion flag and persists complete/reset transitions', () async {
      final repo = _FakeOnboardingRepository(storedValue: false);
      final bloc = OnboardingBloc(
        getOnboardingCompleted: GetOnboardingCompletedUseCase(repo),
        setOnboardingCompleted: SetOnboardingCompletedUseCase(repo),
      );
      addTearDown(bloc.close);

      expect(bloc.state.isCompleted, isFalse);

      bloc.add(const OnboardingCompleted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.isCompleted, isTrue);
      expect(repo.storedValue, isTrue);

      bloc.add(const OnboardingResetRequested());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.isCompleted, isFalse);
      expect(repo.storedValue, isFalse);
    });
  });

  group('OnboardingScreen interactive walkthrough', () {
    testWidgets(
      'navigates all 5 slides cleanly on compact 360x640 dark mode and completes into dashboard',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final repo = _FakeOnboardingRepository(storedValue: false);
        final bloc = OnboardingBloc(
          getOnboardingCompleted: GetOnboardingCompletedUseCase(repo),
          setOnboardingCompleted: SetOnboardingCompletedUseCase(repo),
        );
        addTearDown(bloc.close);

        await tester.pumpWidget(
          _wrapOnboardingApp(bloc: bloc, mode: ThemeMode.dark),
        );
        await tester.pumpAndSettle();

        expect(find.text('۱ از ۵'), findsOneWidget);
        expect(find.text('پیامک‌های بانکی، ۱۰۰٪ آفلاین'), findsOneWidget);

        // Slide 1 -> 2
        await tester.tap(find.text('بعدی'));
        await tester.pumpAndSettle();
        expect(find.text('۲ از ۵'), findsOneWidget);
        expect(find.text('اقساط، چک‌ها و پول آزاد قابل خرج'), findsOneWidget);

        // Interactive installment preview updates Safe-to-Spend live
        expect(find.text('۶۱٬۹۵۰٬۰۰۰ تومان'), findsOneWidget);
        await tester.tap(find.text('تست پرداخت'));
        await tester.pumpAndSettle();
        expect(find.text('۶۶٬۴۵۰٬۰۰۰ تومان'), findsWidgets);
        expect(find.text('پرداخت شد'), findsOneWidget);

        // Slide 2 -> 3
        await tester.tap(find.text('بعدی'));
        await tester.pumpAndSettle();
        expect(find.text('۳ از ۵'), findsOneWidget);
        expect(find.text('بودجه ماهانه و هشدار ۸۰٪'), findsOneWidget);

        // Check Back button works
        await tester.tap(find.text('قبلی'));
        await tester.pumpAndSettle();
        expect(find.text('۲ از ۵'), findsOneWidget);

        // Forward to Slide 3 -> 4 -> 5
        await tester.tap(find.text('بعدی'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('بعدی'));
        await tester.pumpAndSettle();
        expect(find.text('۴ از ۵'), findsOneWidget);
        expect(find.text('مقایسه ماه‌ها و روند ۶ تا ۱۲ ماهه'), findsOneWidget);

        await tester.tap(find.text('بعدی'));
        await tester.pumpAndSettle();
        expect(find.text('۵ از ۵'), findsOneWidget);
        expect(find.text('ویجت صفحه اصلی و حریم خصوصی'), findsOneWidget);

        // Interactive Privacy Mode preview masks amounts
        await tester.tap(find.byTooltip('تست حریم خصوصی'));
        await tester.pumpAndSettle();
        expect(find.textContaining('•••• تومان'), findsWidgets);

        // Finish walkthrough -> marks OnboardingBloc completed & navigates
        await tester.tap(find.text('شروع استفاده از سیاهه'));
        await tester.pumpAndSettle();

        expect(bloc.state.isCompleted, isTrue);
        expect(repo.storedValue, isTrue);
        expect(find.text('داشبورد آماده'), findsOneWidget);
      },
    );

    testWidgets(
      'skip button finishes onboarding in light mode without overflow',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final repo = _FakeOnboardingRepository(storedValue: false);
        final bloc = OnboardingBloc(
          getOnboardingCompleted: GetOnboardingCompletedUseCase(repo),
          setOnboardingCompleted: SetOnboardingCompletedUseCase(repo),
        );
        addTearDown(bloc.close);

        await tester.pumpWidget(
          _wrapOnboardingApp(bloc: bloc, mode: ThemeMode.light),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('رد کردن'));
        await tester.pumpAndSettle();

        expect(bloc.state.isCompleted, isTrue);
        expect(find.text('داشبورد آماده'), findsOneWidget);
      },
    );

    testWidgets(
      'replay mode uses close button to pop cleanly',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final bloc = OnboardingBloc(initialCompleted: true);
        addTearDown(bloc.close);

        await tester.pumpWidget(
          _wrapOnboardingApp(bloc: bloc, mode: ThemeMode.dark, isReplay: true),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('باز کردن راهنما'));
        await tester.pumpAndSettle();

        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(find.text('بستن'), findsOneWidget);

        await tester.tap(find.text('بستن'));
        await tester.pumpAndSettle();
        expect(find.byType(OnboardingScreen), findsNothing);
      },
    );
  });
}

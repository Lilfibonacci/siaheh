import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/di/injection_container.dart';
import 'package:siaheh/core/router/app_router.dart';
import 'package:siaheh/core/theme/app_theme.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/presentation/bloc/budget/budget_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_bloc.dart';
import 'package:siaheh/presentation/bloc/finance/finance_event.dart';
import 'package:siaheh/presentation/bloc/home_widget/home_widget_bloc.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_bloc.dart';
import 'package:siaheh/presentation/bloc/onboarding/onboarding_bloc.dart';
import 'package:siaheh/presentation/bloc/pro/pro_bloc.dart';
import 'package:siaheh/presentation/bloc/security/security_bloc.dart';
import 'package:siaheh/presentation/bloc/theme/theme_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  await configureDependencies();
  runApp(
    LiquidGlassWidgets.wrap(
      adaptiveQuality: true,
      adaptiveConfig: const GlassAdaptiveScopeConfig(
        frostStep: true,
        targetFrameMs: 16,
      ),
      brightnessResolver: Theme.maybeBrightnessOf,
      theme: SiahehGlass.themeData,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      sl<FinanceBloc>().add(const FinanceStarted());
      sl<BudgetBloc>().add(const BudgetStarted());
      sl<ObligationBloc>().add(const ObligationStarted());
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<FinanceBloc>()),
        BlocProvider.value(value: sl<ThemeBloc>()),
        BlocProvider.value(value: sl<SecurityBloc>()),
        BlocProvider.value(value: sl<BudgetBloc>()),
        BlocProvider.value(value: sl<ObligationBloc>()),
        BlocProvider.value(value: sl<HomeWidgetBloc>()),
        BlocProvider.value(value: sl<OnboardingBloc>()),
        BlocProvider.value(value: sl<ProBloc>()),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) => MaterialApp.router(
          title: 'siaheh',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeState.mode,
          themeAnimationDuration: Duration.zero,
          routerConfig: appRouter,
          builder: (context, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
        ),
      ),
    );
  }
}

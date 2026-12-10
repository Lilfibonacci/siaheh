import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:siaheh/core/theme/app_theme.dart';
import 'package:siaheh/core/theme/siaheh_glass.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';
import 'package:siaheh/domain/entities/pro_purchase_result.dart';
import 'package:siaheh/domain/repositories/pro_repository.dart';
import 'package:siaheh/domain/usecases/pro/get_pro_entitlement_usecase.dart';
import 'package:siaheh/domain/usecases/pro/purchase_pro_usecase.dart';
import 'package:siaheh/domain/usecases/pro/restore_pro_purchases_usecase.dart';
import 'package:siaheh/domain/usecases/pro/set_debug_pro_override_usecase.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_bloc.dart';
import 'package:siaheh/presentation/bloc/pro/pro_bloc.dart';
import 'package:siaheh/presentation/widgets/add_obligation_sheet.dart';
import 'package:siaheh/presentation/widgets/pro_paywall_sheet.dart';

class _FakeProRepository implements ProRepository {
  ProEntitlement stored = ProEntitlement.free;
  ProPurchaseStatus nextPurchaseStatus = ProPurchaseStatus.purchased;
  ProPurchaseStatus nextRestoreStatus = ProPurchaseStatus.restored;

  @override
  ProEntitlement getEntitlement() => stored;

  @override
  Future<ProPurchaseResult> purchase(ProPlan plan) async {
    if (nextPurchaseStatus == ProPurchaseStatus.purchased) {
      stored = ProEntitlement(
        isPro: true,
        plan: plan,
        source: ProActivationSource.bazaar,
        activatedAt: DateTime(2026, 9, 1),
      );
      return ProPurchaseResult(
        status: ProPurchaseStatus.purchased,
        entitlement: stored,
      );
    }
    return ProPurchaseResult(
      status: nextPurchaseStatus,
      entitlement: ProEntitlement.free,
      message: 'تست عدم دسترسی مارکت',
    );
  }

  @override
  Future<ProPurchaseResult> restorePurchases() async {
    if (nextRestoreStatus == ProPurchaseStatus.restored) {
      stored = ProEntitlement(
        isPro: true,
        plan: ProPlan.lifetime,
        source: ProActivationSource.myket,
        activatedAt: DateTime(2026, 8, 1),
      );
      return ProPurchaseResult(
        status: ProPurchaseStatus.restored,
        entitlement: stored,
      );
    }
    return ProPurchaseResult(
      status: nextRestoreStatus,
      entitlement: ProEntitlement.free,
    );
  }

  @override
  Future<ProEntitlement> setDebugOverride(ProPlan? plan) async {
    stored = plan == null
        ? ProEntitlement.free
        : ProEntitlement(
            isPro: true,
            plan: plan,
            source: ProActivationSource.debugPreview,
            activatedAt: DateTime(2026, 9, 1),
          );
    return stored;
  }
}

void main() {
  group('ProEntitlement domain rules', () {
    test('enforces free limit of 2 single obligations and checks expiry', () {
      const free = ProEntitlement.free;
      expect(free.isActive, isFalse);
      expect(free.hasAccess(ProFeature.monthlyComparison), isFalse);
      expect(
        free.canCreateObligations(currentUnpaidCount: 0, newCount: 1),
        isTrue,
      );
      expect(
        free.canCreateObligations(currentUnpaidCount: 1, newCount: 1),
        isTrue,
      );
      expect(
        free.canCreateObligations(currentUnpaidCount: 2, newCount: 1),
        isFalse,
      );
      expect(
        free.canCreateObligations(currentUnpaidCount: 0, newCount: 6),
        isFalse,
      );

      final annual = ProEntitlement(
        isPro: true,
        plan: ProPlan.annual,
        source: ProActivationSource.bazaar,
        activatedAt: DateTime(2026, 1, 1),
        expiresAt: DateTime(2027, 1, 1),
      );
      expect(annual.isActiveAt(DateTime(2026, 6, 1)), isTrue);
      expect(annual.isActiveAt(DateTime(2027, 2, 1)), isFalse);
      expect(
        annual.canCreateObligations(
          currentUnpaidCount: 10,
          newCount: 12,
          now: DateTime(2026, 6, 1),
        ),
        isTrue,
      );
    });
  });

  group('ProBloc', () {
    test('handles purchase, restore, debug override, and feedback clear', () async {
      final repo = _FakeProRepository();
      final bloc = ProBloc(
        getEntitlement: GetProEntitlementUseCase(repo),
        purchasePro: PurchaseProUseCase(repo),
        restorePurchases: RestoreProPurchasesUseCase(repo),
        setDebugOverride: SetDebugProOverrideUseCase(repo),
      );
      addTearDown(bloc.close);

      expect(bloc.state.isPro, isFalse);

      bloc.add(const ProPurchaseRequested(ProPlan.annual));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.isPro, isTrue);
      expect(bloc.state.entitlement.plan, ProPlan.annual);
      expect(bloc.state.feedbackMessage, isNotEmpty);

      bloc.add(const ProDebugOverrideRequested(null));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.isPro, isFalse);

      bloc.add(const ProRestoreRequested());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.isPro, isTrue);
      expect(bloc.state.entitlement.plan, ProPlan.lifetime);

      bloc.add(const ProFeedbackCleared());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.feedbackMessage, isNull);
    });
  });

  group('ProPaywallSheet & Obligation Freemium gating UI', () {
    testWidgets(
      'ProPaywallSheet renders cleanly on 360x640 dark & light and debug toggle activates Pro',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final repo = _FakeProRepository()
          ..nextPurchaseStatus = ProPurchaseStatus.storeUnavailable;
        final proBloc = ProBloc(
          getEntitlement: GetProEntitlementUseCase(repo),
          purchasePro: PurchaseProUseCase(repo),
          restorePurchases: RestoreProPurchasesUseCase(repo),
          setDebugOverride: SetDebugProOverrideUseCase(repo),
        );
        addTearDown(proBloc.close);

        await tester.pumpWidget(
          LiquidGlassWidgets.wrap(
            brightnessResolver: Theme.maybeBrightnessOf,
            theme: SiahehGlass.themeData,
            child: BlocProvider.value(
              value: proBloc,
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: ThemeMode.dark,
                builder: (_, child) => Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
                home: Builder(
                  builder: (context) => Scaffold(
                    body: Center(
                      child: SiahehPrimaryGlassButton(
                        label: 'باز کردن شیت پرو',
                        onTap: () => showProPaywallSheet(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('باز کردن شیت پرو'));
        await tester.pumpAndSettle();

        expect(find.text('سیاهه پرو'), findsOneWidget);
        expect(find.text('اشتراک سالانه'), findsOneWidget);
        expect(find.text('نسخه دائمی'), findsOneWidget);

        await tester.tap(find.text('اشتراک سالانه'));
        await tester.pumpAndSettle();

        // Store unavailable feedback shows inline inside the sheet
        await tester.tap(find.text('فعال‌سازی سیاهه پرو'));
        await tester.pumpAndSettle();
        expect(find.text('تست عدم دسترسی مارکت'), findsOneWidget);

        // Debug preview toggle activates Pro live
        await tester.ensureVisible(find.text('تست پرو'));
        await tester.tap(find.text('تست پرو'));
        await tester.pumpAndSettle();
        expect(proBloc.state.isPro, isTrue);
        expect(find.text('سیاهه پرو فعال است'), findsOneWidget);
      },
    );

    testWidgets(
      'AddObligationSheet gates 6-month series and 3rd unpaid commitment behind ProPaywallSheet',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final now = DateTime.now();
        final obligationBloc = ObligationBloc(
          initialObligations: [
            FinancialObligation(
              id: 'f1',
              title: 'قسط اول',
              kind: ObligationKind.installment,
              amountRial: 10000000,
              dueDate: now,
              createdAt: now,
            ),
            FinancialObligation(
              id: 'f2',
              title: 'چک دوم',
              kind: ObligationKind.cheque,
              amountRial: 20000000,
              dueDate: now.add(const Duration(days: 2)),
              createdAt: now,
            ),
          ],
        );
        final proBloc = ProBloc(initialEntitlement: ProEntitlement.free);
        addTearDown(() async {
          await obligationBloc.close();
          await proBloc.close();
        });

        await tester.pumpWidget(
          LiquidGlassWidgets.wrap(
            brightnessResolver: Theme.maybeBrightnessOf,
            theme: SiahehGlass.themeData,
            child: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: obligationBloc),
                BlocProvider.value(value: proBloc),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: ThemeMode.dark,
                builder: (_, child) => Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
                home: Builder(
                  builder: (context) => Scaffold(
                    body: Center(
                      child: SiahehPrimaryGlassButton(
                        label: 'افزودن تعهد',
                        onTap: () => showAddObligationSheet(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('افزودن تعهد'));
        await tester.pumpAndSettle();

        // Tapping multi-month preset ('۶ قسط') opens ProPaywallSheet
        await tester.ensureVisible(find.text('۶ قسط'));
        await tester.tap(find.text('۶ قسط'));
        await tester.pumpAndSettle();
        expect(find.text('سیاهه پرو'), findsOneWidget);

        await tester.tap(find.byTooltip('بستن').last);
        await tester.pumpAndSettle();

        // Trying to save a 3rd obligation also opens ProPaywallSheet
        final fields = find.byType(EditableText);
        await tester.enterText(fields.at(0), 'قسط سوم');
        await tester.enterText(fields.at(1), '۱٬۰۰۰٬۰۰۰');
        await tester.pumpAndSettle();

        await tester.tap(find.text('ذخیره تعهد'));
        await tester.pumpAndSettle();
        expect(find.text('سیاهه پرو'), findsOneWidget);
        expect(obligationBloc.state.obligations, hasLength(2));
      },
    );
  });
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';
import 'package:siaheh/domain/entities/pro_purchase_result.dart';
import 'package:siaheh/domain/usecases/pro/get_pro_entitlement_usecase.dart';
import 'package:siaheh/domain/usecases/pro/purchase_pro_usecase.dart';
import 'package:siaheh/domain/usecases/pro/restore_pro_purchases_usecase.dart';
import 'package:siaheh/domain/usecases/pro/set_debug_pro_override_usecase.dart';
import 'package:siaheh/domain/usecases/usecase.dart';
import 'package:siaheh/presentation/bloc/pro/pro_event.dart';
import 'package:siaheh/presentation/bloc/pro/pro_state.dart';

export 'pro_event.dart';
export 'pro_state.dart';

/// Standard [Bloc] managing Siaheh Pro entitlement, market purchases, and
/// Freemium feature checks.
class ProBloc extends Bloc<ProEvent, ProState> {
  ProBloc({
    GetProEntitlementUseCase? getEntitlement,
    this._purchasePro,
    this._restorePurchases,
    this._setDebugOverride,
    ProEntitlement? initialEntitlement,
  }) : super(
         ProState(
           entitlement:
               initialEntitlement ??
               (getEntitlement?.call(const NoParams()) ?? ProEntitlement.free),
         ),
       ) {
    on<ProPurchaseRequested>(_onPurchaseRequested);
    on<ProRestoreRequested>(_onRestoreRequested);
    on<ProDebugOverrideRequested>(_onDebugOverrideRequested);
    on<ProFeedbackCleared>(_onFeedbackCleared);
  }

  final PurchaseProUseCase? _purchasePro;
  final RestoreProPurchasesUseCase? _restorePurchases;
  final SetDebugProOverrideUseCase? _setDebugOverride;

  Future<void> _onPurchaseRequested(
    ProPurchaseRequested event,
    Emitter<ProState> emit,
  ) async {
    if (state.isBusy) return;
    final purchase = _purchasePro;
    if (purchase == null) {
      emit(
        state.copyWith(
          feedbackMessage: 'درگاه پرداخت در این محیط فعال نیست',
          feedbackVersion: state.feedbackVersion + 1,
        ),
      );
      return;
    }

    emit(state.copyWith(isBusy: true, clearFeedback: true));
    final ProPurchaseResult result = await purchase(event.plan);
    final String msg = switch (result.status) {
      ProPurchaseStatus.purchased => 'سیاهه پرو با موفقیت فعال شد',
      ProPurchaseStatus.restored => 'خرید قبلی شما بازیابی و فعال شد',
      ProPurchaseStatus.cancelled => 'فرآیند خرید لغو شد',
      ProPurchaseStatus.storeUnavailable =>
        result.message ?? 'درگاه پرداخت بازار/مایکت هنوز پیکربندی نشده است',
      ProPurchaseStatus.error =>
        result.message ?? 'خطا در برقراری ارتباط با فروشگاه',
    };

    emit(
      state.copyWith(
        isBusy: false,
        entitlement: result.entitlement.isActive
            ? result.entitlement
            : state.entitlement,
        feedbackMessage: msg,
        feedbackVersion: state.feedbackVersion + 1,
      ),
    );
  }

  Future<void> _onRestoreRequested(
    ProRestoreRequested event,
    Emitter<ProState> emit,
  ) async {
    if (state.isBusy) return;
    final restore = _restorePurchases;
    if (restore == null) {
      emit(
        state.copyWith(
          feedbackMessage: 'درگاه پرداخت در این محیط فعال نیست',
          feedbackVersion: state.feedbackVersion + 1,
        ),
      );
      return;
    }

    emit(state.copyWith(isBusy: true, clearFeedback: true));
    final ProPurchaseResult result = await restore(const NoParams());
    final String msg = switch (result.status) {
      ProPurchaseStatus.purchased ||
      ProPurchaseStatus.restored => 'نسخه پرو با موفقیت بازیابی شد',
      ProPurchaseStatus.cancelled => 'بازیابی لغو شد',
      ProPurchaseStatus.storeUnavailable =>
        result.message ?? 'درگاه پرداخت بازار/مایکت هنوز پیکربندی نشده است',
      ProPurchaseStatus.error => result.message ?? 'خطا در بازیابی خرید قبلی',
    };

    emit(
      state.copyWith(
        isBusy: false,
        entitlement: result.entitlement.isActive
            ? result.entitlement
            : state.entitlement,
        feedbackMessage: msg,
        feedbackVersion: state.feedbackVersion + 1,
      ),
    );
  }

  Future<void> _onDebugOverrideRequested(
    ProDebugOverrideRequested event,
    Emitter<ProState> emit,
  ) async {
    final ProEntitlement next;
    final override = _setDebugOverride;
    if (override != null) {
      next = await override(event.plan);
    } else if (event.plan == null) {
      next = ProEntitlement.free;
    } else {
      final DateTime now = DateTime.now();
      next = ProEntitlement(
        isPro: true,
        plan: event.plan,
        source: ProActivationSource.debugPreview,
        activatedAt: now,
        expiresAt: event.plan == ProPlan.annual
            ? now.add(const Duration(days: 365))
            : null,
      );
    }

    emit(
      state.copyWith(
        entitlement: next,
        feedbackMessage: next.isActive
            ? 'حالت تست سیاهه پرو فعال شد'
            : 'حالت تست سیاهه پرو غیرفعال شد',
        feedbackVersion: state.feedbackVersion + 1,
      ),
    );
  }

  void _onFeedbackCleared(
    ProFeedbackCleared event,
    Emitter<ProState> emit,
  ) {
    emit(state.copyWith(clearFeedback: true));
  }
}

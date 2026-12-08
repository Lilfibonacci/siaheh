import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';
import 'package:siaheh/domain/usecases/obligation/delete_obligation_group_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/delete_obligation_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/get_obligations_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/save_obligations_usecase.dart';
import 'package:siaheh/domain/usecases/obligation/sync_obligation_reminders_usecase.dart';
import 'package:siaheh/domain/usecases/usecase.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_event.dart';
import 'package:siaheh/presentation/bloc/obligation/obligation_state.dart';

export 'obligation_event.dart';
export 'obligation_state.dart';

/// Standard [Bloc] managing offline loan installments, cheques, local
/// scheduled reminders, and Safe-to-Spend calculations.
class ObligationBloc extends Bloc<ObligationEvent, ObligationState> {
  ObligationBloc({
    this._getObligations,
    this._saveObligations,
    this._deleteObligation,
    this._deleteObligationGroup,
    this._syncReminders,
    List<FinancialObligation> initialObligations = const [],
  }) : super(ObligationState(obligations: _sorted(initialObligations))) {
    on<ObligationStarted>(_onStarted);
    on<ObligationsSaved>(_onSaved);
    on<ObligationPaidToggled>(_onPaidToggled);
    on<ObligationDeleted>(_onDeleted);
    on<ObligationGroupDeleted>(_onGroupDeleted);
  }

  final GetObligationsUseCase? _getObligations;
  final SaveObligationsUseCase? _saveObligations;
  final DeleteObligationUseCase? _deleteObligation;
  final DeleteObligationGroupUseCase? _deleteObligationGroup;
  final SyncObligationRemindersUseCase? _syncReminders;

  static List<FinancialObligation> _sorted(
    Iterable<FinancialObligation> items,
  ) {
    final list = List<FinancialObligation>.of(items)
      ..sort((a, b) {
        if (a.isPaid != b.isPaid) {
          return a.isPaid ? 1 : -1;
        }
        return a.dueDate.compareTo(b.dueDate);
      });
    return List<FinancialObligation>.unmodifiable(list);
  }

  Future<void> _onStarted(
    ObligationStarted event,
    Emitter<ObligationState> emit,
  ) async {
    final getObligations = _getObligations;
    if (getObligations == null) return;

    emit(state.copyWith(isLoading: true, clearError: true));
    final result = await getObligations(const NoParams());
    await result.fold(
      (failure) async => emit(
        state.copyWith(isLoading: false, errorMessage: failure.message),
      ),
      (items) async {
        final sorted = _sorted(items);
        emit(
          state.copyWith(
            obligations: sorted,
            isLoading: false,
            clearError: true,
          ),
        );
        await _syncReminders?.call(sorted);
      },
    );
  }

  Future<void> _onSaved(
    ObligationsSaved event,
    Emitter<ObligationState> emit,
  ) async {
    if (event.items.isEmpty) return;

    final saveObligations = _saveObligations;
    if (saveObligations != null) {
      final result = await saveObligations(event.items);
      final failed = result.fold<String?>((f) => f.message, (_) => null);
      if (failed != null) {
        emit(state.copyWith(errorMessage: failed));
        return;
      }
    }

    final Map<String, FinancialObligation> byId = {
      for (final existing in state.obligations) existing.id: existing,
      for (final saved in event.items) saved.id: saved,
    };
    final updated = _sorted(byId.values);
    emit(state.copyWith(obligations: updated, clearError: true));
    await _syncReminders?.call(updated);
  }

  Future<void> _onPaidToggled(
    ObligationPaidToggled event,
    Emitter<ObligationState> emit,
  ) async {
    final int idx = state.obligations.indexWhere((o) => o.id == event.id);
    if (idx < 0) return;

    final FinancialObligation target = state.obligations[idx];
    final FinancialObligation updatedItem = target.copyWith(
      isPaid: event.isPaid,
      paidAt: event.isPaid ? DateTime.now() : null,
      clearPaidAt: !event.isPaid,
      linkedTransactionId: event.isPaid ? event.linkedTransactionId : null,
      clearLinkedTransactionId: !event.isPaid,
    );

    final saveObligations = _saveObligations;
    if (saveObligations != null) {
      final result = await saveObligations([updatedItem]);
      final failed = result.fold<String?>((f) => f.message, (_) => null);
      if (failed != null) {
        emit(state.copyWith(errorMessage: failed));
        return;
      }
    }

    final list = List<FinancialObligation>.of(state.obligations);
    list[idx] = updatedItem;
    final sorted = _sorted(list);
    emit(state.copyWith(obligations: sorted, clearError: true));
    await _syncReminders?.call(sorted);
  }

  Future<void> _onDeleted(
    ObligationDeleted event,
    Emitter<ObligationState> emit,
  ) async {
    final deleteObligation = _deleteObligation;
    if (deleteObligation != null) {
      final result = await deleteObligation(event.id);
      final failed = result.fold<String?>((f) => f.message, (_) => null);
      if (failed != null) {
        emit(state.copyWith(errorMessage: failed));
        return;
      }
    }

    final remaining = _sorted(
      state.obligations.where((o) => o.id != event.id),
    );
    emit(state.copyWith(obligations: remaining, clearError: true));
    await _syncReminders?.call(remaining);
  }

  Future<void> _onGroupDeleted(
    ObligationGroupDeleted event,
    Emitter<ObligationState> emit,
  ) async {
    final deleteGroup = _deleteObligationGroup;
    if (deleteGroup != null) {
      final result = await deleteGroup(event.groupId);
      final failed = result.fold<String?>((f) => f.message, (_) => null);
      if (failed != null) {
        emit(state.copyWith(errorMessage: failed));
        return;
      }
    }

    final remaining = _sorted(
      state.obligations.where((o) => o.groupId != event.groupId),
    );
    emit(state.copyWith(obligations: remaining, clearError: true));
    await _syncReminders?.call(remaining);
  }
}

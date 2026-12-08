import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:siaheh/domain/usecases/widget/request_pin_home_widget_usecase.dart';
import 'package:siaheh/domain/usecases/widget/sync_home_widget_usecase.dart';
import 'package:siaheh/presentation/bloc/home_widget/home_widget_event.dart';
import 'package:siaheh/presentation/bloc/home_widget/home_widget_state.dart';

export 'home_widget_event.dart';
export 'home_widget_state.dart';

/// Standard [Bloc] coordinating Android Home Screen widget state synchronization
/// and user pin-to-launcher requests.
class HomeWidgetBloc extends Bloc<HomeWidgetEvent, HomeWidgetState> {
  HomeWidgetBloc({
    this._syncHomeWidget,
    this._requestPinHomeWidget,
  }) : super(const HomeWidgetState()) {
    on<HomeWidgetSyncRequested>(_onSyncRequested);
    on<HomeWidgetPinRequested>(_onPinRequested);
    on<HomeWidgetFeedbackCleared>(_onFeedbackCleared);
  }

  final SyncHomeWidgetUseCase? _syncHomeWidget;
  final RequestPinHomeWidgetUseCase? _requestPinHomeWidget;

  Future<void> _onSyncRequested(
    HomeWidgetSyncRequested event,
    Emitter<HomeWidgetState> emit,
  ) async {
    if (state.lastSnapshot == event.snapshot) return;
    emit(state.copyWith(lastSnapshot: event.snapshot));
    await _syncHomeWidget?.call(event.snapshot);
  }

  Future<void> _onPinRequested(
    HomeWidgetPinRequested event,
    Emitter<HomeWidgetState> emit,
  ) async {
    final bool supported = await _requestPinHomeWidget?.call() ?? false;
    emit(
      state.copyWith(
        feedbackMessage: supported
            ? 'درخواست افزودن ویجت سیاهه به صفحه اصلی ارسال شد'
            : 'برای افزودن ویجت، روی صفحه اصلی گوشی نگه دارید و بخش ویجت‌ها (Siaheh) را انتخاب کنید',
        feedbackVersion: state.feedbackVersion + 1,
      ),
    );
  }

  void _onFeedbackCleared(
    HomeWidgetFeedbackCleared event,
    Emitter<HomeWidgetState> emit,
  ) {
    emit(state.copyWith(clearFeedback: true));
  }
}

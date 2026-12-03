import 'package:flutter_test/flutter_test.dart';
import 'package:siaheh/domain/repositories/security_repository.dart';
import 'package:siaheh/domain/usecases/security/authenticate_user_usecase.dart';
import 'package:siaheh/domain/usecases/security/can_authenticate_usecase.dart';
import 'package:siaheh/domain/usecases/security/get_app_lock_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/security/get_privacy_mode_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/security/set_app_lock_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/security/set_privacy_mode_enabled_usecase.dart';
import 'package:siaheh/presentation/bloc/security/security_bloc.dart';

class _FakeSecurityRepository implements SecurityRepository {
  _FakeSecurityRepository({
    this.enabled = false,
    this.privacyEnabled = false,
    this.supported = true,
    this.authResult = true,
  });

  bool enabled;
  bool privacyEnabled;
  bool supported;
  bool authResult;
  int authCalls = 0;

  @override
  bool isAppLockEnabled() => enabled;

  @override
  Future<void> setAppLockEnabled(bool value) async {
    enabled = value;
  }

  @override
  bool isPrivacyModeEnabled() => privacyEnabled;

  @override
  Future<void> setPrivacyModeEnabled(bool value) async {
    privacyEnabled = value;
  }

  @override
  Future<bool> canAuthenticate() async => supported;

  @override
  Future<bool> authenticate({required String localizedReason}) async {
    authCalls++;
    return authResult;
  }
}

SecurityBloc _createSecurityBloc(SecurityRepository repo) => SecurityBloc(
  getAppLockEnabled: GetAppLockEnabledUseCase(repo),
  setAppLockEnabled: SetAppLockEnabledUseCase(repo),
  getPrivacyModeEnabled: GetPrivacyModeEnabledUseCase(repo),
  setPrivacyModeEnabled: SetPrivacyModeEnabledUseCase(repo),
  canAuthenticate: CanAuthenticateUseCase(repo),
  authenticateUser: AuthenticateUserUseCase(repo),
);

void main() {
  test('starts locked and unlocks automatically when enabled and authenticated', () async {
    final repo = _FakeSecurityRepository(enabled: true, authResult: true);
    final bloc = _createSecurityBloc(repo);

    expect(bloc.state.isEnabled, isTrue);
    expect(bloc.state.isLocked, isTrue);

    bloc.add(const SecurityStarted());
    await Future<void>.delayed(Duration.zero);

    expect(repo.authCalls, 1);
    expect(bloc.state.isLocked, isFalse);

    await bloc.close();
  });

  test('stays locked with error feedback when authentication fails', () async {
    final repo = _FakeSecurityRepository(enabled: true, authResult: false);
    final bloc = _createSecurityBloc(repo);

    bloc.add(const SecurityStarted());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.isLocked, isTrue);
    expect(bloc.state.feedbackIsError, isTrue);
    expect(bloc.state.feedbackMessage, isNotNull);

    repo.authResult = true;
    bloc.add(const SecurityUnlockRequested());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.isLocked, isFalse);
    expect(bloc.state.feedbackMessage, isNull);

    await bloc.close();
  });

  test('locks on pause and re-authenticates on resume when enabled', () async {
    final repo = _FakeSecurityRepository(enabled: true, authResult: true);
    final bloc = _createSecurityBloc(repo);

    bloc.add(const SecurityStarted());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.isLocked, isFalse);

    bloc.add(const SecurityAppPaused());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.isLocked, isTrue);

    bloc.add(const SecurityAppResumed());
    await Future<void>.delayed(Duration.zero);
    expect(repo.authCalls, 2);
    expect(bloc.state.isLocked, isFalse);

    await bloc.close();
  });

  test('ignores pause when app lock is disabled', () async {
    final repo = _FakeSecurityRepository(enabled: false);
    final bloc = _createSecurityBloc(repo);

    expect(bloc.state.isEnabled, isFalse);
    expect(bloc.state.isLocked, isFalse);

    bloc.add(const SecurityAppPaused());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.isLocked, isFalse);

    await bloc.close();
  });

  test('toggle enables/disables app lock with authentication and handles unsupported device', () async {
    final unsupportedRepo = _FakeSecurityRepository(
      enabled: false,
      supported: false,
    );
    final unsupportedBloc = _createSecurityBloc(unsupportedRepo);

    unsupportedBloc.add(const SecurityLockToggled());
    await Future<void>.delayed(Duration.zero);

    expect(unsupportedBloc.state.isEnabled, isFalse);
    expect(unsupportedBloc.state.isSupported, isFalse);
    expect(unsupportedBloc.state.feedbackIsError, isTrue);
    await unsupportedBloc.close();

    final repo = _FakeSecurityRepository(enabled: false, supported: true);
    final bloc = _createSecurityBloc(repo);

    bloc.add(const SecurityLockToggled());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.isEnabled, isTrue);
    expect(repo.enabled, isTrue);

    bloc.add(const SecurityLockToggled());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.isEnabled, isFalse);
    expect(repo.enabled, isFalse);

    await bloc.close();
  });

  test('loads initial privacy mode and toggles with persistence', () async {
    final repo = _FakeSecurityRepository(privacyEnabled: true);
    final bloc = _createSecurityBloc(repo);

    expect(bloc.state.privacyModeEnabled, isTrue);

    bloc.add(const SecurityPrivacyModeToggled());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.privacyModeEnabled, isFalse);
    expect(repo.privacyEnabled, isFalse);

    bloc.add(const SecurityPrivacyModeToggled());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.privacyModeEnabled, isTrue);
    expect(repo.privacyEnabled, isTrue);

    await bloc.close();
  });
}

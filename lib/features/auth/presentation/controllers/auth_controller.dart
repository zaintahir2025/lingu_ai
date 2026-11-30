import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/storage/onboarding_storage.dart';

enum AuthStatus { initial, unauthenticated, authenticating, authenticated }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? loginError;
  final String? registerError;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.loginError,
    this.registerError,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? loginError,
    String? registerError,
    String? errorMessage,
    bool clearUser = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      loginError: loginError,
      registerError: registerError,
      errorMessage: errorMessage,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final TokenStorage _tokenStorage;
  final Ref _ref;

  AuthController(this._repository, this._tokenStorage, this._ref)
      : super(const AuthState()) {
    _init();
  }

  User _buildLocalLearner() {
    final onboarding = _ref.read(onboardingStorageProvider);
    return User(
      id: 'local-learner',
      email: 'learner@linguai.app',
      name: 'Learner',
      username: 'Learner',
      role: 'student',
      targetLanguage: onboarding.targetLanguage,
      knowledgeLevel: onboarding.hasCompletedOnboarding ? 'beginner' : null,
    );
  }

  Future<void> _init() async {
    try {
      final user = await _repository.getCurrentUser();
      state = state.copyWith(status: AuthStatus.authenticated, user: user);
    } catch (_) {
      await _tokenStorage.clearTokens();
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: _buildLocalLearner(),
      );
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clearTokens();
    try {
      await _repository.logout();
    } catch (_) {}
    state = state.copyWith(
      status: AuthStatus.authenticated,
      user: _buildLocalLearner(),
    );
  }

  void updateUser(User updatedUser) {
    state = state.copyWith(user: updatedUser);
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  return AuthController(repo, tokenStorage, ref);
});

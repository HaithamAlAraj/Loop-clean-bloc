import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loop_clean/core/services/auth_storage.dart';
import 'package:loop_clean/core/services/navigation_service.dart';
import 'package:loop_clean/features/auth/domain/usecases/check_token.dart';
import 'package:loop_clean/features/auth/domain/usecases/login.dart';
import 'package:loop_clean/features/auth/domain/usecases/logout.dart';
import 'package:loop_clean/features/auth/domain/usecases/register.dart';
import 'package:loop_clean/features/auth/presentation/pages/login_screen.dart';
import '../../../../core/common/domain/entities/user.dart';
part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final CheckTokenUseCase _checkTokenUseCase;
  final LogoutUseCase _logoutUseCase;
  final NavigationService _navigationService;

  AuthBloc({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required CheckTokenUseCase checkTokenUseCase,
    required LogoutUseCase logoutUseCase,
    required NavigationService navigationService,
  }) : _loginUseCase = loginUseCase,
       _registerUseCase = registerUseCase,
       _checkTokenUseCase = checkTokenUseCase,
       _logoutUseCase = logoutUseCase,
       _navigationService = navigationService,
       super(AuthInitial()) {
    on<AuthEvent>((_, emit) => emit(AuthLoading()));
    on<CheckAuthEvent>(_onCheckAuth);
    on<LoginSubmitted>(_onLogin);
    on<SignupSubmitted>(_onSignup);
    on<LogoutRequested>(_onLogout);
  }

  Future<void> _onCheckAuth(
    CheckAuthEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final token = await AuthStorage.getAccessToken();
      if (token == null) {
        emit(AuthFailure('No access token found.'));
        return;
      }
      final user = await _checkTokenUseCase.call();
      if (user != null) {
        emit(AuthSuccess(user));
      } else {
        emit(AuthFailure('Invalid access token.'));
      }
    } catch (e) {
      emit(AuthFailure('Failed to check authentication status.'));
    }
  }

  Future<void> _onLogin(LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _loginUseCase.call(event.email, event.password);
      emit(AuthSuccess(user));
    } catch (e) {
      emit(AuthFailure('Failed to login.'));
      _navigationService.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> _onSignup(SignupSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _registerUseCase.call(
        email: event.email,
        firstName: event.firstName,
        lastName: event.lastName,
        phone: event.phone,
        gender: event.gender,
        password: event.password,
      );
      emit(AuthFailure('Failed to create account.'));
      _navigationService.snackbar('Success', 'Account created! Please log in.');
      _navigationService.offAll(const LoginScreen());
    } catch (e) {
      emit(AuthFailure('Failed to create account.'));
      _navigationService.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    await _logoutUseCase.call();
    emit(AuthFailure('You have been logged out.'));
    _navigationService.offAll(const LoginScreen());
  }
}

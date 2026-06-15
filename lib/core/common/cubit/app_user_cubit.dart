import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/entities/user.dart';

class AppUserState {
  final User? user;
  const AppUserState({this.user});
}

class AppUserCubit extends Cubit<AppUserState> {
  AppUserCubit() : super(const AppUserState());

  User? get currentUser => state.user;

  void setUser(User user) => emit(AppUserState(user: user));

  void updateUser(User user) => emit(AppUserState(user: user));

  void clearUser() => emit(const AppUserState());
}

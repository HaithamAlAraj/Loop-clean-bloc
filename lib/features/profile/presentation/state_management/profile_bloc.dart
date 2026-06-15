import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loop_clean/core/common/domain/entities/user.dart';
import 'package:loop_clean/core/services/navigation_service.dart';
import 'package:loop_clean/features/profile/domain/usecases/update_profile.dart';
part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final UpdateProfileUseCase _updateProfileUseCase;
  final NavigationService _navigationService;

  ProfileBloc({
    required UpdateProfileUseCase updateProfileUseCase,
    required NavigationService navigationService,
  }) : _updateProfileUseCase = updateProfileUseCase,
       _navigationService = navigationService,
        super(ProfileInitial()) {
    on<SetProfileUser>(_onSetUser);
    on<ToggleNotifications>(_onToggleNotifications);
    on<SaveProfile>(_onSave);
  }

  void _onSetUser(SetProfileUser event, Emitter<ProfileState> emit) {
    emit(ProfileSuccess(user: event.user));
  }

  void _onToggleNotifications(ToggleNotifications event, Emitter<ProfileState> emit) {
    final user = state is ProfileSuccess ? (state as ProfileSuccess).user : null;
    emit(ProfileSuccess(user: user, notificationsEnabled: event.enabled));
  }

  Future<void> _onSave(SaveProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final profileUser = await _updateProfileUseCase.call(
        firstName: event.firstName,
        lastName: event.lastName,
        phone: event.phone,
        gender: event.gender,
        profileImageUrl: event.profileImageUrl,
      );
      final updated = User(
        id: event.id,
        firstName: profileUser.firstName,
        lastName: profileUser.lastName,
        phoneNumber: profileUser.phoneNumber,
        email: profileUser.email,
        gender: profileUser.gender,
        profileImageUrl: profileUser.profileImageUrl,
        points: event.points,
        evaluatedValue: event.evaluatedValue,
        minRedemptionThreshold: event.minRedemptionThreshold,
      );
      emit(ProfileSuccess(user: updated));
      _navigationService.back();
    } catch (_) {
      _navigationService.back();
    }
  }
}

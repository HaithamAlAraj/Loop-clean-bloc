import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/stamp_model.dart';

sealed class StampsState {
  const StampsState();
}

class StampsInitial extends StampsState {
  const StampsInitial();
}

class StampsLoading extends StampsState {
  const StampsLoading();
}

class StampsLoaded extends StampsState {
  final List<StampModel> stamps;
  const StampsLoaded(this.stamps);
}

class StampsError extends StampsState {
  final String message;
  const StampsError(this.message);
}

class StampsCubit extends Cubit<StampsState> {
  StampsCubit() : super(const StampsInitial());

  void setStamps(List<StampModel> stamps) {
    emit(StampsLoaded(stamps));
  }

  void setLoading() => emit(const StampsLoading());

  void setError(String message) => emit(StampsError(message));

  void clearStamps() => emit(const StampsInitial());
}

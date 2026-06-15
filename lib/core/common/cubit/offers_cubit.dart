import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/offer_model.dart';

sealed class OffersState {
  const OffersState();
}

class OffersInitial extends OffersState {
  const OffersInitial();
}

class OffersLoading extends OffersState {
  const OffersLoading();
}

class OffersLoaded extends OffersState {
  final List<CategoryOffersModel> categoryOffers;
  const OffersLoaded(this.categoryOffers);
}

class OffersError extends OffersState {
  final String message;
  const OffersError(this.message);
}

class OffersCubit extends Cubit<OffersState> {
  OffersCubit() : super(const OffersInitial());

  void setCategoryOffers(List<CategoryOffersModel> offers) {
    emit(OffersLoaded(offers));
  }

  void setLoading() => emit(const OffersLoading());

  void setError(String message) => emit(OffersError(message));

  void clearOffers() => emit(const OffersInitial());
}

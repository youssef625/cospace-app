import 'package:equatable/equatable.dart';
import 'package:cospace_vendor/features/venues/model/venue_model.dart';

sealed class VenuesState extends Equatable {
  const VenuesState();

  @override
  List<Object?> get props => [];
}

final class VenuesInitial extends VenuesState {
  const VenuesInitial();
}

final class VenuesLoading extends VenuesState {
  const VenuesLoading();
}

final class VenuesLoaded extends VenuesState {
  final List<VenueModel> venues;
  final String? message;

  const VenuesLoaded(this.venues, {this.message});

  @override
  List<Object?> get props => [venues, message];
}

final class VenuesError extends VenuesState {
  final String message;

  const VenuesError(this.message);

  @override
  List<Object?> get props => [message];
}

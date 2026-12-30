import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/tracking/data/driver_location.dart';
import 'package:waslha/features/tracking/presentation/view/manager/track_driver_cubit/track_driver_state.dart';
import 'package:waslha/features/tracking/repository/tracking_repository.dart';
import 'package:waslha/features/tracking/repository_impl/tracking_repository_impl.dart';

class TrackDriverCubit extends Cubit<TrackDriverState> {
  final TrackingRepository _repository;
  StreamSubscription<DriverLocation>? _locationSubscription;

  TrackDriverCubit({TrackingRepository? repository})
      : _repository = repository ?? TrackingRepositoryImpl(),
        super(const TrackDriverInitial());

  void startTracking(String driverId) {
    _locationSubscription?.cancel();
    emit(const TrackDriverLoading());

    _locationSubscription = _repository
        .watchDriverLocation(driverId)
        .listen(
          (location) {
        if (!isClosed) {
          emit(TrackDriverLoaded(location));
        }
      },
      onError: (_) {
        if (!isClosed) {
          emit(
            const TrackDriverError(
              'تعذّر تحديث موقع السائق حالياً، يرجى المحاولة مرة أخرى.',
            ),
          );
        }
      },
    );
  }

  void stopTracking() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
  }

  @override
  Future<void> close() {
    _locationSubscription?.cancel();
    return super.close();
  }
}
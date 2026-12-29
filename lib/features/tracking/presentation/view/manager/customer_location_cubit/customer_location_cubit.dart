import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:waslha/features/tracking/presentation/view/manager/customer_location_cubit/customer_location_state.dart';

class CustomerLocationCubit extends Cubit<CustomerLocationState> {
  static const double defaultLatitude = 33.5138;
  static const double defaultLongitude = 36.2765;

  CustomerLocationCubit() : super(const CustomerLocationInitial());

  Future<void> fetchCurrentLocation() async {
    final previousNote = state is CustomerLocationLoaded
        ? (state as CustomerLocationLoaded).addressNote
        : '';

    emit(const CustomerLocationLoading());

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (isClosed) return;

      if (!serviceEnabled) {
        emit(const CustomerLocationDisabled());
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (isClosed) return;

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (isClosed) return;
      }

      if (permission == LocationPermission.denied) {
        emit(
          const CustomerLocationPermissionDenied(isPermanentlyDenied: false),
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        emit(
          const CustomerLocationPermissionDenied(isPermanentlyDenied: true),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (isClosed) return;

      emit(
        CustomerLocationLoaded(
          latitude: position.latitude,
          longitude: position.longitude,
          addressNote: previousNote,
          isManualSelection: false,
        ),
      );
    } on LocationServiceDisabledException {
      if (!isClosed) emit(const CustomerLocationDisabled());
    } catch (_) {
      if (!isClosed) {
        emit(
          const CustomerLocationError(
            'تعذّر تحديد موقعك حالياً، حاول مرة أخرى أو حدّده يدوياً على الخريطة.',
          ),
        );
      }
    }
  }

  void selectManualLocation(double latitude, double longitude) {
    final currentNote = state is CustomerLocationLoaded
        ? (state as CustomerLocationLoaded).addressNote
        : '';

    emit(
      CustomerLocationLoaded(
        latitude: latitude,
        longitude: longitude,
        addressNote: currentNote,
        isManualSelection: true,
      ),
    );
  }

  void useDefaultMapLocation() {
    selectManualLocation(defaultLatitude, defaultLongitude);
  }

  void updateAddressNote(String note) {
    final current = state;
    if (current is CustomerLocationLoaded) {
      emit(current.copyWith(addressNote: note));
    }
  }

  Future<void> openLocationSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (_) {}
  }

  Future<void> openAppSettings() async {
    try {
      await Geolocator.openAppSettings();
    } catch (_) {}
  }
}
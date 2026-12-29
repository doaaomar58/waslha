abstract class CustomerLocationState {
  const CustomerLocationState();
}

class CustomerLocationInitial extends CustomerLocationState {
  const CustomerLocationInitial();
}

class CustomerLocationLoading extends CustomerLocationState {
  const CustomerLocationLoading();
}

class CustomerLocationDisabled extends CustomerLocationState {
  const CustomerLocationDisabled();
}

class CustomerLocationPermissionDenied extends CustomerLocationState {
  final bool isPermanentlyDenied;

  const CustomerLocationPermissionDenied({
    required this.isPermanentlyDenied,
  });
}

class CustomerLocationLoaded extends CustomerLocationState {
  final double latitude;
  final double longitude;
  final String addressNote;
  final bool isManualSelection;

  const CustomerLocationLoaded({
    required this.latitude,
    required this.longitude,
    this.addressNote = '',
    this.isManualSelection = false,
  });

  CustomerLocationLoaded copyWith({
    double? latitude,
    double? longitude,
    String? addressNote,
    bool? isManualSelection,
  }) {
    return CustomerLocationLoaded(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      addressNote: addressNote ?? this.addressNote,
      isManualSelection: isManualSelection ?? this.isManualSelection,
    );
  }
}

class CustomerLocationError extends CustomerLocationState {
  final String message;

  const CustomerLocationError(this.message);
}
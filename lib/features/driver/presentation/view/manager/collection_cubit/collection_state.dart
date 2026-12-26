import 'package:waslha/features/driver/data/driver_collection.dart';

sealed class CollectionState {}

final class CollectionLoading extends CollectionState {}

final class CollectionSuccess extends CollectionState {
  final DriverCollection collection;
  CollectionSuccess(this.collection);
}

final class CollectionFailure extends CollectionState {
  final String message;
  CollectionFailure(this.message);
}
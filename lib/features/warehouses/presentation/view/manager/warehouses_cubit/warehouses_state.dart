import 'package:waslha/features/warehouses/data/warehouse_summary.dart';

sealed class WarehousesState {}

final class WarehousesLoading extends WarehousesState {}

final class WarehousesSuccess extends WarehousesState {
  final List<WarehouseSummary> items;
  WarehousesSuccess(this.items);
}

final class WarehousesFailure extends WarehousesState {
  final String message;
  WarehousesFailure(this.message);
}
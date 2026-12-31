import 'package:waslha/features/warehouses/data/warehouse_model.dart';

class WarehouseSummary {
  final Warehouse warehouse;
  final int ordersCount;
  final int driversCount;

  WarehouseSummary({
    required this.warehouse,
    required this.ordersCount,
    required this.driversCount,
  });
}
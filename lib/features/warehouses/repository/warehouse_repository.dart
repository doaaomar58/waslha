import 'package:waslha/features/warehouses/data/warehouse_model.dart';
import 'package:waslha/features/warehouses/data/warehouse_summary.dart';

abstract class WarehouseRepository {
  Stream<List<Warehouse>> watchWarehouses();

  Stream<List<WarehouseSummary>> watchSummaries();

  Future<void> addWarehouse(Warehouse warehouse);

  Future<void> createWarehouse(
      String name,
      String address,
      double latitude,
      double longitude,
      );
}
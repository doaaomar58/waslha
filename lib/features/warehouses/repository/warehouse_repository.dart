import 'package:waslha/features/warehouses/data/warehouse_model.dart';

abstract class WarehouseRepository {
  Stream<List<Warehouse>> watchWarehouses();

  Future<void> addWarehouse(Warehouse warehouse);
}

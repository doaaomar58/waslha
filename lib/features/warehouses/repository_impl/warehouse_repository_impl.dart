import 'dart:async';

import 'package:wasleh/features/warehouses/data/warehouse_model.dart';
import 'package:wasleh/features/warehouses/repository/warehouse_repository.dart';

class WarehouseRepositoryImpl implements WarehouseRepository {
  final List<Warehouse> _warehouses = [
    Warehouse(
      id: 'w1',
      name: 'مستودع المزة',
      address: 'المزة، شارع الفيحاء',
      latitude: 33.5045,
      longitude: 36.2466,
    ),
    Warehouse(
      id: 'w2',
      name: 'مستودع المهاجرين',
      address: 'المهاجرين، جانب الجامع',
      latitude: 33.5107,
      longitude: 36.2862,
    ),
    Warehouse(
      id: 'w3',
      name: 'مستودع الشعلان',
      address: 'الشعلان، شارع بغداد',
      latitude: 33.5136,
      longitude: 36.2901,
    ),
  ];

  final StreamController<List<Warehouse>> _controller =
      StreamController<List<Warehouse>>.broadcast();

  @override
  Stream<List<Warehouse>> watchWarehouses() async* {
    yield List<Warehouse>.of(_warehouses);
    yield* _controller.stream;
  }

  @override
  Future<void> addWarehouse(Warehouse warehouse) async {
    _warehouses.add(warehouse);
    _controller.add(List<Warehouse>.of(_warehouses));
  }
}

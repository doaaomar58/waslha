import 'dart:async';

import 'package:waslha/features/warehouses/data/warehouse_model.dart';
import 'package:waslha/features/warehouses/data/warehouse_summary.dart';
import 'package:waslha/features/warehouses/repository/warehouse_repository.dart';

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

  final Map<String, int> _orders = {'w1': 5, 'w2': 2};
  final Map<String, int> _drivers = {'w1': 3, 'w2': 2, 'w3': 1};

  final StreamController<List<Warehouse>> _controller =
  StreamController<List<Warehouse>>.broadcast();

  @override
  Stream<List<Warehouse>> watchWarehouses() async* {
    yield List<Warehouse>.of(_warehouses);
    yield* _controller.stream;
  }

  @override
  Stream<List<WarehouseSummary>> watchSummaries() {
    return watchWarehouses().map(
          (warehouses) => [
        for (final warehouse in warehouses)
          WarehouseSummary(
            warehouse: warehouse,
            ordersCount: _orders[warehouse.id] ?? 0,
            driversCount: _drivers[warehouse.id] ?? 0,
          ),
      ],
    );
  }

  @override
  Future<void> addWarehouse(Warehouse warehouse) async {
    _warehouses.add(warehouse);
    _controller.add(List<Warehouse>.of(_warehouses));
  }

  @override
  Future<void> createWarehouse(
      String name,
      String address,
      double latitude,
      double longitude,
      ) async {
    if (name.trim().isEmpty || address.trim().isEmpty) {
      throw Exception('أدخلي اسم المستودع وعنوانه');
    }
    await addWarehouse(
      Warehouse(
        id: 'w${_warehouses.length + 1}',
        name: name.trim(),
        address: address.trim(),
        latitude: latitude,
        longitude: longitude,
      ),
    );
  }
}
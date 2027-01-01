import 'package:waslha/features/admin/repository_impl/admin_repository_impl.dart';
import 'package:waslha/features/auth/data/app_user.dart';
import 'package:waslha/features/orders/repository_impl/mock_order_repository_impl.dart';

class MockAdminRepositoryImpl extends AdminRepositoryImpl {
  @override
  Stream<List<AppUser>> watchDrivers() {
    return Stream.value([
      AppUser(id: 'd1', name: 'أحمد', email: '', role: UserRole.driver),
      AppUser(id: 'd2', name: 'سامر', email: '', role: UserRole.driver),
    ]);
  }

  @override
  Future<void> assignOrders(List<String> orderIds, String driverId) async {
    for (final id in orderIds) {
      MockOrderRepositoryImpl.replace(
        id,
        driverName: driverId == 'd1' ? 'أحمد' : 'سامر',
      );
    }
  }
}
enum UserRole {
  customer,
  driver,
  admin,
}

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? warehouseId;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.warehouseId,
  });
}

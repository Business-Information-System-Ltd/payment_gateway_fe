class Admin {
  const Admin({
    required this.id,
    required this.gatewayId,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    required this.createdAt,
  });

  final int id;
  final int gatewayId;
  final String name;
  final String email;
  final String role;
  final String status;
  final DateTime? createdAt;
}
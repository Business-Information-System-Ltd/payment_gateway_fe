class AdminDto {
  const AdminDto(this.json);

  final Map<String, dynamic> json;

  factory AdminDto.fromJson(Map<String, dynamic> json) => AdminDto(json);

  int get id => int.tryParse(json['id']?.toString() ?? '') ?? 0;
  int get gatewayId => int.tryParse(json['gateway']?.toString() ?? '') ?? 0;
  String get name => json['name']?.toString() ?? '';
  String get email => json['email']?.toString() ?? '';
  String get role => json['role']?.toString() ?? '';
  String get status => json['status']?.toString() ?? '';
  DateTime? get createdAt => DateTime.tryParse(json['created_at']?.toString() ?? '');
}
class EmployeeModel {
  final String id;
  final String? employeeId;
  final String fullName;
  final String department;
  final String? photoUrl;
  final bool hasHousing;
  final bool hasTravelPermission;
  final String? phone;
  final String? position;
  final String? qrCode;
  final bool isActive;

  const EmployeeModel({
    required this.id,
    this.employeeId,
    required this.fullName,
    required this.department,
    this.photoUrl,
    this.hasHousing = false,
    this.hasTravelPermission = false,
    this.phone,
    this.position,
    this.qrCode,
    this.isActive = true,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) => EmployeeModel(
        id: json['id'] as String? ?? '',
        employeeId: json['employee_id'] as String?,
        fullName: json['full_name'] as String? ?? '',
        department: json['department'] as String? ?? '',
        photoUrl: json['photo_url'] as String?,
        hasHousing: json['has_housing'] as bool? ?? false,
        hasTravelPermission: json['has_travel_permission'] as bool? ?? false,
        phone: json['phone'] as String?,
        position: json['position'] as String?,
        qrCode: json['qr_code'] as String?,
        isActive: json['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'employee_id': employeeId,
        'full_name': fullName,
        'department': department,
        'photo_url': photoUrl,
        'has_housing': hasHousing,
        'has_travel_permission': hasTravelPermission,
        'phone': phone,
        'position': position,
        'qr_code': qrCode,
        'is_active': isActive,
      };
}

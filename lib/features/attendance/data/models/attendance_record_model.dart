class AttendanceRecordModel {
  final String id;
  final String employeeId;
  final String? employeeName;
  final String date;
  final String? checkInTime;
  final String? checkOutTime;
  final String status;
  final String? notes;
  final bool isSynced;
  final String? guardName;
  final bool isEarlyLeave;

  const AttendanceRecordModel({
    required this.id,
    required this.employeeId,
    this.employeeName,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    this.status = 'pending',
    this.notes,
    this.isSynced = true,
    this.guardName,
    this.isEarlyLeave = false,
  });

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) =>
      AttendanceRecordModel(
        id: json['id'] as String? ?? '',
        employeeId: json['employee_id'] as String? ?? '',
        employeeName: json['employee_name'] as String?,
        date: json['date'] as String? ?? '',
        checkInTime: json['check_in_time'] as String?,
        checkOutTime: json['check_out_time'] as String?,
        status: json['status'] as String? ?? 'pending',
        notes: json['notes'] as String?,
        isSynced: json['is_synced'] as bool? ?? true,
        guardName: json['guard_name'] as String?,
        isEarlyLeave: json['is_early_leave'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'employee_id': employeeId,
        'employee_name': employeeName,
        'date': date,
        'check_in_time': checkInTime,
        'check_out_time': checkOutTime,
        'status': status,
        'notes': notes,
        'is_synced': isSynced,
        'guard_name': guardName,
        'is_early_leave': isEarlyLeave,
      };

  AttendanceRecordModel copyWith({
    String? checkInTime,
    String? checkOutTime,
    String? status,
    String? notes,
    bool? isEarlyLeave,
  }) =>
      AttendanceRecordModel(
        id: id,
        employeeId: employeeId,
        employeeName: employeeName,
        date: date,
        checkInTime: checkInTime ?? this.checkInTime,
        checkOutTime: checkOutTime ?? this.checkOutTime,
        status: status ?? this.status,
        notes: notes ?? this.notes,
        isSynced: isSynced,
        guardName: guardName,
        isEarlyLeave: isEarlyLeave ?? this.isEarlyLeave,
      );
}

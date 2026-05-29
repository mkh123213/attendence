class GuardModel {
  final String uid;
  final String name;
  final String email;
  final String role;

  const GuardModel({
    required this.uid,
    required this.name,
    required this.email,
    this.role = 'guard',
  });

  factory GuardModel.fromJson(Map<String, dynamic> json) => GuardModel(
        uid: json['uid'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        role: json['role'] as String? ?? 'guard',
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'email': email,
        'role': role,
      };
}

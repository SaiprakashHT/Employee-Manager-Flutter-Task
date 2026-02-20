class Employee {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String department;
  final String position;
  final DateTime dateOfJoining;
  final bool isActive;

  Employee({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.department,
    required this.position,
    required this.dateOfJoining,
    required this.isActive,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      department: json['department'],
      position: json['position'],
      dateOfJoining: DateTime.parse(json['date_of_joining']),
      isActive: json['is_active'] is bool
          ? json['is_active']
          : json['is_active'] == 1,
    );
  }

  int get yearsOfService {
    final now = DateTime.now();
    int years = now.year - dateOfJoining.year;
    if (now.month < dateOfJoining.month ||
        (now.month == dateOfJoining.month && now.day < dateOfJoining.day)) {
      years--;
    }
    return years;
  }

  bool get isSeniorAndActive => isActive && yearsOfService > 5;
}

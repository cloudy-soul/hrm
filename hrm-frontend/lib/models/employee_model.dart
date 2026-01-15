/// Employee model for the HRM application.
/// Maps to the EmployeeResponse DTO from the backend.
class Employee {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? position;
  final String? hireDate; // Stored as String for simplicity (ISO date format)
  final double? salary;
  final String? role;
  final bool isActive;
  final int? departmentId;
  final String? departmentName;
  final int? teamId;
  final String? teamName;
  final List<String> skills;

  Employee({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.position,
    this.hireDate,
    this.salary,
    this.role,
    this.isActive = true,
    this.departmentId,
    this.departmentName,
    this.teamId,
    this.teamName,
    this.skills = const [],
  });

  /// Factory constructor to create Employee from JSON.
  /// Handles both direct employee JSON and wrapped ApiResponse format.
  factory Employee.fromJson(Map<String, dynamic> json) {
    // Handle wrapped ApiResponse format: { "message": "...", "data": {...} }
    final Map<String, dynamic> data = json.containsKey('data') && json['data'] != null
        ? json['data'] as Map<String, dynamic>
        : json;

    // Parse skills - can be a Set or List from backend
    List<String> skillsList = [];
    if (data['skills'] != null) {
      if (data['skills'] is List) {
        skillsList = List<String>.from(data['skills']);
      } else if (data['skills'] is Set) {
        skillsList = List<String>.from(data['skills']);
      }
    }

    // Parse hireDate - handle both String and array format from JSON
    String? hireDateStr;
    if (data['hireDate'] != null) {
      if (data['hireDate'] is String) {
        hireDateStr = data['hireDate'];
      } else if (data['hireDate'] is List) {
        // Backend might send [2024, 1, 15] format
        final dateList = data['hireDate'] as List;
        if (dateList.length >= 3) {
          hireDateStr = '${dateList[0]}-${dateList[1].toString().padLeft(2, '0')}-${dateList[2].toString().padLeft(2, '0')}';
        }
      }
    }

    return Employee(
      id: data['id'] ?? 0,
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      phone: data['phone'],
      position: data['position'],
      hireDate: hireDateStr,
      salary: data['salary']?.toDouble(),
      role: data['role'],
      isActive: data['isActive'] ?? data['active'] ?? true,
      departmentId: data['departmentId'],
      departmentName: data['departmentName'],
      teamId: data['teamId'],
      teamName: data['teamName'],
      skills: skillsList,
    );
  }

  /// Convert Employee to JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'position': position,
      'hireDate': hireDate,
      'salary': salary,
      'role': role,
      'isActive': isActive,
      'departmentId': departmentId,
      'departmentName': departmentName,
      'teamId': teamId,
      'teamName': teamName,
      'skills': skills,
    };
  }

  /// Get full name
  String get fullName => '$firstName $lastName';

  @override
  String toString() {
    return 'Employee(id: $id, name: $fullName, position: $position, department: $departmentName)';
  }
}


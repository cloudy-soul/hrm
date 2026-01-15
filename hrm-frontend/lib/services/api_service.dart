import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:hrm/models/employee_model.dart';
import 'package:hrm/models/training_model.dart';
import 'package:hrm/config/app_config.dart';

class ApiService {
  /// Base URL loaded from environment configuration
  static String get _baseUrl => AppConfig.apiBaseUrl;
  
  static String? _jwt;

  static Future<Map<String, String>> _getAuthHeaders() async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_jwt != null) {
      headers['Authorization'] = 'Bearer $_jwt';
    }
    return headers;
  }

  // --- Authentication ---
  static Future<Map<String, dynamic>> login(String username,
      String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json'
      },
      body: jsonEncode({'username': username, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _jwt = data['jwt'];
      return data['user'];
    } else {
      throw Exception('Failed to login: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> verifyToken() async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/verify'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Token verification failed: ${response.body}');
    }
  }

  static Future<void> register(Map<String, dynamic> registrationData) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json'
      },
      body: jsonEncode(registrationData),
    );

    if (response.statusCode != 201) {
      // Try to parse the error message if it's JSON
      try {
        final errorData = jsonDecode(response.body);
        throw Exception(
            errorData['message'] ?? 'Registration failed: ${response.body}');
      } catch (e) {
        throw Exception('Registration failed: ${response.body}');
      }
    }
  }

  static Future<void> forgotPassword(String email) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/forgot-password?email=$email'),
    );
    if (response.statusCode != 200) throw Exception('Forgot password request failed: ${response.body}');
  }
  // 2. Admin Reset User Password
  static Future<void> adminResetUserPassword(int userId, String newPassword) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/admin/users/$userId/reset-password'),
      headers: await _getAuthHeaders(),
      body: jsonEncode({'newPassword': newPassword}),
    );
    if (response.statusCode != 200) throw Exception('Failed to reset user password: ${response.body}');
  }
// 1. Admin Change Own Password
  static Future<void> adminChangeOwnPassword(int adminId, String currentPassword, String newPassword) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/admin/$adminId/change-password'),
      headers: await _getAuthHeaders(),
      body: jsonEncode({'currentPassword': currentPassword, 'newPassword': newPassword}),
    );
    if (response.statusCode != 200) throw Exception('Failed to change admin password: ${response.body}');
  }
  // 3. Employee Change Own Password

  static Future<void> employeeChangeOwnPassword(int employeeId, String currentPassword, String newPassword) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/employees/$employeeId/change-password'),
      headers: await _getAuthHeaders(),
      body: jsonEncode({'currentPassword': currentPassword, 'newPassword': newPassword}),
    );
    if (response.statusCode != 200) throw Exception('Failed to change employee password: ${response.body}');
  }

  static Future<void> logout() async {
    try {
      await http.post(
          Uri.parse('$_baseUrl/auth/logout'), headers: await _getAuthHeaders());
    } finally {
      _jwt = null;
    }
  }

  // --- Admin ---
  static Future<List<dynamic>> getPendingRegistrations() async {
    final response = await http.get(
        Uri.parse('$_baseUrl/admin/users/pending-approval'),
        headers: await _getAuthHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get pending users ${response.body}');
  }

  static Future<void> approveRegistration(int userId) async {
    final response = await http.post(
        Uri.parse('$_baseUrl/admin/users/$userId/approve'),
        headers: await _getAuthHeaders());
    if (response.statusCode != 200) throw Exception(
        'Failed to approve user  ${response.body}');
  }

  static Future<void> approveLeaveRequest(int requestId) async {
    final response = await http.post(
        Uri.parse('$_baseUrl/admin/leave-requests/$requestId/approve'),
        headers: await _getAuthHeaders());
    if (response.statusCode != 200) throw Exception(
        'Failed to approve leave request  ${response.body}');
  }

  static Future<void> rejectLeaveRequest(int requestId) async {
    final response = await http.post(
        Uri.parse('$_baseUrl/admin/leave-requests/$requestId/reject'),
        headers: await _getAuthHeaders());
    if (response.statusCode != 200) throw Exception(
        'Failed to reject leave request  ${response.body}');
  }

  static Future<void> deactivateUser(int userId) async {
    final response = await http.put(
        Uri.parse('$_baseUrl/admin/users/$userId/deactivate'),
        headers: await _getAuthHeaders());
    if (response.statusCode != 200) throw Exception(
        'Failed to deactivate user  ${response.body}');
  }

  static Future<void> promoteAdmin(int adminId) async {
    final response = await http.put(
        Uri.parse('$_baseUrl/admin/admins/$adminId/promote'),
        headers: await _getAuthHeaders());
    if (response.statusCode != 200) throw Exception(
        'Failed to promote admin  ${response.body}');
  }

  static Future<List<dynamic>> getAdminLeaveRequests() async {
    final response = await http.get(Uri.parse('$_baseUrl/admin/leave-requests'),
        headers: await _getAuthHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get leave requests');
  }

  static Future<List<dynamic>> getPendingLeaveRequests() async {
    final response = await http.get(
        Uri.parse('$_baseUrl/admin/leave-requests/pending'),
        headers: await _getAuthHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get pending leave requests');
  }

  // --- Dashboard Stats ---
  static Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await http.get(
        Uri.parse('$_baseUrl/admin/stats'), headers: await _getAuthHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load dashboard stats');
  }

  // --- Training APIs ---


// 1. For profile page - Get employee by ID
  static Future<Employee> getEmployeeProfile(int employeeId) async {
    final response = await http.get(Uri.parse('$_baseUrl/employees/$employeeId'), headers: await _getAuthHeaders());
    if (response.statusCode == 200) {
      return Employee.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to load employee profile: ${response.body}');
  }
  static Future<void> uploadProfilePicture(int employeeId, String filePath) async {
    var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/employees/$employeeId/profile-picture'));
    var authHeaders = await _getAuthHeaders();
    authHeaders.remove('Content-Type'); // Let multipart request set its own header with boundary
    request.headers.addAll(authHeaders);
    request.files.add(await http.MultipartFile.fromPath('file', filePath));
    final response = await http.Response.fromStream(await request.send());
    if (response.statusCode != 200) throw Exception('Failed to upload profile picture: ${response.body}');
  }


// 2. For search functionality - Search employees by query
  // Note: This endpoint is admin-only on the backend
  static Future<List<dynamic>> searchEmployees(String query) async {
    final encodedQuery = Uri.encodeComponent(query);
    final response = await http.get(
      Uri.parse('$_baseUrl/admin/employees/search?query=$encodedQuery'),
      headers: await _getAuthHeaders(),
    );

    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to search employees');
  }

// Get employee by username
  static Future<Map<String, dynamic>> getEmployeeByUsername(
      String username) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/employees/username/$username'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get employee by username: ${response.body}');
  }

// Get employees by department
  static Future<List<dynamic>> getEmployeesByDepartment(
      int departmentId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/employees/department/$departmentId'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get employees by department: ${response.body}');
  }

// Get employees by team
  static Future<List<dynamic>> getEmployeesByTeam(int teamId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/employees/team/$teamId'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body is List) ? body : body['data'] ?? [];
    }
    throw Exception('Failed to get employees by team: ${response.body}');
  }

// Update employee (Admin only)
  static Future<void> updateEmployee(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/employees/$id'),
      headers: await _getAuthHeaders(),
      body: jsonEncode(data),
    );
    if (response.statusCode != 200) throw Exception(
        'Failed to update employee: ${response.body}');
  }

// Upload resume
  static Future<void> uploadResume(int employeeId, String filePath) async {
    var request = http.MultipartRequest(
        'POST', Uri.parse('$_baseUrl/employees/$employeeId/resume'));
    var authHeaders = await _getAuthHeaders();
    authHeaders.remove('Content-Type'); // Let multipart request set its own header
    request.headers.addAll(authHeaders);
    request.files.add(await http.MultipartFile.fromPath('file', filePath));

    final response = await http.Response.fromStream(await request.send());
    if (response.statusCode != 200) throw Exception(
        'Failed to upload resume: ${response.body}');
  }

  // Download resume data as bytes
  static Future<Uint8List?> getResumeData(int employeeId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/employees/$employeeId/resume'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else if (response.statusCode == 404) {
      return null; // No resume found
    }
    throw Exception('Failed to get resume: ${response.body}');
  }



// Download resume

  // --- Admin - CRUD --
  static Future<List<dynamic>> getAdminDepartments() async {
    final response = await http.get(Uri.parse('$_baseUrl/admin/departments'),
        headers: await _getAuthHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get departments  ${response.body}');
  }

  static Future<void> createAdminDepartment(Map<String, dynamic> data) async {
    final response = await http.post(Uri.parse('$_baseUrl/admin/departments'),
        headers: await _getAuthHeaders(), body: jsonEncode(data));
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create department: ${response.body}');
    }
  }

  static Future<List<dynamic>> getAdminTeams() async {
    final response = await http.get(
        Uri.parse('$_baseUrl/teams'), headers: await _getAuthHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get teams  ${response.body}');
  }

  static Future<void> createAdminTeam(Map<String, dynamic> data) async {
    final response = await http.post(
        Uri.parse('$_baseUrl/teams'), headers: await _getAuthHeaders(),
        body: jsonEncode(data));
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to create team  ${response.body}');
    }
  }

  static Future<List<dynamic>> getAdminProjects() async {
    final response = await http.get(
        Uri.parse('$_baseUrl/projects'), headers: await _getAuthHeaders());
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body is List) ? body : body['data'] ?? [];
    }
    throw Exception('Failed to get projects  ${response.body}');
  }

  static Future<List<dynamic>> getProjectsByEmployee(int employeeId) async {
    final response = await http.get(
        Uri.parse('$_baseUrl/projects/employee/$employeeId'),
        headers: await _getAuthHeaders());
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body is List) ? body : body['data'] ?? [];
    }
    throw Exception('Failed to get projects  ${response.body}');
  }

  static Future<Map<String, dynamic>> createAdminProject(Map<String, dynamic> data) async {
    final response = await http.post(
        Uri.parse('$_baseUrl/projects'), headers: await _getAuthHeaders(),
        body: jsonEncode(data));
    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to create project  ${response.body}');
  }

  static Future<List<dynamic>> getAdminTasks() async {
    final response = await http.get(
        Uri.parse('$_baseUrl/tasks'), headers: await _getAuthHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get tasks  ${response.body}');
  }

  static Future<void> createAdminTask(Map<String, dynamic> data) async {
    final response = await http.post(
        Uri.parse('$_baseUrl/tasks'), headers: await _getAuthHeaders(),
        body: jsonEncode(data));
    if (response.statusCode != 201 && response.statusCode != 200) throw Exception(
        'Failed to create task  ${response.body}');
  }


  static Future<void> deleteEmployee(int id) async {
    final response = await http.delete(
        Uri.parse('$_baseUrl/employees/$id'), headers: await _getAuthHeaders());
    if (response.statusCode != 204) throw Exception(
        'Failed to delete employee  ${response.body}');
  }

  // --- Profile ---
  static Future<void> updateEmployeeProfile(int id, Map<String, dynamic> data) async {
    final response = await http.put(Uri.parse('$_baseUrl/profile/$id'), headers: await _getAuthHeaders(), body: jsonEncode(data));
    if (response.statusCode != 200) throw Exception('Failed to update profile: ${response.body}');
  }

  static Future<List<dynamic>> getEmployees() async {
    final response = await http.get(
        Uri.parse('$_baseUrl/employees'), headers: await _getAuthHeaders());
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body is List) ? body : body['data'] ?? [];
    }
    throw Exception('Failed to get employees  ${response.body}');
  }

  static Future<void> changePassword(int id, String oldPassword,
      String newPassword) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/profile/$id/change-password'),
      headers: await _getAuthHeaders(),
      body: jsonEncode(
          {'oldPassword': oldPassword, 'newPassword': newPassword}),
    );
    if (response.statusCode != 200) throw Exception(
        'Failed to change password  ${response.body}');
  }


  // --- Leave Requests ---
  static Future<void> submitLeaveRequest(int employeeId,
      Map<String, dynamic> leaveData) async {
    final response = await http.post(
        Uri.parse('$_baseUrl/leave-requests/employee/$employeeId'),
        headers: await _getAuthHeaders(), body: jsonEncode(leaveData));
    if (response.statusCode != 201) throw Exception(
        'Failed to submit leave request  ${response.body}');
  }

  static Future<List<dynamic>> getAllLeaveRequests() async {
    final response = await http.get(Uri.parse('$_baseUrl/admin/leave-requests'),
        headers: await _getAuthHeaders());
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body is List) ? body : body['data'] ?? [];
    } else {
      throw Exception('Failed to load all leave requests  ${response.body}');
    }
  }

  // --- Projects ---
  static Future<List<dynamic>> getProjectsForEmployee(int employeeId) async {
    final response = await http.get(
        Uri.parse('$_baseUrl/projects/employee/$employeeId'),
        headers: await _getAuthHeaders());
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body is List) ? body : body['data'] ?? [];
    }
    throw Exception('Failed to load projects');
  }

  static Future<List<dynamic>> getProjects() async {
    final response = await http.get(
        Uri.parse('$_baseUrl/projects'), headers: await _getAuthHeaders());
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body is List) ? body : body['data'] ?? [];
    }
    throw Exception('Failed to get projects: ${response.body}');
  }

  static Future<List<dynamic>> getTeamsForEmployee(int employeeId) async {
    final response = await http.get(
        Uri.parse('$_baseUrl/employees/$employeeId/teams'),
        headers: await _getAuthHeaders());
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body is List) ? body : body['data'] ?? [];
    }
    throw Exception('Failed to get teams  ${response.body}');
  }

// Get tasks for project
  static Future<List<dynamic>> getTasksForProject(int projectId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/tasks/project/$projectId'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get tasks for project: ${response.body}');
  }

  static Future<Map<String, dynamic>> createProject(
      Map<String, dynamic> data) async {
    final response = await http.post(
        Uri.parse('$_baseUrl/projects'), headers: await _getAuthHeaders(),
        body: jsonEncode(data));
    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to create project  ${response.body}');
  }


  // --- Tasks ---
  static Future<List<dynamic>> getTasksForEmployee(int employeeId) async {
    final response = await http.get(
        Uri.parse('$_baseUrl/tasks/employee/$employeeId'),
        headers: await _getAuthHeaders());
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body is List) ? body : body['data'] ?? [];
    }
    throw Exception('Failed to load tasks  ${response.body}');
  }

  static Future<List<dynamic>> getTasks() async {
    final response = await http.get(
        Uri.parse('$_baseUrl/tasks'), headers: await _getAuthHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get tasks: ${response.body}');
  }

  static Future<void> createTask(Map<String, dynamic> data) async {
    final response = await http.post(
        Uri.parse('$_baseUrl/tasks'), headers: await _getAuthHeaders(),
        body: jsonEncode(data));
    if (response.statusCode != 201 && response.statusCode != 200) throw Exception(
        'Failed to create task ${response.body}');
  }

  static Future<Map<String, dynamic>> getTaskById(int id) async {
    final response = await http.get(
        Uri.parse('$_baseUrl/tasks/$id'), headers: await _getAuthHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get task  ${response.body}');
  }

  static Future<void> updateTask(int id, Map<String, dynamic> data) async {
    final response = await http.put(
        Uri.parse('$_baseUrl/tasks/$id'), headers: await _getAuthHeaders(),
        body: jsonEncode(data));
    if (response.statusCode != 200) throw Exception(
        'Failed to update task  ${response.body}');
  }

  static Future<void> deleteTask(int id) async {
    final response = await http.delete(
        Uri.parse('$_baseUrl/tasks/$id'), headers: await _getAuthHeaders());
    if (response.statusCode != 204) throw Exception(
        'Failed to delete task  ${response.body}');
  }

  static Future<void> updateTaskStatus(int employeeId, int taskId,
      String status) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/tasks/employee/$employeeId'),
      headers: await _getAuthHeaders(),
      body: jsonEncode({'taskId': taskId, 'status': status}),
    );
    if (response.statusCode != 200) throw Exception(
        'Failed to update task status  ${response.body}');
  }

  // --- Teams ---
  static Future<List<dynamic>> getTeams() async {
    final response = await http.get(
        Uri.parse('$_baseUrl/teams'), headers: await _getAuthHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get teams  ${response.body}');
  }

  static Future<void> createTeam(Map<String, dynamic> data) async {
    final response = await http.post(
        Uri.parse('$_baseUrl/teams'), headers: await _getAuthHeaders(),
        body: jsonEncode(data));
    if (response.statusCode != 201 && response.statusCode != 200) throw Exception(
        'Failed to create team  ${response.body}');
  }

  static Future<void> addTeamMember(int teamId, int employeeId) async {
    final response = await http.post(
        Uri.parse('$_baseUrl/teams/$teamId/members/$employeeId'),
        headers: await _getAuthHeaders());
    if (response.statusCode != 200) throw Exception(
        'Failed to add team member  ${response.body}');
  }

  static Future<void> removeTeamMember(int teamId, int employeeId) async {
    final response = await http.delete(
        Uri.parse('$_baseUrl/teams/$teamId/members/$employeeId'),
        headers: await _getAuthHeaders());
    if (response.statusCode != 204) throw Exception(
        'Failed to remove team member  ${response.body}');
  }

  // --- Departments ---
  static Future<List<dynamic>> getDepartments() async {
    final response = await http.get(
        Uri.parse('$_baseUrl/departments'), headers: await _getAuthHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get departments  ${response.body}');
  }

  static Future<void> createDepartment(Map<String, dynamic> data) async {
    final response = await http.post(
        Uri.parse('$_baseUrl/departments'), headers: await _getAuthHeaders(),
        body: jsonEncode(data));
    if (response.statusCode != 201 && response.statusCode != 200) throw Exception(
        'Failed to create department  ${response.body}');
  }

// Assign manager to department
  static Future<void> assignDepartmentManager(int departmentId,
      int employeeId) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/departments/$departmentId/manager/$employeeId'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode != 200) throw Exception(
        'Failed to assign department manager: ${response.body}');
  }

  // --- Calendar ---
  // In api_service.dart
  static Future<Map<String, dynamic>> getCalendarData(int employeeId) async {
    final response = await http.get(
        Uri.parse('$_baseUrl/calendar/employee/$employeeId'),
        headers: await _getAuthHeaders());
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // Ensure it returns a Map with 'tasks' and 'leaves' keys
      if (data is Map) {
        return {
          'tasks': data['tasks'] as List? ?? [],
          'leaves': data['leaves'] as List? ?? [],
        };
      } else if (data is List) {
        // If your API returns a List, convert it to Map format
        return {
          'tasks': data.where((item) => item['dueDate'] != null).toList(),
          'leaves': data.where((item) => item['leaveType'] != null).toList(),
        };
      }
      return {'tasks': [], 'leaves': []};
    }
    throw Exception('Failed to load calendar data: ${response.body}');
  }
  static Future<void> addEmployeeSkill(int employeeId, String skillName, int level) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/employees/$employeeId/skills'),
      headers: await _getAuthHeaders(),
      body: jsonEncode({'skillName': skillName, 'level': level}),
    );
    if (response.statusCode != 200) throw Exception('Failed to add skill: ${response.body}');
  }

  static Future<void> removeEmployeeSkill(int employeeId, String skillName) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/employees/$employeeId/skills?skillName=$skillName'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode != 204) throw Exception('Failed to remove skill: ${response.body}');
  }

  static Future<void> updateEmployeeSkillLevel(int employeeId, String skillName, int newLevel) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/employees/$employeeId/skills'),
      headers: await _getAuthHeaders(),
      body: jsonEncode({'skillName': skillName, 'level': newLevel}),
    );
    if (response.statusCode != 200) throw Exception('Failed to update skill level: ${response.body}');
  }

  static Future<void> saveEmployeeSkills(int employeeId, List<Map<String, dynamic>> skills) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/employees/$employeeId/skills/batch'),
      headers: await _getAuthHeaders(),
      body: jsonEncode(skills),
    );
    if (response.statusCode != 200) throw Exception('Failed to save skills: ${response.body}');
  }

  // --- Training APIs ---
  static Future<List<Training>> getTrainings(int employeeId) async {
    final response = await http.get(Uri.parse('$_baseUrl/training/employee/$employeeId'), headers: await _getAuthHeaders());
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List<dynamic> trainingsList = (body is List) ? body : (body['data'] as List? ?? []);
      return trainingsList.map((dynamic item) => Training.fromJson(item)).toList();
    }
    throw Exception('Failed to get trainings: ${response.body}');
  }
  static Future<void> startTraining(int trainingId) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/training/$trainingId/start'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode != 200) throw Exception('Failed to start training: ${response.body}');
  }

  static Future<void> finishTraining(int trainingId) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/training/$trainingId/finish'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode != 200) throw Exception('Failed to finish training: ${response.body}');
  }

  // --- Project Access Management APIs ---
  static Future<Map<String, dynamic>> grantProjectAccess({
    required int employeeId,
    required int projectId,
    required String accessLevel,
    required int adminId,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/project-access/grant'),
      headers: await _getAuthHeaders(),
      body: jsonEncode({
        'employeeId': employeeId,
        'projectId': projectId,
        'accessLevel': accessLevel,
        'adminId': adminId,
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'] ?? data;
    }
    throw Exception('Failed to grant access: ${response.body}');
  }

  static Future<void> revokeProjectAccess(int employeeId, int projectId) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/project-access/revoke?employeeId=$employeeId&projectId=$projectId'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode != 200) throw Exception('Failed to revoke access: ${response.body}');
  }

  static Future<String> getAccessLevel(int employeeId, int projectId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/project-access/check?employeeId=$employeeId&projectId=$projectId'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data']['accessLevel'];
    }
    throw Exception('Failed to get access level: ${response.body}');
  }

  static Future<List<dynamic>> getProjectAccessList(int projectId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/project-access/project/$projectId'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Failed to get project access list: ${response.body}');
  }

  static Future<List<dynamic>> getAccessibleProjects(int employeeId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/project-access/accessible-projects/$employeeId'),
      headers: await _getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Failed to get accessible projects: ${response.body}');
  }

}

# HRM Backend API - Flutter Integration Guide

## Backend API Endpoints

Your Spring Boot backend is now running on `http://localhost:8080/api`

### Authentication Endpoints

#### 1. Login
- **URL**: `POST /api/auth/login`
- **Body**:
```json
{
  "username": "john_doe",
  "password": "password123"
}
```
- **Response**:
```json
{
  "message": "Login successful",
  "user": {
    "id": 1,
    "username": "john_doe",
    "email": "john@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "role": "EMPLOYEE",
    "isActive": true
  }
}
```

#### 2. Register
- **URL**: `POST /api/auth/register`
- **Body**:
```json
{
  "username": "new_user",
  "password": "securepass123",
  "email": "user@example.com",
  "firstName": "User",
  "lastName": "Name",
  "role": "EMPLOYEE"
}
```

#### 3. Logout
- **URL**: `POST /api/auth/logout`
- **Response**:
```json
{
  "message": "Logged out successfully"
}
```

### Employee Endpoints

#### 1. Get All Employees
- **URL**: `GET /api/employees`
- **Response**:
```json
{
  "message": "Employees retrieved successfully",
  "data": [
    {
      "accountId": 1,
      "position": "Developer",
      "salary": 50000,
      "hireDate": "2023-01-15",
      ...
    }
  ]
}
```

#### 2. Get Employee by ID
- **URL**: `GET /api/employees/{id}`
- **Example**: `GET /api/employees/1`

#### 3. Get Employees by Department
- **URL**: `GET /api/employees/department/{departmentId}`
- **Example**: `GET /api/employees/department/5`

#### 4. Get Employees by Team
- **URL**: `GET /api/employees/team/{teamId}`
- **Example**: `GET /api/employees/team/3`

#### 5. Create Employee
- **URL**: `POST /api/employees`
- **Body**:
```json
{
  "username": "emp_001",
  "password": "pass123",
  "email": "employee@example.com",
  "firstName": "Jane",
  "lastName": "Smith",
  "position": "Manager",
  "salary": 65000,
  "hireDate": "2024-01-01"
}
```

#### 6. Update Employee
- **URL**: `PUT /api/employees/{id}`
- **Example**: `PUT /api/employees/1`

#### 7. Delete Employee
- **URL**: `DELETE /api/employees/{id}`
- **Example**: `DELETE /api/employees/1`

## Flutter Integration Example

### 1. Add HTTP Package to `pubspec.yaml`
```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0
```

### 2. Create API Service (`lib/services/api_service.dart`)
```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static const String baseUrl = 'http://192.168.10.47:8080';
  // For emulator: http://10.0.2.2:8080/api
  // For physical device: http://<YOUR_MACHINE_IP>:8080/api
  
  // Login
  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Login failed');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
  
  // Get all employees
  static Future<List<dynamic>> getEmployees() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/employees'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'] ?? [];
      } else {
        throw Exception('Failed to load employees');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
  
  // Register
  static Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(userData),
      );
      
      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Registration failed');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
```

### 3. Use in Your Flutter Widget
```dart
import 'services/api_service.dart';

// Example login
ElevatedButton(
  onPressed: () async {
    try {
      final result = await ApiService.login('john_doe', 'password123');
      print('Login successful: ${result['user']}');
    } catch (e) {
      print('Error: $e');
    }
  },
  child: Text('Login'),
)

// Example fetch employees
FutureBuilder(
  future: ApiService.getEmployees(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      return ListView.builder(
        itemCount: snapshot.data!.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(snapshot.data![index]['firstName']),
            subtitle: Text(snapshot.data![index]['position']),
          );
        },
      );
    }
    return Center(child: CircularProgressIndicator());
  },
)
```

## Important Notes

1. **Local Development**:
   - Use `localhost:8080` if running on the same machine
   - Use `10.0.2.2:8080` for Android Emulator
   - Use actual machine IP (e.g., `192.168.x.x:8080`) for physical devices

2. **CORS Configuration**: Already enabled for all origins in `CorsConfig.java`

3. **Database**: Connected to `HRManagementDB` in MySQL

4. **Default Security**: Spring Security is enabled (auto-generated password shown in logs)
   - For production, configure proper authentication

5. **Running Backend**:
```bash
cd /Users/mac/Downloads/HRM
./mvnw spring-boot:run -Dspring-boot.run.main-class=com.hrm.HRMApplication
```

## Next Steps

1. Implement remaining service methods (create, update, delete employees)
2. Add proper error handling and validation
3. Implement JWT authentication for production
4. Add request interceptors in Flutter for token handling
5. Create comprehensive tests for all endpoints

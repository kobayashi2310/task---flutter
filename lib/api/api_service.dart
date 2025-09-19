import 'package:dio/dio.dart';
import 'package:task_management_app/models/task.dart';
import 'package:task_management_app/service/secure_storage.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'http://172.20.160.192:8080/api'));
  final SecureStorage _secureStorage = SecureStorage();

  ApiService() {
    _dio.interceptors
        .add(InterceptorsWrapper(onRequest: (options, handler) async {
      final token = await _secureStorage.getToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      return handler.next(options);
    }, onError: (DioException e, handler) async {
      if (e.response?.statusCode == 401) {
        print('Token is invalid or expired. Logging out.');
      }
      return handler.next(e);
    }));
  }

  Future<String?> login(String username, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'username': username,
        'password': password,
      });
      if (response.statusCode == 200) {
        return response.data['token'];
      }
    } on DioException catch (e) {
      print('Login failed: ${e.response?.data}');
    }
    return null;
  }

  Future<List<Task>> getTasks() async {
    try {
      final response = await _dio.get('/tasks');
      return (response.data as List)
          .map((task) => Task.formJson(task))
          .toList();
    } catch (e) {
      print('Failed to get tasks: $e');
      return [];
    }
  }

  Future<Task?> createTask(String title, String? description) async {
    try {
      final response = await _dio.post('/tasks', data: {
        'title': title,
        'description': description,
        'completed': false
      });
      if (response.statusCode == 201) {
        return Task.formJson(response.data);
      }
    } on DioException catch (e) {
      print('Failed to create task: ${e.response?.data}');
    }
    return null;
  }

  Future<Task?> updateTask(Task task) async {
    try {
      final response = await _dio.put('/tasks/${task.id}', data: task.toJson());
      if (response.statusCode == 200) {
        return Task.formJson(response.data);
      }
    } on DioException catch (e) {
      print('Failed to update task: ${e.response?.data}');
    }
    return null;
  }

  Future<bool> deleteTask(int taskId) async {
    try {
      final response = await _dio.delete('/tasks/$taskId');
      return response.statusCode == 204;
    } on DioException catch (e) {
      print('Failed to delete task: ${e.response?.data}');
      return false;
    }
  }
}

import '../constants/api_constants.dart';
import '../models/employee.dart';
import '../services/api_client.dart';
import '../services/local_db_service.dart';

enum DataSource { api, cache }

class EmployeeResult {
  final List<Employee> employees;
  final DataSource source;
  final DateTime? cachedAt;

  EmployeeResult({
    required this.employees,
    required this.source,
    this.cachedAt,
  });
}

class EmployeeRepository {
  final ApiClient _apiClient;
  final LocalDbService _localDb;

  EmployeeRepository({ApiClient? apiClient, LocalDbService? localDb})
      : _apiClient = apiClient ?? ApiClient(),
        _localDb = localDb ?? LocalDbService();

  Future<EmployeeResult> fetchEmployees() async {
    try {
      final response = await _apiClient.get(ApiConstants.employeesEndpoint);
      final List<dynamic> data = response['data'];
      final employees = data.map((json) => Employee.fromJson(json)).toList();

      // Cache fresh data locally
      await _localDb.cacheEmployees(employees);

      return EmployeeResult(employees: employees, source: DataSource.api);
    } catch (_) {
      // API failed — try loading from local cache
      final cached = await _localDb.getCachedEmployees();
      if (cached.isNotEmpty) {
        final lastUpdated = await _localDb.getLastUpdated();
        return EmployeeResult(
          employees: cached,
          source: DataSource.cache,
          cachedAt: lastUpdated,
        );
      }

      // No cache either — rethrow original error
      rethrow;
    }
  }
}

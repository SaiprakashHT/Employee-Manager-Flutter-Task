import 'package:flutter/foundation.dart';
import '../models/employee.dart';
import '../repositories/employee_repository.dart';

class EmployeeController extends ChangeNotifier {
  final EmployeeRepository _repository;

  List<Employee> _employees = [];
  bool _isLoading = false;
  String? _error;
  DataSource _dataSource = DataSource.api;
  DateTime? _cachedAt;

  EmployeeController({EmployeeRepository? repository})
      : _repository = repository ?? EmployeeRepository();

  List<Employee> get employees => _employees;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DataSource get dataSource => _dataSource;
  DateTime? get cachedAt => _cachedAt;
  bool get isFromCache => _dataSource == DataSource.cache;

  Future<void> loadEmployees() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.fetchEmployees();
      _employees = result.employees;
      _dataSource = result.source;
      _cachedAt = result.cachedAt;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

import 'package:flutter/material.dart';
import '../screens/employee_list_screen.dart';

class AppRoutes {
  static const String employeeList = '/';

  static Map<String, WidgetBuilder> get routes => {
        employeeList: (_) => const EmployeeListScreen(),
      };
}

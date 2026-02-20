import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../controllers/employee_controller.dart';
import '../widgets/employee_card.dart';
import '../widgets/shimmer_employee_card.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  late final EmployeeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = context.read<EmployeeController>();
    Future.microtask(() => _controller.loadEmployees());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.scaffoldBgColor,
      appBar: AppBar(
        title: const Text(
          AppConstants.appName,
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<EmployeeController>(
        builder: (context, controller, _) {
          if (controller.isLoading) {
            return const ShimmerEmployeeList();
          }

          if (controller.error != null) {
            return _buildError(controller);
          }

          if (controller.employees.isEmpty) {
            return const Center(
              child: Text(
                'No employees found.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return _buildList(controller);
        },
      ),
    );
  }

  Widget _buildError(EmployeeController controller) {
    final isConnectionError =
        controller.error!.toLowerCase().contains('connect') ||
            controller.error!.toLowerCase().contains('internet');

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: (isConnectionError ? Colors.orange : Colors.red)
                    .withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isConnectionError ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
                size: 56,
                color: isConnectionError ? Colors.orange.shade400 : Colors.red.shade400,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isConnectionError ? 'Connection Failed' : 'Something Went Wrong',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              controller.error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => controller.loadEmployees(),
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(EmployeeController controller) {
    final seniorActive =
        controller.employees.where((e) => e.isSeniorAndActive).toList();
    final others =
        controller.employees.where((e) => !e.isSeniorAndActive).toList();

    return RefreshIndicator(
      onRefresh: () => controller.loadEmployees(),
      child: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 24),
        children: [
          if (controller.isFromCache) _buildOfflineBanner(controller),
          _buildSummaryBar(controller),
          if (seniorActive.isNotEmpty) ...[
            _buildSectionHeader(
              'Senior Active Employees (5+ years)',
              AppConstants.activeGreenColor,
              seniorActive.length,
            ),
            ...seniorActive.map((e) => EmployeeCard(employee: e)),
          ],
          if (others.isNotEmpty) ...[
            _buildSectionHeader(
              'Other Employees',
              AppConstants.primaryColor,
              others.length,
            ),
            ...others.map((e) => EmployeeCard(employee: e)),
          ],
        ],
      ),
    );
  }

  Widget _buildOfflineBanner(EmployeeController controller) {
    final cachedTime = controller.cachedAt != null
        ? DateFormat('dd MMM yyyy, hh:mm a').format(controller.cachedAt!)
        : 'unknown';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.wifi_off_rounded, size: 18, color: Colors.orange.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'You\'re offline — showing cached data',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.orange.shade800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Last updated: $cachedTime',
                  style: TextStyle(fontSize: 11, color: Colors.orange.shade600),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => controller.loadEmployees(),
            child: Icon(Icons.refresh_rounded,
                size: 20, color: Colors.orange.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBar(EmployeeController controller) {
    final total = controller.employees.length;
    final active = controller.employees.where((e) => e.isActive).length;
    final senior =
        controller.employees.where((e) => e.isSeniorAndActive).length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppConstants.primaryColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStat('Total', total, Colors.white),
          _buildDivider(),
          _buildStat('Active', active, Colors.greenAccent),
          _buildDivider(),
          _buildStat('5+ Yrs', senior, Colors.amberAccent),
        ],
      ),
    );
  }

  Widget _buildStat(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 30,
      width: 1,
      color: Colors.white24,
    );
  }

  Widget _buildSectionHeader(String title, Color color, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Colors.grey.shade700,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

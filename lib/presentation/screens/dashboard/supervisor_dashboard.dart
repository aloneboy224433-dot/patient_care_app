import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../domain/services/export_service.dart';
import '../../../domain/services/notification_service.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/patient/patient_bloc.dart';
import '../auth/login_screen.dart';

class SupervisorDashboard extends StatefulWidget {
  const SupervisorDashboard({super.key});

  @override
  State<SupervisorDashboard> createState() => _SupervisorDashboardState();
}

class _SupervisorDashboardState extends State<SupervisorDashboard> {
  @override
  void initState() {
    super.initState();
    context.read<PatientBloc>().add(LoadDashboardData());
  }

  Future<void> _refreshData() async {
    context.read<PatientBloc>().add(LoadDashboardData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supervisor Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(LogoutRequested());
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<PatientBloc, PatientState>(
        builder: (context, state) {
          if (state is PatientLoading) {
            return const LoadingIndicator(message: 'Loading dashboard...');
          }

          if (state is PatientError) {
            return ErrorDisplay(
              message: state.message,
              onRetry: _refreshData,
            );
          }

          if (state is DashboardLoaded) {
            return RefreshIndicator(
              onRefresh: _refreshData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TODAY: ${AppDateUtils.getTodayString()}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Shift Cards
                    Row(
                      children: [
                        Expanded(
                          child: _buildShiftCard(
                            title: 'DAY SHIFT',
                            subtitle: '6:00 AM - 6:00 PM',
                            vitals: state.vitalsCounts['day'] ?? 0,
                            expectedVitals: 6,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildShiftCard(
                            title: 'NIGHT SHIFT',
                            subtitle: '6:00 PM - 6:00 AM',
                            vitals: state.vitalsCounts['night'] ?? 0,
                            expectedVitals: 6,
                            color: Colors.indigo,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Stats Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildStatRow(
                              'Meals Recorded',
                              '${state.mealsCount}/3',
                              Colors.orange,
                            ),
                            const Divider(),
                            _buildStatRow(
                              'Hygiene',
                              '${state.hygieneCount}/1',
                              Colors.blue,
                            ),
                            const Divider(),
                            _buildStatRow(
                              'Toileting',
                              '${state.toiletingCount}/7',
                              Colors.brown,
                            ),
                            const Divider(),
                            _buildStatRow(
                              'Exercises',
                              '${state.exerciseCount}/2',
                              Colors.green,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Export Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ExportService.exportAuditReport(state.recentLogs);
                        },
                        icon: const Icon(Icons.download),
                        label: const Text('Export Audit Report'),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Recent Activity
                    const Text(
                      'RECENT ACTIVITY',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.recentLogs.length,
                      itemBuilder: (context, index) {
                        final log = state.recentLogs[index];
                        return Card(
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: AppTheme.primaryColor,
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            title: Text('User ${log.userId}'),
                            subtitle: Text(
                                '${log.action} - ${log.tableName ?? 'N/A'}'),
                            trailing: Text(
                              log.timestamp.length > 16
                                  ? log.timestamp.substring(11, 16)
                                  : '--:--',
                              style: const TextStyle(
                                color: AppTheme.textSecondaryColor,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }

          return const Center(child: Text('No data available'));
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          NotificationService.showNotification(
            id: 99,
            title: 'Supervisor Alert',
            body: 'Check dashboard for updates.',
          );
        },
        icon: const Icon(Icons.notification_add),
        label: const Text('Test Alert'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildShiftCard({
    required String title,
    required String subtitle,
    required int vitals,
    required int expectedVitals,
    required MaterialColor color,
  }) {
    final isComplete = vitals >= expectedVitals;
    final progress = expectedVitals > 0
        ? (vitals / expectedVitals).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.access_time, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondaryColor,
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                isComplete ? Colors.green : color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vitals: $vitals/$expectedVitals',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isComplete ? Colors.green : AppTheme.errorColor,
              ),
            ),
            if (isComplete)
              Chip(
                label: const Text('COMPLETE'),
                backgroundColor: Colors.green[100],
                labelStyle: const TextStyle(color: Colors.green),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Text(label),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

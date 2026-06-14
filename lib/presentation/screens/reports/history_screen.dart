import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../domain/services/export_service.dart';
import '../../bloc/patient/patient_bloc.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    context.read<PatientBloc>().add(LoadHistoryData());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient History'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.favorite), text: 'Vitals'),
            Tab(icon: Icon(Icons.restaurant), text: 'Meals'),
            Tab(icon: Icon(Icons.shower), text: 'Hygiene'),
            Tab(icon: Icon(Icons.wc), text: 'Toileting'),
            Tab(icon: Icon(Icons.directions_run), text: 'Exercise'),
          ],
        ),
      ),
      body: BlocBuilder<PatientBloc, PatientState>(
        builder: (context, state) {
          if (state is PatientLoading) {
            return const LoadingIndicator(message: 'Loading history...');
          }

          if (state is PatientError) {
            return ErrorDisplay(
              message: state.message,
              onRetry: () {
                context.read<PatientBloc>().add(LoadHistoryData());
              },
            );
          }

          if (state is HistoryLoaded) {
            return TabBarView(
              controller: _tabController,
              children: [
                _buildVitalsList(state.vitals),
                _buildMealsList(state.meals),
                _buildHygieneList(state.hygiene),
                _buildToiletingList(state.toileting),
                _buildExerciseList(state.exercises),
              ],
            );
          }

          return const Center(child: Text('No data available'));
        },
      ),
    );
  }

  Widget _buildVitalsList(List<dynamic> vitals) {
    if (vitals.isEmpty) {
      return const Center(child: Text('No vitals recorded yet'));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () => ExportService.exportVitalsReport(vitals.cast()),
            icon: const Icon(Icons.download),
            label: const Text('Export Vitals Report'),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: vitals.length,
            itemBuilder: (context, index) {
              final v = vitals[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.red,
                    child: Icon(Icons.favorite, color: Colors.white),
                  ),
                  title: Text(
                      'BP: ${v.bloodPressureSys ?? '-'}/${v.bloodPressureDia ?? '-'}'),
                  subtitle: Text(
                      'Pulse: ${v.pulse ?? '-'} | Temp: ${v.temperature ?? '-'} | SpO2: ${v.spo2 ?? '-'}'),
                  trailing: Text(v.recordTime.toString().split('T')[0]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMealsList(List<dynamic> meals) {
    if (meals.isEmpty) {
      return const Center(child: Text('No meals recorded yet'));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () => ExportService.exportMealsReport(meals.cast()),
            icon: const Icon(Icons.download),
            label: const Text('Export Meals Report'),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final m = meals[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.orange,
                    child: Icon(Icons.restaurant, color: Colors.white),
                  ),
                  title: Text('${m.mealType.toUpperCase()} - ${m.amountEaten ?? 'N/A'}'),
                  subtitle: Text(m.foodDescription ?? 'No description'),
                  trailing: Text(m.mealDate),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHygieneList(List<dynamic> hygiene) {
    if (hygiene.isEmpty) {
      return const Center(child: Text('No hygiene records yet'));
    }

    return ListView.builder(
      itemCount: hygiene.length,
      itemBuilder: (context, index) {
        final h = hygiene[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.blue,
              child: Icon(Icons.shower, color: Colors.white),
            ),
            title: Text('${h.bathType} - ${h.skinCondition}'),
            subtitle: Text(h.notes ?? 'No notes'),
            trailing: Text(h.bathDate),
          ),
        );
      },
    );
  }

  Widget _buildToiletingList(List<dynamic> toileting) {
    if (toileting.isEmpty) {
      return const Center(child: Text('No toileting records yet'));
    }

    return ListView.builder(
      itemCount: toileting.length,
      itemBuilder: (context, index) {
        final t = toileting[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.brown,
              child: Icon(Icons.wc, color: Colors.white),
            ),
            title: Text('${t.type} - ${t.amount}'),
            subtitle: Text('Color: ${t.color}'),
            trailing: Text(t.recordDate),
          ),
        );
      },
    );
  }

  Widget _buildExerciseList(List<dynamic> exercises) {
    if (exercises.isEmpty) {
      return const Center(child: Text('No exercise records yet'));
    }

    return ListView.builder(
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final e = exercises[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.green,
              child: Icon(Icons.directions_run, color: Colors.white),
            ),
            title: Text(e.exerciseType),
            subtitle: Text(
                'Therapist: ${e.therapistName ?? 'N/A'} | Duration: ${e.durationMinutes ?? '-'} min'),
            trailing: Text(e.exerciseDate),
          ),
        );
      },
    );
  }
}

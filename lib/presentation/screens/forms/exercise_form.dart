import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/exercise_model.dart';
import '../../../domain/repositories/exercise_repository.dart';
import '../../bloc/auth/auth_bloc.dart';

class ExerciseForm extends StatefulWidget {
  const ExerciseForm({super.key});

  @override
  State<ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends State<ExerciseForm> {
  final _formKey = GlobalKey<FormState>();
  final _therapistController = TextEditingController();
  final _exercisesController = TextEditingController();
  final _responseController = TextEditingController();
  final _notesController = TextEditingController();
  final _durationController = TextEditingController();
  String _exerciseType = 'Physiotherapy';
  TimeOfDay _startTime = TimeOfDay.now();
  bool _isLoading = false;

  @override
  void dispose() {
    _therapistController.dispose();
    _exercisesController.dispose();
    _responseController.dispose();
    _notesController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _startTime = picked;
      });
    }
  }

  Future<void> _saveExercise() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = context.read<AuthBloc>().currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User not authenticated'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        return;
      }

      final exercise = ExerciseModel(
        recordedBy: user.id,
        exerciseDate: AppDateUtils.getTodayString(),
        exerciseType: _exerciseType,
        therapistName: _therapistController.text.isEmpty
            ? null
            : _therapistController.text,
        startTime: '${_startTime.hour}:${_startTime.minute}',
        durationMinutes: int.tryParse(_durationController.text),
        exercisesDone: _exercisesController.text.isEmpty
            ? null
            : _exercisesController.text,
        patientResponse: _responseController.text.isEmpty
            ? null
            : _responseController.text,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      await ExerciseRepository().saveExercise(exercise, user.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Exercise recorded successfully!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise Record'),
        backgroundColor: Colors.green[400],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                value: _exerciseType,
                decoration: const InputDecoration(
                  labelText: 'Exercise Type',
                  prefixIcon: Icon(Icons.fitness_center),
                ),
                items: [
                  'Physiotherapy',
                  'Occupational Therapy',
                  'Walking',
                  'Stretching',
                  'Other'
                ]
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _exerciseType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _therapistController,
                decoration: const InputDecoration(
                  labelText: 'Therapist Name',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),

              ListTile(
                leading: const Icon(Icons.access_time, color: Colors.green),
                title: const Text('Start Time'),
                subtitle: Text(_startTime.format(context)),
                trailing: const Icon(Icons.edit),
                onTap: _selectTime,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Duration (minutes)',
                  suffixText: 'min',
                  prefixIcon: Icon(Icons.timer),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _exercisesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Exercises Done',
                  hintText: 'List the exercises performed...',
                  prefixIcon: Icon(Icons.list),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _responseController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Patient Response',
                  hintText: 'How did the patient respond?',
                  prefixIcon: Icon(Icons.sentiment_satisfied),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveExercise,
                  icon: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _isLoading ? 'SAVING...' : 'SAVE EXERCISE RECORD',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[400],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

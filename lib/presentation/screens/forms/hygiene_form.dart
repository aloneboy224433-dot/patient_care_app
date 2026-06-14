import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/hygiene_model.dart';
import '../../../domain/repositories/hygiene_repository.dart';
import '../../bloc/auth/auth_bloc.dart';

class HygieneForm extends StatefulWidget {
  const HygieneForm({super.key});

  @override
  State<HygieneForm> createState() => _HygieneFormState();
}

class _HygieneFormState extends State<HygieneForm> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  String _bathType = 'Shower';
  String _skinCondition = 'Normal';
  TimeOfDay _bathTime = TimeOfDay.now();
  bool _isLoading = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _bathTime = picked;
      });
    }
  }

  Future<void> _saveHygiene() async {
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

      final hygiene = HygieneModel(
        recordedBy: user.id,
        bathDate: AppDateUtils.getTodayString(),
        bathTime: '${_bathTime.hour}:${_bathTime.minute}',
        bathType: _bathType,
        skinCondition: _skinCondition,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      await HygieneRepository().saveHygiene(hygiene, user.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hygiene recorded successfully!'),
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
        title: const Text('Hygiene Record'),
        backgroundColor: Colors.blue[400],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                leading: const Icon(Icons.access_time, color: Colors.blue),
                title: const Text('Bath Time'),
                subtitle: Text(_bathTime.format(context)),
                trailing: const Icon(Icons.edit),
                onTap: _selectTime,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _bathType,
                decoration: const InputDecoration(
                  labelText: 'Bath Type',
                  prefixIcon: Icon(Icons.shower),
                ),
                items: ['Shower', 'Bed Bath', 'Sponge Bath', 'Partial Bath']
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _bathType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _skinCondition,
                decoration: const InputDecoration(
                  labelText: 'Skin Condition',
                  prefixIcon: Icon(Icons.healing),
                ),
                items: ['Normal', 'Dry', 'Red', 'Rash', 'Bruised', 'Wound']
                    .map((condition) => DropdownMenuItem(
                          value: condition,
                          child: Text(condition),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _skinCondition = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _notesController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Any observations...',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveHygiene,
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
                    _isLoading ? 'SAVING...' : 'SAVE HYGIENE RECORD',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[400],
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

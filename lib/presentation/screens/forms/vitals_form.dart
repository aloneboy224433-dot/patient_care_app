import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/vitals_model.dart';
import '../../../domain/repositories/vitals_repository.dart';
import '../../bloc/auth/auth_bloc.dart';

class VitalsForm extends StatefulWidget {
  const VitalsForm({super.key});

  @override
  State<VitalsForm> createState() => _VitalsFormState();
}

class _VitalsFormState extends State<VitalsForm> {
  final _formKey = GlobalKey<FormState>();
  final _bpSysController = TextEditingController();
  final _bpDiaController = TextEditingController();
  final _pulseController = TextEditingController();
  final _respController = TextEditingController();
  final _tempController = TextEditingController();
  final _spo2Controller = TextEditingController();
  final _insulinController = TextEditingController();
  final _notesController = TextEditingController();
  String _insulinSite = 'Arm';
  String _shift = 'day';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _shift = AppDateUtils.getCurrentShift();
  }

  @override
  void dispose() {
    _bpSysController.dispose();
    _bpDiaController.dispose();
    _pulseController.dispose();
    _respController.dispose();
    _tempController.dispose();
    _spo2Controller.dispose();
    _insulinController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveVitals() async {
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

      final vitals = VitalsModel(
        recordedBy: user.id,
        shift: _shift,
        recordTime: DateTime.now().toIso8601String(),
        bloodPressureSys: int.tryParse(_bpSysController.text),
        bloodPressureDia: int.tryParse(_bpDiaController.text),
        pulse: int.tryParse(_pulseController.text),
        respiration: int.tryParse(_respController.text),
        temperature: double.tryParse(_tempController.text),
        spo2: int.tryParse(_spo2Controller.text),
        insulinDose: double.tryParse(_insulinController.text),
        insulinSite: _insulinSite,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      await VitalsRepository().saveVitals(vitals, user.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vitals recorded successfully!'),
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
        title: const Text('Vitals & Insulin'),
        backgroundColor: Colors.red[400],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, color: Colors.red),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Record Time',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondaryColor,
                            ),
                          ),
                          Text(
                            TimeOfDay.now().format(context),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Chip(
                        label: Text(
                          _shift == 'day' ? 'DAY SHIFT' : 'NIGHT SHIFT',
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor:
                            _shift == 'day' ? Colors.orange : Colors.indigo,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'VITAL SIGNS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _bpSysController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Systolic',
                        suffixText: 'mmHg',
                      ),
                      validator: (value) =>
                          Validators.integer(value, 'Systolic BP'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('/', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _bpDiaController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Diastolic',
                        suffixText: 'mmHg',
                      ),
                      validator: (value) =>
                          Validators.integer(value, 'Diastolic BP'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _pulseController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Pulse',
                        suffixText: 'bpm',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _respController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Respiration',
                        suffixText: '/min',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _tempController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Temperature',
                        suffixText: 'C',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _spo2Controller,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'SpO2',
                        suffixText: '%',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const Divider(thickness: 2),
              const SizedBox(height: 16),
              const Text(
                'INSULIN (G.I)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _insulinController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Dose',
                  suffixText: 'units',
                  prefixIcon: Icon(Icons.medication),
                ),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _insulinSite,
                decoration: const InputDecoration(
                  labelText: 'Injection Site',
                  prefixIcon: Icon(Icons.location_on),
                ),
                items: ['Arm', 'Abdomen', 'Thigh', 'Buttocks']
                    .map((site) => DropdownMenuItem(
                          value: site,
                          child: Text(site),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _insulinSite = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Any additional observations...',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveVitals,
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
                    _isLoading ? 'SAVING...' : 'SAVE RECORD',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[400],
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

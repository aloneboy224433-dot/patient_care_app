import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/toileting_model.dart';
import '../../../domain/repositories/toileting_repository.dart';
import '../../bloc/auth/auth_bloc.dart';

class ToiletingForm extends StatefulWidget {
  const ToiletingForm({super.key});

  @override
  State<ToiletingForm> createState() => _ToiletingFormState();
}

class _ToiletingFormState extends State<ToiletingForm> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  String _type = 'Urine';
  String _amount = 'Normal';
  String _color = 'Yellow';
  TimeOfDay _recordTime = TimeOfDay.now();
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
        _recordTime = picked;
      });
    }
  }

  Future<void> _saveToileting() async {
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

      final toileting = ToiletingModel(
        recordedBy: user.id,
        recordDate: AppDateUtils.getTodayString(),
        recordTime: '${_recordTime.hour}:${_recordTime.minute}',
        type: _type,
        amount: _amount,
        color: _color,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      await ToiletingRepository().saveToileting(toileting, user.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Toileting recorded successfully!'),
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
        title: const Text('Toileting Record'),
        backgroundColor: Colors.brown[400],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                leading: const Icon(Icons.access_time, color: Colors.brown),
                title: const Text('Record Time'),
                subtitle: Text(_recordTime.format(context)),
                trailing: const Icon(Icons.edit),
                onTap: _selectTime,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  prefixIcon: Icon(Icons.wc),
                ),
                items: ['Urine', 'Stool', 'Both', 'Incontinence']
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _type = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _amount,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixIcon: Icon(Icons.water_drop),
                ),
                items: ['Normal', 'Small', 'Large', 'None']
                    .map((amount) => DropdownMenuItem(
                          value: amount,
                          child: Text(amount),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _amount = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _color,
                decoration: const InputDecoration(
                  labelText: 'Color',
                  prefixIcon: Icon(Icons.color_lens),
                ),
                items: ['Yellow', 'Dark Yellow', 'Brown', 'Black', 'Red', 'Clear']
                    .map((color) => DropdownMenuItem(
                          value: color,
                          child: Text(color),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _color = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _notesController,
                maxLines: 3,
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
                  onPressed: _isLoading ? null : _saveToileting,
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
                    _isLoading ? 'SAVING...' : 'SAVE TOILETING RECORD',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.brown[400],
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

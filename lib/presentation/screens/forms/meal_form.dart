import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/meal_model.dart';
import '../../../domain/repositories/meal_repository.dart';
import '../../bloc/auth/auth_bloc.dart';

class MealForm extends StatefulWidget {
  const MealForm({super.key});

  @override
  State<MealForm> createState() => _MealFormState();
}

class _MealFormState extends State<MealForm> {
  final _formKey = GlobalKey<FormState>();
  final _foodController = TextEditingController();
  final _medNameController = TextEditingController();
  String _mealType = 'breakfast';
  String _amountEaten = 'all';
  File? _mealPhoto;
  bool _medicationGiven = false;
  TimeOfDay _mealTime = TimeOfDay.now();
  TimeOfDay? _medTime;
  bool _isLoading = false;

  @override
  void dispose() {
    _foodController.dispose();
    _medNameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() {
        _mealPhoto = File(picked.path);
      });
    }
  }

  Future<void> _selectTime(bool isMealTime) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isMealTime) {
          _mealTime = picked;
        } else {
          _medTime = picked;
        }
      });
    }
  }

  Future<void> _saveMeal() async {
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

      final meal = MealModel(
        recordedBy: user.id,
        mealDate: AppDateUtils.getTodayString(),
        mealType: _mealType,
        timeServed: '${_mealTime.hour}:${_mealTime.minute}',
        foodDescription: _foodController.text.isEmpty ? null : _foodController.text,
        amountEaten: _amountEaten,
        photoPath: _mealPhoto?.path,
        medicationGiven: _medicationGiven,
        medicationName: _medicationGiven ? _medNameController.text : null,
        medicationTime: _medTime != null
            ? '${_medTime!.hour}:${_medTime!.minute}'
            : null,
      );

      await MealRepository().saveMeal(meal, user.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Meal recorded successfully!'),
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
        title: const Text('Meal Record'),
        backgroundColor: Colors.orange[400],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'MEAL TYPE',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textSecondaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildMealTypeChip('Breakfast', Icons.free_breakfast),
                  const SizedBox(width: 8),
                  _buildMealTypeChip('Lunch', Icons.lunch_dining),
                  const SizedBox(width: 8),
                  _buildMealTypeChip('Dinner', Icons.dinner_dining),
                ],
              ),
              const SizedBox(height: 24),

              ListTile(
                leading: const Icon(Icons.access_time, color: Colors.orange),
                title: const Text('Time Served'),
                subtitle: Text(_mealTime.format(context)),
                trailing: const Icon(Icons.edit),
                onTap: () => _selectTime(true),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _foodController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Food Description',
                  hintText: 'Describe what was served...',
                  prefixIcon: Icon(Icons.restaurant_menu),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'AMOUNT EATEN',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textSecondaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildAmountChip('All', Icons.check_circle),
                  const SizedBox(width: 8),
                  _buildAmountChip('Half', Icons.remove_circle_outline),
                  const SizedBox(width: 8),
                  _buildAmountChip('Little', Icons.cancel_outlined),
                ],
              ),
              const SizedBox(height: 24),

              const Text(
                'MEAL PHOTO',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textSecondaryColor,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[400]!),
                  ),
                  child: _mealPhoto != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(_mealPhoto!, fit: BoxFit.cover),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt, size: 48, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('Tap to take photo'),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),

              const Divider(),
              CheckboxListTile(
                title: const Text(
                  'Medication Given After Meal',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Check if medication was administered'),
                value: _medicationGiven,
                onChanged: (value) {
                  setState(() {
                    _medicationGiven = value!;
                  });
                },
              ),
              if (_medicationGiven) ...[
                TextFormField(
                  controller: _medNameController,
                  decoration: const InputDecoration(
                    labelText: 'Medicine Name',
                    prefixIcon: Icon(Icons.medication),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Medication Time'),
                  subtitle: Text(_medTime?.format(context) ?? 'Not set'),
                  trailing: const Icon(Icons.edit),
                  onTap: () => _selectTime(false),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
              ],
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveMeal,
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
                    _isLoading ? 'SAVING...' : 'SAVE MEAL RECORD',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[400],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMealTypeChip(String type, IconData icon) {
    final isSelected = _mealType == type.toLowerCase();
    return Expanded(
      child: ChoiceChip(
        label: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 4),
            Text(type),
          ],
        ),
        selected: isSelected,
        onSelected: (_) {
          setState(() {
            _mealType = type.toLowerCase();
          });
        },
        selectedColor: Colors.orange[100],
        checkmarkColor: Colors.orange,
      ),
    );
  }

  Widget _buildAmountChip(String amount, IconData icon) {
    final isSelected = _amountEaten == amount.toLowerCase();
    return Expanded(
      child: ChoiceChip(
        label: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 4),
            Text(amount),
          ],
        ),
        selected: isSelected,
        onSelected: (_) {
          setState(() {
            _amountEaten = amount.toLowerCase();
          });
        },
        selectedColor: Colors.green[100],
        checkmarkColor: Colors.green,
      ),
    );
  }
}

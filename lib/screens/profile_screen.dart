import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/fitness_provider.dart';
import '../models/user_profile.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _heightController;
  late TextEditingController _targetWeightController;
  late TextEditingController _stepGoalController;
  late TextEditingController _waterGoalController;
  late TextEditingController _exerciseGoalController;
  late TextEditingController _calorieGoalController;

  String _selectedGender = 'Other';
  String _selectedActivityLevel = 'Moderate';

  @override
  void initState() {
    super.initState();
    final profile = Provider.of<FitnessProvider>(context, listen: false).userProfile;
    
    _nameController = TextEditingController(text: profile.name);
    _ageController = TextEditingController(text: profile.age.toString());
    _heightController = TextEditingController(text: profile.height.toString());
    _targetWeightController = TextEditingController(text: profile.targetWeight.toString());
    _stepGoalController = TextEditingController(text: profile.stepGoal.toString());
    _waterGoalController = TextEditingController(text: profile.waterGoal.toString());
    _exerciseGoalController = TextEditingController(text: profile.exerciseGoal.toString());
    _calorieGoalController = TextEditingController(text: profile.calorieGoal.toString());
    _selectedGender = profile.gender;
    _selectedActivityLevel = profile.activityLevel;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _targetWeightController.dispose();
    _stepGoalController.dispose();
    _waterGoalController.dispose();
    _exerciseGoalController.dispose();
    _calorieGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<FitnessProvider>(
        builder: (context, provider, child) {
          final profile = provider.userProfile;
          final todayData = provider.getTodayData();
          final currentWeight = todayData?.weight ?? 0.0;
          final bmi = currentWeight > 0 ? profile.calculateBMI(currentWeight) : 0.0;

          return SingleChildScrollView(
            child: Column(
              children: [
                // Profile Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppConstants.paddingLarge),
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white,
                        child: FaIcon(
                          FontAwesomeIcons.user,
                          size: 50,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        profile.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (currentWeight > 0) ...[
                        Text(
                          'BMI: ${bmi.toStringAsFixed(1)} (${profile.getBMICategory(bmi)})',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Profile Form
                Padding(
                  padding: const EdgeInsets.all(AppConstants.paddingMedium),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Personal Information', style: AppStyles.headingSmall),
                        const SizedBox(height: AppConstants.paddingMedium),
                        
                        _buildTextField(
                          controller: _nameController,
                          label: 'Name',
                          icon: FontAwesomeIcons.user,
                          isNumber: false,
                        ),
                        const SizedBox(height: AppConstants.paddingMedium),
                        
                        _buildTextField(
                          controller: _ageController,
                          label: 'Age',
                          icon: FontAwesomeIcons.cakeCandles,
                        ),
                        const SizedBox(height: AppConstants.paddingMedium),
                        
                        _buildDropdown(
                          label: 'Gender',
                          icon: FontAwesomeIcons.marsAndVenus,
                          value: _selectedGender,
                          items: ['Male', 'Female', 'Other'],
                          onChanged: (value) => setState(() => _selectedGender = value!),
                        ),
                        const SizedBox(height: AppConstants.paddingMedium),
                        
                        _buildTextField(
                          controller: _heightController,
                          label: 'Height (cm)',
                          icon: FontAwesomeIcons.rulerVertical,
                          isDecimal: true,
                        ),
                        const SizedBox(height: AppConstants.paddingMedium),
                        
                        _buildTextField(
                          controller: _targetWeightController,
                          label: 'Target Weight (kg)',
                          icon: FontAwesomeIcons.bullseye,
                          isDecimal: true,
                        ),
                        const SizedBox(height: AppConstants.paddingMedium),
                        
                        _buildDropdown(
                          label: 'Activity Level',
                          icon: FontAwesomeIcons.personRunning,
                          value: _selectedActivityLevel,
                          items: ['Sedentary', 'Light', 'Moderate', 'Active', 'Very Active'],
                          onChanged: (value) => setState(() => _selectedActivityLevel = value!),
                        ),

                        const SizedBox(height: AppConstants.paddingLarge),
                        const Text('Daily Goals', style: AppStyles.headingSmall),
                        const SizedBox(height: AppConstants.paddingMedium),
                        
                        _buildTextField(
                          controller: _stepGoalController,
                          label: 'Step Goal',
                          icon: FontAwesomeIcons.shoePrints,
                        ),
                        const SizedBox(height: AppConstants.paddingMedium),
                        
                        _buildTextField(
                          controller: _waterGoalController,
                          label: 'Water Goal (glasses)',
                          icon: FontAwesomeIcons.glassWater,
                        ),
                        const SizedBox(height: AppConstants.paddingMedium),
                        
                        _buildTextField(
                          controller: _exerciseGoalController,
                          label: 'Exercise Goal (minutes)',
                          icon: FontAwesomeIcons.dumbbell,
                        ),
                        const SizedBox(height: AppConstants.paddingMedium),
                        
                        _buildTextField(
                          controller: _calorieGoalController,
                          label: 'Calorie Goal',
                          icon: FontAwesomeIcons.fire,
                          isDecimal: true,
                        ),

                        const SizedBox(height: AppConstants.paddingLarge),
                        
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _saveProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Save Profile',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isNumber = true,
    bool isDecimal = false,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: FaIcon(icon, size: 20, color: AppColors.primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
      keyboardType: isNumber
          ? (isDecimal ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.number)
          : TextInputType.text,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: FaIcon(icon, size: 20, color: AppColors.primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
      items: items.map((String item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      final updatedProfile = UserProfile(
        name: _nameController.text,
        age: int.tryParse(_ageController.text) ?? 25,
        height: double.tryParse(_heightController.text) ?? 170,
        targetWeight: double.tryParse(_targetWeightController.text) ?? 70,
        stepGoal: int.tryParse(_stepGoalController.text) ?? 10000,
        waterGoal: int.tryParse(_waterGoalController.text) ?? 8,
        exerciseGoal: int.tryParse(_exerciseGoalController.text) ?? 30,
        calorieGoal: double.tryParse(_calorieGoalController.text) ?? 2000,
        gender: _selectedGender,
        activityLevel: _selectedActivityLevel,
      );

      Provider.of<FitnessProvider>(context, listen: false).updateProfile(updatedProfile);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      
      Navigator.pop(context);
    }
  }
}

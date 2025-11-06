import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import '../providers/fitness_provider.dart';
import '../models/fitness_data.dart';
import '../utils/constants.dart';
import '../widgets/stat_card.dart';
import '../widgets/progress_ring.dart';
import '../widgets/quick_action_button.dart';
import 'package:uuid/uuid.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize provider when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FitnessProvider>(context, listen: false).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer<FitnessProvider>(
          builder: (context, provider, child) {
            final todayData = provider.getTodayData();
            final profile = provider.userProfile;

            return RefreshIndicator(
              onRefresh: () async {
                await provider.initialize();
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // App Bar
                  SliverAppBar(
                    expandedHeight: 120,
                    floating: false,
                    pinned: true,
                    backgroundColor: AppColors.primary,
                    flexibleSpace: FlexibleSpaceBar(
                      title: Text(
                        'Hi, ${profile.name}!',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      background: Container(
                        decoration: const BoxDecoration(
                          gradient: AppColors.primaryGradient,
                        ),
                      ),
                    ),
                    actions: [
                      IconButton(
                        icon: const Icon(Icons.person, color: Colors.white),
                        onPressed: () async {
                          await Navigator.pushNamed(context, '/profile');
                          // Force rebuild to show updated profile name
                          if (context.mounted) {
                            setState(() {});
                          }
                        },
                      ),
                    ],
                  ),

                  // Date Display
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.paddingMedium),
                      child: Text(
                        DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now()),
                        style: AppStyles.bodyMedium,
                      ),
                    ),
                  ),

                  // Progress Rings
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.paddingMedium,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(AppConstants.paddingLarge),
                        decoration: AppStyles.cardDecoration,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            ProgressRing(
                              value: todayData?.steps ?? 0,
                              goal: profile.stepGoal,
                              label: 'Steps',
                              color: AppColors.primary,
                              icon: FontAwesomeIcons.shoePrints,
                            ),
                            ProgressRing(
                              value: todayData?.waterGlasses ?? 0,
                              goal: profile.waterGoal,
                              label: 'Water',
                              color: AppColors.secondary,
                              icon: FontAwesomeIcons.glassWater,
                            ),
                            ProgressRing(
                              value: todayData?.exerciseMinutes ?? 0,
                              goal: profile.exerciseGoal,
                              label: 'Exercise',
                              color: AppColors.accent,
                              icon: FontAwesomeIcons.dumbbell,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppConstants.paddingLarge),
                  ),

                  // Quick Actions
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.paddingMedium,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Quick Actions',
                            style: AppStyles.headingSmall,
                          ),
                          const SizedBox(height: AppConstants.paddingMedium),
                          Row(
                            children: [
                              Expanded(
                                child: QuickActionButton(
                                  icon: FontAwesomeIcons.plus,
                                  label: 'Log Activity',
                                  color: AppColors.primary,
                                  onTap: () => _showAddDataDialog(context, provider),
                                ),
                              ),
                              const SizedBox(width: AppConstants.paddingMedium),
                              Expanded(
                                child: QuickActionButton(
                                  icon: FontAwesomeIcons.chartLine,
                                  label: 'Statistics',
                                  color: AppColors.secondary,
                                  onTap: () {
                                    Navigator.pushNamed(context, '/statistics');
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.paddingMedium),
                          Row(
                            children: [
                              Expanded(
                                child: QuickActionButton(
                                  icon: FontAwesomeIcons.history,
                                  label: 'History',
                                  color: AppColors.accent,
                                  onTap: () {
                                    Navigator.pushNamed(context, '/history');
                                  },
                                ),
                              ),
                              const SizedBox(width: AppConstants.paddingMedium),
                              Expanded(
                                child: QuickActionButton(
                                  icon: FontAwesomeIcons.trophy,
                                  label: 'Achievements',
                                  color: AppColors.warning,
                                  onTap: () {
                                    Navigator.pushNamed(context, '/achievements');
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppConstants.paddingLarge),
                  ),

                  // Today's Stats
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.paddingMedium,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Today\'s Stats',
                            style: AppStyles.headingSmall,
                          ),
                          const SizedBox(height: AppConstants.paddingMedium),
                          Row(
                            children: [
                              Expanded(
                                child: StatCard(
                                  icon: FontAwesomeIcons.fire,
                                  label: 'Calories',
                                  value: '${todayData?.caloriesBurned.toInt() ?? 0}',
                                  unit: 'kcal',
                                  color: AppColors.error,
                                ),
                              ),
                              const SizedBox(width: AppConstants.paddingMedium),
                              Expanded(
                                child: StatCard(
                                  icon: FontAwesomeIcons.route,
                                  label: 'Distance',
                                  value: '${todayData?.distance.toStringAsFixed(1) ?? 0}',
                                  unit: 'km',
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.paddingMedium),
                          Row(
                            children: [
                              Expanded(
                                child: StatCard(
                                  icon: FontAwesomeIcons.heartPulse,
                                  label: 'Heart Rate',
                                  value: '${todayData?.heartRate ?? 0}',
                                  unit: 'bpm',
                                  color: AppColors.accent,
                                ),
                              ),
                              const SizedBox(width: AppConstants.paddingMedium),
                              Expanded(
                                child: StatCard(
                                  icon: FontAwesomeIcons.weightScale,
                                  label: 'Weight',
                                  value: '${todayData?.weight.toStringAsFixed(1) ?? 0}',
                                  unit: 'kg',
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppConstants.paddingLarge),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Calculate calories based on steps and exercise
  double _calculateCalories(int steps, int exerciseMinutes) {
    // Average: 0.04 calories per step + 5 calories per minute of exercise
    double stepCalories = steps * 0.04;
    double exerciseCalories = exerciseMinutes * 5.0;
    return stepCalories + exerciseCalories;
  }

  // Calculate distance based on steps
  double _calculateDistance(int steps) {
    // Average step length is 0.762 meters, so 1 km = ~1312 steps
    return steps / 1312.0;
  }

  void _showAddDataDialog(BuildContext context, FitnessProvider provider) {
    final stepsController = TextEditingController();
    final waterController = TextEditingController();
    final exerciseController = TextEditingController();
    final caloriesController = TextEditingController();
    final distanceController = TextEditingController();
    final heartRateController = TextEditingController();
    final weightController = TextEditingController();
    final notesController = TextEditingController();

    final todayData = provider.getTodayData();
    
    // Don't pre-fill - we want to ADD new values, not update existing ones
    // Controllers start empty so user enters NEW activity to add

    // Function to update calculated fields based on NEW input
    void updateCalculatedFields() {
      final newSteps = int.tryParse(stepsController.text) ?? 0;
      final newExercise = int.tryParse(exerciseController.text) ?? 0;
      
      final calories = _calculateCalories(newSteps, newExercise);
      final distance = _calculateDistance(newSteps);
      
      caloriesController.text = calories.toStringAsFixed(0);
      distanceController.text = distance.toStringAsFixed(1);
    }

    // Add listeners to auto-calculate
    stepsController.addListener(updateCalculatedFields);
    exerciseController.addListener(updateCalculatedFields);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: AppConstants.paddingMedium,
            right: AppConstants.paddingMedium,
            top: AppConstants.paddingMedium,
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: AppConstants.paddingMedium),
              const Text(
                'Log Today\'s Activity',
                style: AppStyles.headingMedium,
              ),
              const SizedBox(height: AppConstants.paddingSmall),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Calories & Distance are auto-calculated based on Steps & Exercise time',
                        style: AppStyles.bodySmall.copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.paddingLarge),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: stepsController,
                        label: 'Steps',
                        icon: FontAwesomeIcons.shoePrints,
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                      _buildTextField(
                        controller: waterController,
                        label: 'Water (glasses)',
                        icon: FontAwesomeIcons.glassWater,
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                      _buildTextField(
                        controller: exerciseController,
                        label: 'Exercise (minutes)',
                        icon: FontAwesomeIcons.dumbbell,
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                      _buildTextField(
                        controller: caloriesController,
                        label: 'Calories Burned (Auto-calculated)',
                        icon: FontAwesomeIcons.fire,
                        readOnly: true,
                        isDecimal: true,
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                      _buildTextField(
                        controller: distanceController,
                        label: 'Distance (km) (Auto-calculated)',
                        icon: FontAwesomeIcons.route,
                        isDecimal: true,
                        readOnly: true,
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                      _buildTextField(
                        controller: heartRateController,
                        label: 'Heart Rate (bpm)',
                        icon: FontAwesomeIcons.heartPulse,
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                      _buildTextField(
                        controller: weightController,
                        label: 'Weight (kg)',
                        icon: FontAwesomeIcons.weightScale,
                        isDecimal: true,
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                      _buildTextField(
                        controller: notesController,
                        label: 'Notes',
                        icon: FontAwesomeIcons.noteSticky,
                        maxLines: 3,
                        isNumber: false,
                      ),
                      const SizedBox(height: AppConstants.paddingLarge),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            // Get new values from input
                            final newSteps = int.tryParse(stepsController.text) ?? 0;
                            final newWater = int.tryParse(waterController.text) ?? 0;
                            final newExercise = int.tryParse(exerciseController.text) ?? 0;
                            final newCalories = double.tryParse(caloriesController.text) ?? 0;
                            final newDistance = double.tryParse(distanceController.text) ?? 0;
                            final newHeartRate = int.tryParse(heartRateController.text) ?? 0;
                            final newWeight = double.tryParse(weightController.text) ?? 0;
                            final newNotes = notesController.text;

                            // ADD to existing values
                            final existingSteps = todayData?.steps ?? 0;
                            final existingWater = todayData?.waterGlasses ?? 0;
                            final existingExercise = todayData?.exerciseMinutes ?? 0;
                            final existingCalories = todayData?.caloriesBurned ?? 0;
                            final existingDistance = todayData?.distance ?? 0;
                            
                            // For heart rate and weight, use new value if provided, otherwise keep existing
                            final finalHeartRate = newHeartRate > 0 ? newHeartRate : (todayData?.heartRate ?? 0);
                            final finalWeight = newWeight > 0 ? newWeight : (todayData?.weight ?? 0);
                            
                            // Combine notes
                            String? finalNotes;
                            if (todayData?.notes != null && newNotes.isNotEmpty) {
                              finalNotes = '${todayData!.notes}\n$newNotes';
                            } else if (newNotes.isNotEmpty) {
                              finalNotes = newNotes;
                            } else {
                              finalNotes = todayData?.notes;
                            }

                            final data = FitnessData(
                              id: todayData?.id ?? const Uuid().v4(),
                              date: DateTime.now(),
                              steps: existingSteps + newSteps,
                              waterGlasses: existingWater + newWater,
                              exerciseMinutes: existingExercise + newExercise,
                              caloriesBurned: existingCalories + newCalories,
                              distance: existingDistance + newDistance,
                              heartRate: finalHeartRate,
                              weight: finalWeight,
                              notes: finalNotes,
                            );

                            provider.addOrUpdateTodayData(data);
                            Navigator.pop(context);
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Activity added successfully!'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Add Activity',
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
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    bool isNumber = true,
    bool isDecimal = false,
    bool readOnly = false,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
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
        filled: readOnly,
        fillColor: readOnly ? Colors.grey[100] : null,
      ),
      keyboardType: isNumber
          ? (isDecimal ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.number)
          : TextInputType.text,
      maxLines: maxLines,
    );
  }
}

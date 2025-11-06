import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import '../providers/fitness_provider.dart';
import '../utils/constants.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _showClearDialog(context),
          ),
        ],
      ),
      body: Consumer<FitnessProvider>(
        builder: (context, provider, child) {
          if (provider.fitnessHistory.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FaIcon(
                    FontAwesomeIcons.clockRotateLeft,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No history yet',
                    style: AppStyles.headingMedium,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Start logging your fitness activities!',
                    style: AppStyles.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            itemCount: provider.fitnessHistory.length,
            itemBuilder: (context, index) {
              final data = provider.fitnessHistory[index];
              return _buildHistoryCard(context, data, provider);
            },
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, data, FitnessProvider provider) {
    final isToday = DateTime.now().difference(data.date).inDays == 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
      decoration: AppStyles.cardDecoration,
      child: ExpansionTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isToday ? AppColors.primary.withValues(alpha: 0.1) : AppColors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                DateFormat('dd').format(data.date),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isToday ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              Text(
                DateFormat('MMM').format(data.date),
                style: TextStyle(
                  fontSize: 10,
                  color: isToday ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        title: Text(
          isToday ? 'Today' : DateFormat('EEEE').format(data.date),
          style: AppStyles.headingSmall,
        ),
        subtitle: Text(
          '${data.steps} steps • ${data.waterGlasses} glasses',
          style: AppStyles.bodySmall,
        ),
        trailing: IconButton(
          icon: const FaIcon(FontAwesomeIcons.trashCan, size: 16),
          color: AppColors.error,
          onPressed: () => _showDeleteDialog(context, data, provider),
        ),
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: Column(
              children: [
                _buildDetailRow(
                  FontAwesomeIcons.shoePrints,
                  'Steps',
                  '${data.steps}',
                  AppColors.primary,
                ),
                _buildDetailRow(
                  FontAwesomeIcons.glassWater,
                  'Water',
                  '${data.waterGlasses} glasses',
                  AppColors.secondary,
                ),
                _buildDetailRow(
                  FontAwesomeIcons.dumbbell,
                  'Exercise',
                  '${data.exerciseMinutes} min',
                  AppColors.accent,
                ),
                _buildDetailRow(
                  FontAwesomeIcons.fire,
                  'Calories',
                  '${data.caloriesBurned.toInt()} kcal',
                  AppColors.error,
                ),
                _buildDetailRow(
                  FontAwesomeIcons.route,
                  'Distance',
                  '${data.distance.toStringAsFixed(1)} km',
                  AppColors.success,
                ),
                _buildDetailRow(
                  FontAwesomeIcons.heartPulse,
                  'Heart Rate',
                  '${data.heartRate} bpm',
                  AppColors.accent,
                ),
                _buildDetailRow(
                  FontAwesomeIcons.weightScale,
                  'Weight',
                  '${data.weight.toStringAsFixed(1)} kg',
                  AppColors.primary,
                ),
                if (data.notes != null && data.notes!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            FaIcon(
                              FontAwesomeIcons.noteSticky,
                              size: 12,
                              color: AppColors.textSecondary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Notes',
                              style: AppStyles.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          data.notes!,
                          style: AppStyles.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: FaIcon(icon, size: 14, color: color),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: AppStyles.bodyMedium),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, data, FitnessProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry'),
        content: const Text('Are you sure you want to delete this entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteData(data);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Entry deleted'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All History'),
        content: const Text('This will permanently delete all your fitness history. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<FitnessProvider>(context, listen: false).clearAllData();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All history cleared'),
                  backgroundColor: AppColors.warning,
                ),
              );
            },
            child: const Text('Clear All', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

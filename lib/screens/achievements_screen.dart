import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import '../providers/fitness_provider.dart';
import '../utils/constants.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  IconData _getIconFromName(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'walking':
        return FontAwesomeIcons.personWalking;
      case 'running':
        return FontAwesomeIcons.personRunning;
      case 'water':
        return FontAwesomeIcons.glassWater;
      case 'dumbbell':
        return FontAwesomeIcons.dumbbell;
      case 'fire':
        return FontAwesomeIcons.fire;
      default:
        return FontAwesomeIcons.trophy;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Achievements'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<FitnessProvider>(
        builder: (context, provider, child) {
          final achievements = provider.achievements;
          final unlockedCount = achievements.where((a) => a.isUnlocked).length;

          return Column(
            children: [
              // Progress Header
              Container(
                margin: const EdgeInsets.all(AppConstants.paddingMedium),
                padding: const EdgeInsets.all(AppConstants.paddingLarge),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const FaIcon(
                          FontAwesomeIcons.trophy,
                          color: Colors.amber,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '$unlockedCount / ${achievements.length}',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Achievements Unlocked',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: achievements.isEmpty ? 0 : unlockedCount / achievements.length,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation(Colors.amber),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),

              // Achievements List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingMedium,
                  ),
                  itemCount: achievements.length,
                  itemBuilder: (context, index) {
                    final achievement = achievements[index];
                    return _buildAchievementCard(achievement);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAchievementCard(achievement) {
    final isUnlocked = achievement.isUnlocked;
    final progress = achievement.progress.clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
      decoration: AppStyles.cardDecoration.copyWith(
        color: isUnlocked ? Colors.amber.shade50 : AppColors.cardBackground,
        border: isUnlocked
            ? Border.all(color: Colors.amber.shade200, width: 2)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Row(
          children: [
            // Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: isUnlocked
                    ? Colors.amber.shade100
                    : AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: FaIcon(
                  _getIconFromName(achievement.iconName),
                  size: 28,
                  color: isUnlocked ? Colors.amber.shade700 : AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          achievement.title,
                          style: AppStyles.headingSmall.copyWith(
                            color: isUnlocked ? Colors.amber.shade900 : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (isUnlocked)
                        const FaIcon(
                          FontAwesomeIcons.circleCheck,
                          color: Colors.green,
                          size: 20,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    achievement.description,
                    style: AppStyles.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  // Progress Bar
                  if (!isUnlocked) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.divider,
                        valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${achievement.currentValue} / ${achievement.targetValue}',
                      style: AppStyles.bodySmall,
                    ),
                  ] else ...[
                    Text(
                      'Unlocked on ${DateFormat('MMM dd, yyyy').format(achievement.unlockedDate!)}',
                      style: AppStyles.bodySmall.copyWith(
                        color: Colors.amber.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import '../providers/fitness_provider.dart';
import '../utils/constants.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _selectedDays = 7;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Statistics'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<FitnessProvider>(
        builder: (context, provider, child) {
          final data = provider.getLastNDays(_selectedDays);
          final averages = provider.getWeeklyAverages();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Time Period Selector
                Container(
                  padding: const EdgeInsets.all(AppConstants.paddingSmall),
                  decoration: AppStyles.cardDecoration,
                  child: Row(
                    children: [
                      _buildPeriodButton('7D', 7),
                      _buildPeriodButton('14D', 14),
                      _buildPeriodButton('30D', 30),
                      _buildPeriodButton('90D', 90),
                    ],
                  ),
                ),

                const SizedBox(height: AppConstants.paddingLarge),

                // Weekly Averages
                const Text('Weekly Averages', style: AppStyles.headingSmall),
                const SizedBox(height: AppConstants.paddingMedium),
                
                Row(
                  children: [
                    Expanded(
                      child: _buildAverageCard(
                        'Steps',
                        averages['steps']!.toInt().toString(),
                        FontAwesomeIcons.shoePrints,
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppConstants.paddingMedium),
                    Expanded(
                      child: _buildAverageCard(
                        'Water',
                        averages['water']!.toInt().toString(),
                        FontAwesomeIcons.glassWater,
                        AppColors.secondary,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: AppConstants.paddingMedium),
                
                Row(
                  children: [
                    Expanded(
                      child: _buildAverageCard(
                        'Exercise',
                        '${averages['exercise']!.toInt()} min',
                        FontAwesomeIcons.dumbbell,
                        AppColors.accent,
                      ),
                    ),
                    const SizedBox(width: AppConstants.paddingMedium),
                    Expanded(
                      child: _buildAverageCard(
                        'Calories',
                        averages['calories']!.toInt().toString(),
                        FontAwesomeIcons.fire,
                        AppColors.error,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppConstants.paddingLarge),

                // Steps Chart
                const Text('Steps Progress', style: AppStyles.headingSmall),
                const SizedBox(height: AppConstants.paddingMedium),
                Container(
                  height: 250,
                  padding: const EdgeInsets.all(AppConstants.paddingMedium),
                  decoration: AppStyles.cardDecoration,
                  child: data.isEmpty
                      ? const Center(child: Text('No data available'))
                      : LineChart(
                          _buildLineChartData(
                            data.reversed.toList(),
                            (d) => d.steps.toDouble(),
                            AppColors.primary,
                          ),
                        ),
                ),

                const SizedBox(height: AppConstants.paddingLarge),

                // Water Chart
                const Text('Water Intake', style: AppStyles.headingSmall),
                const SizedBox(height: AppConstants.paddingMedium),
                Container(
                  height: 250,
                  padding: const EdgeInsets.all(AppConstants.paddingMedium),
                  decoration: AppStyles.cardDecoration,
                  child: data.isEmpty
                      ? const Center(child: Text('No data available'))
                      : BarChart(
                          _buildBarChartData(
                            data.reversed.toList(),
                            (d) => d.waterGlasses.toDouble(),
                            AppColors.secondary,
                          ),
                        ),
                ),

                const SizedBox(height: AppConstants.paddingLarge),

                // Calories Chart
                const Text('Calories Burned', style: AppStyles.headingSmall),
                const SizedBox(height: AppConstants.paddingMedium),
                Container(
                  height: 250,
                  padding: const EdgeInsets.all(AppConstants.paddingMedium),
                  decoration: AppStyles.cardDecoration,
                  child: data.isEmpty
                      ? const Center(child: Text('No data available'))
                      : LineChart(
                          _buildLineChartData(
                            data.reversed.toList(),
                            (d) => d.caloriesBurned,
                            AppColors.error,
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

  Widget _buildPeriodButton(String label, int days) {
    final isSelected = _selectedDays == days;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedDays = days),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAverageCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: AppStyles.cardDecoration.copyWith(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FaIcon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(label, style: AppStyles.bodySmall),
        ],
      ),
    );
  }

  LineChartData _buildLineChartData(
    List data,
    double Function(dynamic) getValue,
    Color color,
  ) {
    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 1,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: AppColors.divider,
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 1,
            getTitlesWidget: (value, meta) {
              if (value.toInt() >= 0 && value.toInt() < data.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    DateFormat('dd').format(data[value.toInt()].date),
                    style: AppStyles.bodySmall,
                  ),
                );
              }
              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: null,
            reservedSize: 42,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: AppStyles.bodySmall,
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: (data.length - 1).toDouble(),
      minY: 0,
      lineBarsData: [
        LineChartBarData(
          spots: data
              .asMap()
              .entries
              .map((e) => FlSpot(e.key.toDouble(), getValue(e.value)))
              .toList(),
          isCurved: true,
          color: color,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            color: color.withValues(alpha: 0.1),
          ),
        ),
      ],
    );
  }

  BarChartData _buildBarChartData(
    List data,
    double Function(dynamic) getValue,
    Color color,
  ) {
    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: 15,
      barTouchData: BarTouchData(enabled: false),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, meta) {
              if (value.toInt() >= 0 && value.toInt() < data.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    DateFormat('dd').format(data[value.toInt()].date),
                    style: AppStyles.bodySmall,
                  ),
                );
              }
              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: 3,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: AppStyles.bodySmall,
              );
            },
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      barGroups: data.asMap().entries.map((e) {
        return BarChartGroupData(
          x: e.key,
          barRods: [
            BarChartRodData(
              toY: getValue(e.value),
              color: color,
              width: 16,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ],
        );
      }).toList(),
    );
  }
}

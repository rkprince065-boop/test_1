import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class TutorAnalyticsScreen extends StatefulWidget {
  const TutorAnalyticsScreen({super.key});

  @override
  State<TutorAnalyticsScreen> createState() => _TutorAnalyticsScreenState();
}

class _TutorAnalyticsScreenState extends State<TutorAnalyticsScreen> {
  // 1. Mock Data for the Tutorial
  // In a production app, you would aggregate this data from your Firestore 'bookings' collection
  // where status == 'completed' and filter by the last 7 days.
  final List<double> weeklyEarnings = [400, 1200, 800, 2500, 1500, 3000, 2800];
  final List<String> days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    // Calculate total for the top summary
    final double totalWeekEarnings = weeklyEarnings.fold(0, (sum, item) => sum + item);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Insights'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.grey.shade50,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 2. High-Level Summary Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                ],
              ),
              child: Column(
                children: [
                  const Text('Earnings This Week', style: TextStyle(color: Colors.grey, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(
                    '৳${totalWeekEarnings.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(20)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_upward, color: Colors.green, size: 16),
                        SizedBox(width: 4),
                        Text('+14% from last week', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            const Text('Earnings Trend', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),

            // 3. The Interactive Line Chart
            Container(
              height: 300,
              padding: const EdgeInsets.only(right: 24, left: 12, top: 24, bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                ],
              ),
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false), // Hide the grid lines for a cleaner modern look
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          // Map the X axis values (0-6) to the days of the week
                          if (value.toInt() >= 0 && value.toInt() < days.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(days[value.toInt()], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          // Format the Y axis labels (e.g., 1000 -> 1k)
                          if (value == 0) return const Text('');
                          return Text('${(value / 1000).toStringAsFixed(1)}k', 
                            style: const TextStyle(color: Colors.grey, fontSize: 12)
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: 6,
                  minY: 0,
                  maxY: 4000,
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(weeklyEarnings.length, (index) {
                        return FlSpot(index.toDouble(), weeklyEarnings[index]);
                      }),
                      isCurved: true, // Makes the line smooth instead of jagged
                      color: Colors.blue.shade600,
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false), // Hide the dots until clicked
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.blue.withOpacity(0.1), // Beautiful gradient fill under the line
                      ),
                    ),
                  ],
                  // Adds a tooltip when you tap on the graph
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          return LineTooltipItem(
                            '৳${spot.y.toInt()}',
                            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class GrowthTrackingImprovedWidget extends StatefulWidget {
  final String babyId;
  final int month;

  const GrowthTrackingImprovedWidget({
    super.key,
    required this.babyId,
    required this.month,
  });

  @override
  State<GrowthTrackingImprovedWidget> createState() =>
      _GrowthTrackingImprovedWidgetState();
}

class _GrowthTrackingImprovedWidgetState
    extends State<GrowthTrackingImprovedWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<int, Map<String, dynamic>> growthData = {};
  double? currentWeight;
  double? currentHeight;
  double? currentHeadCircumference;
  String note = '';
  bool isLoading = true;
  String selectedChart = 'weight'; // 'weight', 'height', 'head'

  @override
  void initState() {
    super.initState();
    _loadGrowthData();
  }

  Future<void> _loadGrowthData() async {
    try {
      final doc = await _firestore
          .collection('families')
          .doc(widget.babyId)
          .get();
      if (doc.exists) {
        final data = doc.data();
        final Map<String, dynamic>? tracking = data?['growthTracking'];
        if (tracking != null) {
          tracking.forEach((key, value) {
            final intMonth = int.tryParse(key);
            if (intMonth != null) {
              growthData[intMonth] = {
                'weight': (value['weight'] as num?)?.toDouble() ?? 0,
                'height': (value['height'] as num?)?.toDouble() ?? 0,
                'headCircumference':
                    (value['headCircumference'] as num?)?.toDouble() ?? 0,
                'note': value['note'] ?? '',
                'timestamp':
                    value['timestamp'] ?? DateTime.now().toIso8601String(),
              };
            }
          });
          setState(() {
            currentWeight = growthData[widget.month]?['weight'];
            currentHeight = growthData[widget.month]?['height'];
            currentHeadCircumference =
                growthData[widget.month]?['headCircumference'];
            note = growthData[widget.month]?['note'] ?? '';
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
          });
        }
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _saveGrowthData(
    double weight,
    double height,
    double headCircumference,
    String note,
  ) async {
    try {
      final docRef = _firestore.collection('families').doc(widget.babyId);
      await docRef.set({
        'growthTracking': {
          widget.month.toString(): {
            'weight': weight,
            'height': height,
            'headCircumference': headCircumference,
            'note': note,
            'timestamp': DateTime.now().toIso8601String(),
          },
        },
      }, SetOptions(merge: true));

      // Update local state
      setState(() {
        currentWeight = weight;
        currentHeight = height;
        currentHeadCircumference = headCircumference;
        this.note = note;
      });

      _loadGrowthData(); // Reload after save

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Growth data saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save growth data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showInputDialog() {
    final weightController = TextEditingController(
      text: currentWeight?.toString() ?? '',
    );
    final heightController = TextEditingController(
      text: currentHeight?.toString() ?? '',
    );
    final headController = TextEditingController(
      text: currentHeadCircumference?.toString() ?? '',
    );
    final noteController = TextEditingController(text: note);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Month ${widget.month} Growth Data'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: weightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Weight (kg)',
                  prefixIcon: Icon(Icons.monitor_weight),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: heightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Height (cm)',
                  prefixIcon: Icon(Icons.height),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: headController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Head Circumference (cm)',
                  prefixIcon: Icon(Icons.face),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (mood, behavior, etc.)',
                  prefixIcon: Icon(Icons.note),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final w = double.tryParse(weightController.text);
              final h = double.tryParse(heightController.text);
              final hc = double.tryParse(headController.text) ?? 0.0;
              final n = noteController.text;

              if (w != null && h != null && w > 0 && h > 0) {
                _saveGrowthData(w, h, hc, n);
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Please enter valid weight and height values',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildChart() {
    if (growthData.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.show_chart, size: 48, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No growth data available',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              SizedBox(height: 8),
              Text(
                'Add your first measurement to see the chart!',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    List<FlSpot> weightSpots = [];
    List<FlSpot> heightSpots = [];
    List<FlSpot> headSpots = [];

    growthData.forEach((month, data) {
      final weight = data['weight'] ?? 0.0;
      final height = data['height'] ?? 0.0;
      final head = data['headCircumference'] ?? 0.0;
      if (weight > 0) weightSpots.add(FlSpot(month.toDouble(), weight));
      if (height > 0) heightSpots.add(FlSpot(month.toDouble(), height));
      if (head > 0) headSpots.add(FlSpot(month.toDouble(), head));
    });

    if (weightSpots.isEmpty && heightSpots.isEmpty && headSpots.isEmpty) {
      return const Center(child: Text('No valid growth data to display'));
    }

    return Column(
      children: [
        // Chart type selector
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildChartSelector('Weight', 'weight', Colors.pink),
            _buildChartSelector('Height', 'height', Colors.blue),
            _buildChartSelector('Head', 'head', Colors.green),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: LineChart(
            LineChartData(
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, meta) => Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'M${value.toInt()}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (val, _) => Text(
                      val.toStringAsFixed(1),
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: Colors.grey.shade300),
              ),
              gridData: FlGridData(
                show: true,
                drawHorizontalLine: true,
                drawVerticalLine: true,
                horizontalInterval: selectedChart == 'height' ? 5 : 1,
                verticalInterval: 1,
                getDrawingHorizontalLine: (value) =>
                    FlLine(color: Colors.grey.shade200, strokeWidth: 1),
                getDrawingVerticalLine: (value) =>
                    FlLine(color: Colors.grey.shade200, strokeWidth: 1),
              ),
              lineBarsData: _getLineBarsData(
                weightSpots,
                heightSpots,
                headSpots,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChartSelector(String label, String value, Color color) {
    final isSelected = selectedChart == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedChart = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color, width: 2),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  List<LineChartBarData> _getLineBarsData(
    List<FlSpot> weightSpots,
    List<FlSpot> heightSpots,
    List<FlSpot> headSpots,
  ) {
    List<LineChartBarData> bars = [];

    if (selectedChart == 'weight' && weightSpots.isNotEmpty) {
      bars.add(
        LineChartBarData(
          spots: weightSpots,
          isCurved: true,
          color: Colors.pink,
          barWidth: 4,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) =>
                FlDotCirclePainter(
                  radius: 6,
                  color: Colors.pink,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                ),
          ),
          belowBarData: BarAreaData(
            show: true,
            color: Colors.pink.withOpacity(0.1),
          ),
        ),
      );
    } else if (selectedChart == 'height' && heightSpots.isNotEmpty) {
      bars.add(
        LineChartBarData(
          spots: heightSpots,
          isCurved: true,
          color: Colors.blue,
          barWidth: 4,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) =>
                FlDotCirclePainter(
                  radius: 6,
                  color: Colors.blue,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                ),
          ),
          belowBarData: BarAreaData(
            show: true,
            color: Colors.blue.withOpacity(0.1),
          ),
        ),
      );
    } else if (selectedChart == 'head' && headSpots.isNotEmpty) {
      bars.add(
        LineChartBarData(
          spots: headSpots,
          isCurved: true,
          color: Colors.green,
          barWidth: 4,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) =>
                FlDotCirclePainter(
                  radius: 6,
                  color: Colors.green,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                ),
          ),
          belowBarData: BarAreaData(
            show: true,
            color: Colors.green.withOpacity(0.1),
          ),
        ),
      );
    }

    return bars;
  }

  String _getGrowthBadge(double weight, double height) {
    if (weight > 7.5) return '🎉 Strong Baby!';
    if (height > 65) return '📏 Tall Baby!';
    if (weight > 0 || height > 0) return '✅ Growing Well!';
    return '';
  }

  String _getGrowthTip() {
    if (currentWeight == null || currentHeight == null)
      return "Add baby's data to get growth insights!";
    if (currentWeight! < 4.0) return "Consider checking feeding routine.";
    if (currentWeight! > 7.0 && widget.month < 6)
      return "Baby is gaining weight quickly. Great job!";
    return "Keep monitoring monthly. Baby seems healthy.";
  }

  String _predictNext(double? prev, double? current) {
    if (prev == null || current == null) return "-";
    final diff = current - prev;
    return (current + diff).toStringAsFixed(1);
  }

  Widget _buildMeasurementCard(
    String title,
    String value,
    IconData icon,
    Color color,
    String? change,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          if (change != null) ...[
            const SizedBox(height: 4),
            Text(
              change,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading growth data...'),
          ],
        ),
      );
    }

    final previousWeight = growthData[widget.month - 1]?['weight'];
    final previousHeight = growthData[widget.month - 1]?['height'];
    final hasCurrentData = currentWeight != null && currentHeight != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with month indicator
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.purple.shade400],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.child_care, color: Colors.white, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      'Month ${widget.month} Growth',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  hasCurrentData ? 'Data recorded ✓' : 'No data yet',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Current measurements cards
          if (hasCurrentData) ...[
            Row(
              children: [
                Expanded(
                  child: _buildMeasurementCard(
                    'Weight',
                    '${currentWeight!.toStringAsFixed(1)} kg',
                    Icons.monitor_weight,
                    Colors.pink,
                    previousWeight != null
                        ? '${(currentWeight! - previousWeight).toStringAsFixed(1)} kg from last month'
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMeasurementCard(
                    'Height',
                    '${currentHeight!.toStringAsFixed(1)} cm',
                    Icons.height,
                    Colors.blue,
                    previousHeight != null
                        ? '${(currentHeight! - previousHeight).toStringAsFixed(1)} cm from last month'
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildMeasurementCard(
              'Head Circumference',
              currentHeadCircumference != null
                  ? '${currentHeadCircumference!.toStringAsFixed(1)} cm'
                  : 'Not recorded',
              Icons.face,
              Colors.green,
              null,
            ),
            const SizedBox(height: 24),
          ],

          // Growth chart
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📈 Growth Chart',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SizedBox(height: 300, child: _buildChart()),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Growth insights
          if (hasCurrentData) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb, color: Colors.amber.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Growth Insights',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _getGrowthBadge(currentWeight ?? 0, currentHeight ?? 0),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getGrowthTip(),
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Predictions
          if (hasCurrentData &&
              (previousWeight != null || previousHeight != null)) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.purple.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.trending_up, color: Colors.purple.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Next Month Prediction',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (previousWeight != null)
                    Text(
                      'Weight: ${_predictNext(previousWeight, currentWeight)} kg',
                    ),
                  if (previousHeight != null)
                    Text(
                      'Height: ${_predictNext(previousHeight, currentHeight)} cm',
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Notes section
          if (note.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.note, color: Colors.blue.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Notes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    note,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Action button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              icon: Icon(hasCurrentData ? Icons.edit : Icons.add),
              onPressed: _showInputDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
              ),
              label: Text(
                hasCurrentData ? 'Edit Growth Data' : 'Add Growth Data',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Motivational message
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '👼 "Every day I grow a little more!"',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.green.shade700,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

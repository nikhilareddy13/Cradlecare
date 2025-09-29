import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class GrowthTrackingWidget extends StatefulWidget {
  final String babyId;
  final int month;

  const GrowthTrackingWidget({
    super.key,
    required this.babyId,
    required this.month,
  });

  @override
  State<GrowthTrackingWidget> createState() => _GrowthTrackingWidgetState();
}

class _GrowthTrackingWidgetState extends State<GrowthTrackingWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<int, Map<String, dynamic>> growthData = {};
  double? currentWeight;
  double? currentHeight;
  double? currentHeadCircumference;
  String note = '';
  bool isLoading = true;
  bool showWeightChart = true;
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
      // Handle error loading growth data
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
          const SnackBar(content: Text('Growth data saved successfully!')),
        );
      }
    } catch (e) {
      // Handle error saving growth data
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save growth data. Please try again.'),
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
        title: const Text('Enter Growth Data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Weight input
            TextField(
              controller: weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
            ),
            // Height input
            TextField(
              controller: heightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Height (cm)'),
            ),
            // Head circumference input (missing before)
            TextField(
              controller: headController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Head Circumference (cm)',
              ),
            ),
            // Note input
            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: 'Baby’s mood/note'),
            ),
          ],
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
              final hc = double.tryParse(headController.text);
              final n = noteController.text;

              if (w != null &&
                  h != null &&
                  hc != null &&
                  w > 0 &&
                  h > 0 &&
                  hc > 0) {
                _saveGrowthData(w, h, hc, n);
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Please enter valid values for all measurements',
                    ),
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
      return const Center(
        child: Text('No growth data available. Add your first measurement!'),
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
        const SizedBox(height: 10),
        Expanded(
          child: LineChart(
            LineChartData(
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, meta) => Text(
                      'M${value.toInt()}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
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
                horizontalInterval: 1,
                verticalInterval: 1,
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
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedChart = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selectedChart == value ? color : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selectedChart == value ? Colors.white : color,
            fontWeight: FontWeight.bold,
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
          barWidth: 3,
          dotData: FlDotData(show: true),
          belowBarData: BarAreaData(show: false),
        ),
      );
    } else if (selectedChart == 'height' && heightSpots.isNotEmpty) {
      bars.add(
        LineChartBarData(
          spots: heightSpots,
          isCurved: true,
          color: Colors.blue,
          barWidth: 3,
          dotData: FlDotData(show: true),
          belowBarData: BarAreaData(show: false),
        ),
      );
    } else if (selectedChart == 'head' && headSpots.isNotEmpty) {
      bars.add(
        LineChartBarData(
          spots: headSpots,
          isCurved: true,
          color: Colors.green,
          barWidth: 3,
          dotData: FlDotData(show: true),
          belowBarData: BarAreaData(show: false),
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

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());

    final previousWeight = growthData[widget.month - 1]?['weight'];
    final previousHeight = growthData[widget.month - 1]?['height'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Baby Growth Chart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        SizedBox(
          height: 200,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: _buildChart(),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Month ${widget.month} Entry:',
          style: const TextStyle(fontSize: 16),
        ),
        Text('Weight: ${currentWeight ?? "-"} kg'),
        Text('Height: ${currentHeight ?? "-"} cm'),
        Text('Head Circumference: ${currentHeadCircumference ?? "-"} cm'),
        Text('Note: ${note.isNotEmpty ? note : "-"}'),
        const SizedBox(height: 6),
        Text('👶 ${_getGrowthBadge(currentWeight ?? 0, currentHeight ?? 0)}'),
        const SizedBox(height: 6),
        Text('💡 Tip: ${_getGrowthTip()}'),
        const SizedBox(height: 6),
        Text('🔮 Prediction (Month ${widget.month + 1}):'),
        Text('→ Weight: ${_predictNext(previousWeight, currentWeight)} kg'),
        Text('→ Height: ${_predictNext(previousHeight, currentHeight)} cm'),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          icon: const Icon(Icons.edit),
          onPressed: _showInputDialog,
          label: const Text('Add / Edit Data'),
        ),
        const SizedBox(height: 20),
        const Text(
          '👼 “Yay! I’m growing strong!”',
          style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
        ),
      ],
    );
  }
}

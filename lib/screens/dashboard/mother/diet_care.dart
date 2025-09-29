// diet_care_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DietCarePage extends StatefulWidget {
  const DietCarePage({super.key});

  @override
  State<DietCarePage> createState() => _DietCarePageState();
}

class _DietCarePageState extends State<DietCarePage> {
  final user = FirebaseAuth.instance.currentUser;
  String preference = 'Veg';
  bool breastfeeding = true;
  List<String> allergies = [];
  int waterIntake = 0;

  final List<String> meals = ['Breakfast', 'Lunch', 'Dinner', 'Snacks'];
  final Map<String, List<String>> mealSuggestions = {
    'Veg': [
      'Oats with fruits',
      'Dal and rice with veggies',
      'Paneer sandwich',
      'Dry fruits and buttermilk'
    ],
    'Non-Veg': [
      'Egg sandwich',
      'Grilled chicken with rice',
      'Fish curry with roti',
      'Boiled eggs & yogurt'
    ],
    'Vegan': [
      'Avocado toast',
      'Quinoa salad',
      'Lentil soup with rice',
      'Nuts and coconut water'
    ]
  };

  final List<String> tips = [
    "Drink 8-10 glasses of water daily",
    "Include iron-rich foods like spinach",
    "Eat protein-rich meals to aid recovery",
    "Don’t skip meals - small, frequent portions help"
  ];

  final List<String> expertTips = [
    "A calcium-rich diet helps in postpartum bone recovery",
    "Fenugreek helps increase breast milk supply",
    "Avoid processed sugars – choose fruits instead",
    "Include Omega-3 for baby’s brain development"
  ];

  void _toggleAllergy(String item) {
    setState(() {
      if (allergies.contains(item)) {
        allergies.remove(item);
      } else {
        allergies.add(item);
      }
    });
  }

  Widget _buildHeaderCard() {
    return Card(
      color: Colors.lightBlue.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Diet Suggestions",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Preference:"),
                DropdownButton<String>(
                  value: preference,
                  items: ['Veg', 'Non-Veg', 'Vegan']
                      .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                      .toList(),
                  onChanged: (val) => setState(() => preference = val!),
                )
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Breastfeeding:"),
                Switch(
                  value: breastfeeding,
                  onChanged: (val) => setState(() => breastfeeding = val),
                  activeColor: Colors.pinkAccent,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildMealSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: meals.map((meal) {
        final suggestion = mealSuggestions[preference]![meals.indexOf(meal)];
        return Card(
          color: Colors.orange.shade50,
          margin: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            title: Text(meal, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(suggestion),
            trailing: const Icon(Icons.fastfood_rounded, color: Colors.orange),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWaterTracker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Water Intake", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          children: List.generate(8, (index) {
            final filled = index < waterIntake;
            return GestureDetector(
              onTap: () => setState(() => waterIntake = index + 1),
              child: Icon(
                filled ? Icons.water_drop : Icons.water_drop_outlined,
                size: 30,
                color: filled ? Colors.blueAccent : Colors.grey,
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        Text("$waterIntake / 8 glasses")
      ],
    );
  }

  Widget _buildAllergyFilter() {
    final items = ['Milk', 'Nuts', 'Gluten'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Allergy Filter", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          children: items.map((e) => FilterChip(
                label: Text(e),
                selected: allergies.contains(e),
                onSelected: (_) => _toggleAllergy(e),
                selectedColor: Colors.red.shade100,
              )).toList(),
        )
      ],
    );
  }

  Widget _buildTipsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Daily Nutrition Tips", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...tips.map((tip) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: Colors.green),
                  const SizedBox(width: 6),
                  Expanded(child: Text(tip)),
                ],
              ),
            ))
      ],
    );
  }

  Widget _buildExpertAdviceCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Doctor’s Nutrition Notes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...expertTips.map((tip) => Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 3,
              child: ListTile(
                leading: const Icon(Icons.lightbulb, color: Colors.amber),
                title: Text(tip),
              ),
            ))
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E0),
      appBar: AppBar(
        backgroundColor: Colors.orangeAccent,
        title: const Text("Diet Care for Mom"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 10),
            _buildMealSuggestions(),
            const SizedBox(height: 20),
            _buildWaterTracker(),
            const SizedBox(height: 20),
            _buildTipsSection(),
            const SizedBox(height: 20),
            _buildExpertAdviceCards(),
            const SizedBox(height: 20),
            _buildAllergyFilter(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

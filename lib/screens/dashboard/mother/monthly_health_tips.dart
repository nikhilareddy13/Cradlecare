import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MonthlyHealthTipsPage extends StatefulWidget {
  const MonthlyHealthTipsPage({super.key});

  @override
  State<MonthlyHealthTipsPage> createState() => _MonthlyHealthTipsPageState();
}

class _MonthlyHealthTipsPageState extends State<MonthlyHealthTipsPage> {
  int currentMonth = 1;
  Map<String, dynamic> tips = {};
  final Map<int, TextEditingController> noteControllers = {};

  @override
  void initState() {
    super.initState();
    loadTips();
  }

  void loadTips() {
    setState(() {
      tips = _monthTips[currentMonth]!;
      noteControllers.putIfAbsent(currentMonth, () => TextEditingController());
    });
  }

  void changeMonth(int delta) {
    setState(() {
      currentMonth = (currentMonth + delta).clamp(1, 12);
      tips = _monthTips[currentMonth]!;
      noteControllers.putIfAbsent(currentMonth, () => TextEditingController());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade50,
      appBar: AppBar(
        title: const Text("Monthly Health Tips"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios),
                  onPressed: () => changeMonth(-1),
                ),
                Text(
                  "Month $currentMonth",
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios),
                  onPressed: () => changeMonth(1),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: [
                  _buildTipSection("🔄 Physical Tips", tips['physical']),
                  _buildTipSection("🧠 Mental Tips", tips['mental']),
                  _buildTipSection("🍎 Nutrition Tips", tips['nutrition']),
                  _buildTipSection("🧘 Lifestyle Tips", tips['lifestyle']),
                  _buildVideoSection("📺 Video Guides", tips['videos']),
                  const SizedBox(height: 16),
                  const Text("📝 Your Notes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: noteControllers[currentMonth],
                    decoration: const InputDecoration(
                      hintText: 'Write anything important or something to remember...',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTipSection(String title, List<String>? tipsList) {
    if (tipsList == null || tipsList.isEmpty) {
      return const SizedBox.shrink();
    }
    return ExpansionTile(
      title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      children: tipsList
          .map((tip) => ListTile(
                leading: const Icon(Icons.check_circle_outline, color: Colors.pink),
                title: Text(tip),
              ))
          .toList(),
    );
  }

  Widget _buildVideoSection(String title, List<dynamic>? videos) {
    if (videos == null || videos.isEmpty) return const SizedBox.shrink();

    return ExpansionTile(
      title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      children: videos.map<Widget>((video) {
        return ListTile(
          leading: const Icon(Icons.play_circle_fill, color: Colors.redAccent),
          title: Text(video['title']),
          onTap: () async {
            final url = Uri.parse(video['url']);
            if (await canLaunchUrl(url)) {
              await launchUrl(url, mode: LaunchMode.externalApplication);
            } else {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Could not launch video")),
                );
              }
            }
          },
        );
      }).toList(),
    );
  }
}

final Map<int, Map<String, dynamic>> _monthTips = {
  1: {
    'physical': ['Rest and let your body heal.', 'Avoid heavy lifting.', 'Use warm compresses for soreness.'],
    'mental': ['Talk to loved ones about how you’re feeling.', 'Postpartum blues are common — seek help if needed.'],
    'nutrition': ['Stay hydrated — 3L/day.', 'Eat iron-rich foods.', 'Continue prenatal vitamins.'],
    'lifestyle': ['Sleep when baby sleeps.', 'Keep a simple daily routine.'],
    'videos': [
      {'title': 'Postpartum Care Basics', 'url': 'https://youtu.be/VIDEO_ID1'},
      {'title': 'Healing After Delivery', 'url': 'https://youtu.be/VIDEO_ID2'},
    ],
  },
  2: {
    'physical': ['Start light walks.', 'Track bleeding and check for unusual pain.'],
    'mental': ['Practice mindfulness.', 'Accept support when offered.'],
    'nutrition': ['Eat small meals often.', 'Add lentils, leafy greens, and protein.'],
    'lifestyle': ['Take 30 minutes daily for self.', 'Avoid overexertion.'],
    'videos': [
      {'title': 'Light Exercises for New Moms', 'url': 'https://youtu.be/VIDEO_ID3'},
    ],
  },
  3: {
    'physical': ['Resume basic stretching.', 'Monitor hair fall, it’s normal.'],
    'mental': ['Keep journaling.', 'Address any signs of depression.'],
    'nutrition': ['Eat high-calcium foods.', 'Cut back on caffeine.'],
    'lifestyle': ['Engage in a relaxing hobby.', 'Step outside for fresh air.'],
    'videos': [
      {'title': 'Postnatal Stretching', 'url': 'https://youtu.be/VIDEO_ID4'},
    ],
  },
  4: {
    'physical': ['Try postnatal yoga.', 'Do pelvic floor exercises.'],
    'mental': ['Talk to other moms.', 'Create a weekly plan.'],
    'nutrition': ['Snack on fruits and seeds.', 'Avoid processed snacks.'],
    'lifestyle': ['Add light routines for baby & self.', 'Celebrate small wins.'],
    'videos': [
      {'title': 'Pelvic Floor Exercises', 'url': 'https://youtu.be/VIDEO_ID5'},
    ],
  },
  5: {
    'physical': ['Start light bodyweight workouts.', 'Work on posture while feeding.'],
    'mental': ['Take 10 minutes for quiet daily.', 'Celebrate your progress.'],
    'nutrition': ['Increase fiber intake.', 'Add omega-3 foods like flax seeds.'],
    'lifestyle': ['Reintroduce a short walk daily.', 'Read a book or listen to music.'],
    'videos': [
      {'title': 'Bodyweight Workouts for Moms', 'url': 'https://youtu.be/VIDEO_ID6'},
    ],
  },
  6: {
    'physical': ['Start mild core strengthening.', 'Practice mindful breathing.'],
    'mental': ['Reflect on your journey.', 'Create gratitude entries.'],
    'nutrition': ['Consume vitamin D & calcium.', 'Avoid too much sugar.'],
    'lifestyle': ['Try 1 self-care activity/week.', 'Get fresh air every morning.'],
    'videos': [
      {'title': 'Core Strengthening', 'url': 'https://youtu.be/VIDEO_ID7'},
    ],
  },
  7: {
    'physical': ['Lift light weights safely.', 'Use proper ergonomics for lifting baby.'],
    'mental': ['Attend a support group.', 'Start positive affirmations.'],
    'nutrition': ['Include leafy greens & berries.', 'Drink herbal teas.'],
    'lifestyle': ['Watch a motivational video.', 'Dress up for yourself.'],
    'videos': [
      {'title': 'Weight Lifting for Moms', 'url': 'https://youtu.be/VIDEO_ID8'},
    ],
  },
  8: {
    'physical': ['Continue strengthening exercises.', 'Take breaks between chores.'],
    'mental': ['Set small weekly goals.', 'Share laughs with baby.'],
    'nutrition': ['Start meal prepping.', 'Add probiotics for digestion.'],
    'lifestyle': ['Try baby yoga.', 'Take evening walks with family.'],
    'videos': [
      {'title': 'Meal Prepping Tips', 'url': 'https://youtu.be/VIDEO_ID9'},
    ],
  },
  9: {
    'physical': ['Monitor period return.', 'Do pelvic strengthening.'],
    'mental': ['Talk openly about intimacy fears.', 'Prioritize emotional check-ins.'],
    'nutrition': ['Track iron levels.', 'Limit caffeine post lunch.'],
    'lifestyle': ['Plan a family outing.', 'Take a short solo walk.'],
    'videos': [
      {'title': 'Pelvic Strengthening', 'url': 'https://youtu.be/VIDEO_ID10'},
    ],
  },
  10: {
    'physical': ['Stretch in morning daily.', 'Work on energy levels.'],
    'mental': ['Reflect on milestones.', 'Make vision board.'],
    'nutrition': ['Eat seasonal fruits.', 'Drink 2–3L water daily.'],
    'lifestyle': ['Revisit hobbies.', 'Have uninterrupted tea time.'],
    'videos': [
      {'title': 'Seasonal Fruits Benefits', 'url': 'https://youtu.be/VIDEO_ID11'},
    ],
  },
  11: {
    'physical': ['Keep good hydration habits.', 'Build endurance slowly.'],
    'mental': ['Practice meditation.', 'Unplug from tech sometimes.'],
    'nutrition': ['Avoid fast food.', 'Start planning balanced meals.'],
    'lifestyle': ['Write a letter to your baby.', 'Try a beauty/self-pamper routine.'],
    'videos': [
      {'title': 'Meditation Guide', 'url': 'https://youtu.be/VIDEO_ID12'},
    ],
  },
  12: {
    'physical': ['Schedule annual health check.', 'Track fitness level.'],
    'mental': ['Reflect on your transformation.', 'Celebrate your strength!'],
    'nutrition': ['Plan sustainable eating.', 'Avoid excess carbs.'],
    'lifestyle': ['Create a family photo book.', 'Set new personal goals.'],
    'videos': [
      {'title': 'Annual Health Check Tips', 'url': 'https://youtu.be/VIDEO_ID13'},
    ],
  },
};

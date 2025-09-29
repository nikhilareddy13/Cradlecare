// Month-specific baby data used across dashboard features
// Note: Values are approximate typical ranges based on widely available pediatric references.
// Always verify with your pediatrician for individual guidance.

class BabyMonthData {
  final int month;
  final String summary;
  final String feeding;
  final String sleep;
  final List<String> milestones;
  final String growth; // typical weight/length/head ranges

  const BabyMonthData({
    required this.month,
    required this.summary,
    required this.feeding,
    required this.sleep,
    required this.milestones,
    required this.growth,
  });

  static final Map<int, BabyMonthData> _data = {
    1: BabyMonthData(
      month: 1,
      summary:
          'Newborn adjusting to life outside the womb. Focus on feeding cues, bonding, and safe sleep.',
      feeding:
          'Breast milk or formula on demand, typically every 2–3 hours (8–12 feeds/day). Average intake ~45–90 ml (1.5–3 oz) per feed.'
          ' Watch for hunger cues (rooting, hand-to-mouth).',
      sleep:
          'Total 14–17 hours/day. Short sleep cycles, frequent night wakings. Always place baby on their back to sleep.',
      milestones: [
        'Lifts head briefly during tummy time',
        'Focuses on faces at close range (20–30 cm)',
        'Startles to loud sounds',
        'Hands often in fists',
      ],
      growth:
          'Typical: Weight 3.6–5.0 kg; Length 50–56 cm; Head circ. 34–38 cm.',
    ),
    2: BabyMonthData(
      month: 2,
      summary:
          'Growing alertness and first social smiles emerge. Neck control improving.',
      feeding:
          'Breast/formula on demand every 3 hours on average. Intake often 60–120 ml (2–4 oz) per feed.',
      sleep:
          'Total 14–16 hours/day. Begin gentle day-night routine; more predictable patterns may start.',
      milestones: [
        'Social smile',
        'Tracks objects briefly',
        'Improved head control during tummy time',
      ],
      growth:
          'Typical: Weight 4.5–6.0 kg; Length 54–60 cm; Head circ. 36–40 cm.',
    ),
    3: BabyMonthData(
      month: 3,
      summary:
          'More interaction and cooing. Stronger neck; spends more time awake.',
      feeding:
          'Breast/formula ~6–8 feeds/day. Intake 90–150 ml (3–5 oz) per feed. No solids yet.',
      sleep:
          'Total 14–16 hours/day. Longer night stretches may appear; 3–5 naps/day.',
      milestones: [
        'Cooing and gurgling sounds',
        'Brings hands to mouth',
        'Holds head steadier when supported',
      ],
      growth:
          'Typical: Weight 5.4–6.8 kg; Length 57–63 cm; Head circ. 38–42 cm.',
    ),
    4: BabyMonthData(
      month: 4,
      summary:
          'Rolling beginnings and stronger core. Increased social engagement.',
      feeding:
          'Breast/formula ~5–7 feeds/day. Intake 120–180 ml (4–6 oz). Discuss solids timing with pediatrician (usually closer to 6 months).',
      sleep:
          'Total 12–16 hours/day. 3–4 naps; regression may occur as sleep cycles mature.',
      milestones: [
        'Rolls tummy-to-back (some)',
        'Laughs and squeals',
        'Brings hands together; grasps toys briefly',
      ],
      growth:
          'Typical: Weight 6.0–7.5 kg; Length 60–66 cm; Head circ. 40–43 cm.',
    ),
    5: BabyMonthData(
      month: 5,
      summary: 'Stronger grasp and curiosity. May roll both ways soon.',
      feeding:
          'Breast/formula ~5–6 feeds/day. Intake 120–210 ml (4–7 oz). Solids may begin next month if ready.',
      sleep: 'Total 12–15 hours/day. 3 naps common; bedtime routine helpful.',
      milestones: [
        'Rolls back-to-tummy (some)',
        'Reaches and grasps intentionally',
        'Laughs, blows raspberries',
      ],
      growth:
          'Typical: Weight 6.5–8.0 kg; Length 62–68 cm; Head circ. 41–44 cm.',
    ),
    6: BabyMonthData(
      month: 6,
      summary:
          'Half-year mark! Many start solids if showing readiness (sitting with support, good head control).',
      feeding:
          'Breast/formula remains primary. Begin iron-rich solids 1–2 times/day if ready. Offer small soft spoon-fed portions.',
      sleep:
          'Total 12–15 hours/day. 2–3 naps; some consolidate longer night sleep.',
      milestones: [
        'Sits with support',
        'Transfers objects hand-to-hand',
        'Babbles (ba, da)',
      ],
      growth:
          'Typical: Weight 7.0–8.5 kg; Length 64–70 cm; Head circ. 42–45 cm.',
    ),
    7: BabyMonthData(
      month: 7,
      summary:
          'Mobility increases; more exploration. Expand solids variety and textures.',
      feeding:
          'Breast/formula plus 2–3 solid meals/day. Include iron-rich foods, purees/soft finger foods as safe.',
      sleep:
          'Total 12–15 hours/day. Often 2–3 naps. Separation anxiety may affect sleep.',
      milestones: [
        'Sits without support (many)',
        'Reaches and rakes small objects',
        'Responds to name',
      ],
      growth:
          'Typical: Weight 7.5–9.0 kg; Length 66–72 cm; Head circ. 43–46 cm.',
    ),
    8: BabyMonthData(
      month: 8,
      summary:
          'Crawling or army-crawling may begin. Stronger hand coordination.',
      feeding:
          'Breast/formula + 2–3 solid meals/day. Introduce varied textures; encourage self-feeding with safe pieces.',
      sleep:
          'Total 12–15 hours/day. Typically 2 naps. Maintain consistent routines.',
      milestones: [
        'Crawls/rocks on hands and knees (many)',
        'Pincer grasp emerging',
        'Babbling chains (mamama, bababa)',
      ],
      growth:
          'Typical: Weight 7.8–9.5 kg; Length 67–74 cm; Head circ. 44–47 cm.',
    ),
    9: BabyMonthData(
      month: 9,
      summary: 'More mobility and curiosity. Pulling to stand may start.',
      feeding:
          'Breast/formula + 3 small solid meals/day. Include protein, fruits/veggies, grains; offer water in sippy cup.',
      sleep:
          'Total 12–15 hours/day. Usually 2 naps. Night wakings may occur during new skills.',
      milestones: [
        'Pulls to stand (many)',
        'Cruises with support (some)',
        'Understands “no” and simple gestures',
      ],
      growth:
          'Typical: Weight 8.0–10.0 kg; Length 68–76 cm; Head circ. 44–47.5 cm.',
    ),
    10: BabyMonthData(
      month: 10,
      summary:
          'Cruising around furniture more common. Communication through gestures grows.',
      feeding:
          'Breast/formula + 3 meals and 1–2 snacks. Encourage self-feeding; avoid choking hazards.',
      sleep:
          'Total 12–14 hours/day. Generally 2 naps. Consistency helps through mobility leaps.',
      milestones: [
        'Cruises along furniture',
        'Waves, claps',
        'Says simple syllables with intent (mama/dada, may be non-specific)',
      ],
      growth:
          'Typical: Weight 8.2–10.3 kg; Length 69–77 cm; Head circ. 45–48 cm.',
    ),
    11: BabyMonthData(
      month: 11,
      summary:
          'Standing briefly without support for some. Strong imitation and play.',
      feeding:
          'Breast/formula + 3 meals and 2 snacks. Offer diverse textures; small soft pieces; allergen foods per guidance.',
      sleep: 'Total 12–14 hours/day. 2 naps trending toward 1 later.',
      milestones: [
        'Stands briefly unaided (some)',
        'Pincer grasp refined',
        'Understands simple commands with gestures',
      ],
      growth:
          'Typical: Weight 8.4–10.6 kg; Length 70–78 cm; Head circ. 45–48.5 cm.',
    ),
    12: BabyMonthData(
      month: 12,
      summary:
          'First birthday! Some take first steps. Transition to whole milk may begin if recommended.',
      feeding:
          'Breast/formula + family-style meals. Discuss whole cow’s milk transition at 12 months per pediatrician advice.',
      sleep: 'Total 12–14 hours/day. Often 2 naps, some moving toward 1 nap.',
      milestones: [
        'First steps (some)',
        'Says 1–3 words with meaning',
        'Points, imitates actions, engages in simple play',
      ],
      growth:
          'Typical: Weight 8.5–11.0 kg; Length 71–80 cm; Head circ. 46–49 cm.',
    ),
  };

  static BabyMonthData get(int month) {
    final m = month.clamp(1, 12);
    return _data[m] ?? _data[1]!;
  }
}

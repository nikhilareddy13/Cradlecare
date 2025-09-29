import 'dart:math';
import 'cry_analysis_service.dart';

/// Test class for the cry analysis service
class CryAnalysisTest {
  /// Generates sample audio data for testing
  static List<double> generateSampleCryAudio({
    required String cryType,
    double duration = 3.0,
    int sampleRate = 16000,
  }) {
    final length = (duration * sampleRate).toInt();
    final audioData = <double>[];
    final random = Random();

    // Generate different patterns based on cry type
    switch (cryType.toLowerCase()) {
      case 'hunger':
        // Rhythmic pattern with medium frequency
        for (int i = 0; i < length; i++) {
          final t = i / sampleRate;
          final baseFreq =
              400 + 50 * sin(2 * pi * 2 * t); // Varying around 400Hz
          final amplitude =
              0.7 + 0.3 * sin(2 * pi * 0.5 * t); // Rhythmic amplitude
          audioData.add(
            amplitude * sin(2 * pi * baseFreq * t) + random.nextDouble() * 0.1,
          );
        }
        break;

      case 'pain':
        // High-pitched, intense pattern
        for (int i = 0; i < length; i++) {
          final t = i / sampleRate;
          final baseFreq =
              600 + 100 * random.nextDouble(); // High frequency with variation
          final amplitude = 0.9; // High intensity
          audioData.add(
            amplitude * sin(2 * pi * baseFreq * t) + random.nextDouble() * 0.2,
          );
        }
        break;

      case 'tiredness':
        // Lower frequency, intermittent pattern
        for (int i = 0; i < length; i++) {
          final t = i / sampleRate;
          final baseFreq = 250 + 50 * sin(2 * pi * 0.3 * t); // Lower frequency
          final amplitude =
              0.5 + 0.4 * (sin(2 * pi * 0.2 * t) > 0 ? 1 : 0.2); // Intermittent
          audioData.add(
            amplitude * sin(2 * pi * baseFreq * t) + random.nextDouble() * 0.05,
          );
        }
        break;

      case 'attention':
        // Moderate frequency, communicative pattern
        for (int i = 0; i < length; i++) {
          final t = i / sampleRate;
          final baseFreq =
              350 + 25 * sin(2 * pi * 1.5 * t); // Moderate frequency
          final amplitude = 0.6; // Moderate intensity
          audioData.add(
            amplitude * sin(2 * pi * baseFreq * t) + random.nextDouble() * 0.08,
          );
        }
        break;

      case 'overstimulation':
        // Erratic pattern with varying frequency
        for (int i = 0; i < length; i++) {
          final t = i / sampleRate;
          final baseFreq =
              300 + 200 * random.nextDouble(); // Very erratic frequency
          final amplitude =
              0.4 + 0.5 * random.nextDouble(); // Erratic amplitude
          audioData.add(
            amplitude * sin(2 * pi * baseFreq * t) + random.nextDouble() * 0.15,
          );
        }
        break;

      default:
        // Generic cry pattern
        for (int i = 0; i < length; i++) {
          final t = i / sampleRate;
          final baseFreq = 400;
          final amplitude = 0.7;
          audioData.add(
            amplitude * sin(2 * pi * baseFreq * t) + random.nextDouble() * 0.1,
          );
        }
    }

    return audioData;
  }

  /// Tests the cry analysis service with sample data
  static Future<void> testCryAnalysis() async {
    print('🧪 Testing Baby Cry Analysis Service...\n');

    final cryTypes = [
      'hunger',
      'pain',
      'tiredness',
      'attention',
      'overstimulation',
    ];

    for (final cryType in cryTypes) {
      print('Testing $cryType cry...');

      // Generate sample audio
      final audioData = generateSampleCryAudio(cryType: cryType);

      try {
        // Analyze the cry
        final result = await CryAnalysisService.analyzeCryFromData(audioData);

        print('  Detected: ${result['type']}');
        print(
          '  Confidence: ${(result['confidence'] * 100).toStringAsFixed(1)}%',
        );
        print('  Urgency: ${result['urgency']}');
        print(
          '  Correct: ${result['type'].toLowerCase().contains(cryType.toLowerCase()) ? '✅' : '❌'}',
        );
        print('');
      } catch (e) {
        print('  Error: $e');
        print('');
      }
    }

    print('🎯 Testing audio quality validation...');

    // Test with insufficient data
    final shortAudio = List.generate(1000, (index) => 0.1);
    final isValidShort = CryAnalysisService.validateAudioQuality(shortAudio);
    print(
      '  Short audio validation: ${isValidShort ? '❌ Should be false' : '✅ Correctly rejected'}',
    );

    // Test with good quality audio
    final goodAudio = generateSampleCryAudio(cryType: 'hunger', duration: 3.0);
    final isValidGood = CryAnalysisService.validateAudioQuality(goodAudio);
    print(
      '  Good audio validation: ${isValidGood ? '✅ Correctly accepted' : '❌ Should be true'}',
    );

    // Test with too quiet audio
    final quietAudio = List.generate(48000, (index) => 0.001);
    final isValidQuiet = CryAnalysisService.validateAudioQuality(quietAudio);
    print(
      '  Quiet audio validation: ${isValidQuiet ? '❌ Should be false' : '✅ Correctly rejected'}',
    );

    print('\n✨ Cry Analysis Service testing completed!');
  }

  /// Demonstrates the detailed recommendations feature
  static void demonstrateRecommendations() {
    print('📋 Demonstrating Detailed Recommendations...\n');

    final cryTypes = [
      'Hunger',
      'Discomfort/Pain',
      'Tiredness',
      'Need for Attention',
      'Overstimulation',
    ];

    for (final cryType in cryTypes) {
      print('$cryType Recommendations:');
      final recommendations = CryAnalysisService.getDetailedRecommendations(
        cryType,
      );

      for (final rec in recommendations) {
        print('  ${rec['step']}. ${rec['action']}');
      }
      print('');
    }
  }

  /// Runs all tests
  static Future<void> runAllTests() async {
    await testCryAnalysis();
    print('\n' + '=' * 50 + '\n');
    demonstrateRecommendations();
  }
}

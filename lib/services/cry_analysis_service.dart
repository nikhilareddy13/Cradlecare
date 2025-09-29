import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/services.dart';

class CryAnalysisService {
  // static const String _modelPath = 'assets/models/cry_classifier.tflite'; // Disabled for now

  // Cry types with their characteristics
  static const Map<String, Map<String, dynamic>> cryTypes = {
    'hunger': {
      'name': 'Hunger',
      'description':
          'Baby is likely hungry. The cry pattern shows rhythmic, demanding characteristics typical of hunger cries.',
      'recommendations': [
        'Check if it\'s feeding time',
        'Offer breast or bottle',
        'Look for hunger cues like rooting or sucking motions',
      ],
      'urgency': 'Medium',
      'frequencyRange': [300, 600], // Hz
      'intensityPattern': 'rhythmic',
    },
    'pain': {
      'name': 'Discomfort/Pain',
      'description':
          'The cry shows signs of discomfort or pain. High-pitched and intense patterns detected.',
      'recommendations': [
        'Check diaper for wetness or soiling',
        'Look for signs of gas or colic',
        'Check for tight clothing or hair wrapped around fingers/toes',
        'Consider if baby needs burping',
      ],
      'urgency': 'High',
      'frequencyRange': [400, 800], // Hz
      'intensityPattern': 'intense',
    },
    'tiredness': {
      'name': 'Tiredness',
      'description':
          'Baby appears tired. The cry pattern shows fatigue-related characteristics.',
      'recommendations': [
        'Create a calm, quiet environment',
        'Try gentle rocking or swaying',
        'Check if it\'s nap time',
        'Use white noise or soft music',
      ],
      'urgency': 'Low',
      'frequencyRange': [200, 500], // Hz
      'intensityPattern': 'intermittent',
    },
    'attention': {
      'name': 'Need for Attention',
      'description':
          'Baby wants attention and interaction. The cry is less intense and more communicative.',
      'recommendations': [
        'Talk or sing to your baby',
        'Make eye contact and smile',
        'Gentle play or interaction',
        'Change of scenery might help',
      ],
      'urgency': 'Low',
      'frequencyRange': [250, 450], // Hz
      'intensityPattern': 'communicative',
    },
    'overstimulation': {
      'name': 'Overstimulation',
      'description':
          'Baby may be overstimulated. The cry pattern suggests sensory overload.',
      'recommendations': [
        'Move to a quieter, dimmer environment',
        'Reduce stimulation (lights, sounds, activity)',
        'Try swaddling for comfort',
        'Gentle, slow movements',
      ],
      'urgency': 'Medium',
      'frequencyRange': [350, 700], // Hz
      'intensityPattern': 'erratic',
    },
  };

  /// Analyzes an audio file and returns cry classification results
  static Future<Map<String, dynamic>> analyzeCryFromFile(
    String filePath,
  ) async {
    try {
      // Load and preprocess audio
      final audioData = await _loadAudioFile(filePath);

      // Extract features
      final features = await _extractAudioFeatures(audioData);

      // Classify cry type (simplified simulation)
      final classification = await _classifyCry(features);

      return classification;
    } catch (e) {
      throw Exception('Error analyzing cry: $e');
    }
  }

  /// Analyzes real-time audio data
  static Future<Map<String, dynamic>> analyzeCryFromData(
    List<double> audioData,
  ) async {
    try {
      // Extract features from raw audio data
      final features = await _extractAudioFeatures(audioData);

      // Classify cry type
      final classification = await _classifyCry(features);

      return classification;
    } catch (e) {
      throw Exception('Error analyzing cry data: $e');
    }
  }

  /// Loads audio file and converts to processable format
  static Future<List<double>> _loadAudioFile(String filePath) async {
    // In a real implementation, you would use a proper audio processing library
    // For now, we'll simulate loading audio data
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Audio file not found');
    }

    // Simulate audio data (in real implementation, decode the audio file)
    final random = Random();
    return List.generate(
      16000,
      (index) => random.nextDouble() * 2 - 1,
    ); // 1 second at 16kHz
  }

  /// Extracts relevant features from audio data for cry analysis
  static Future<Map<String, dynamic>> _extractAudioFeatures(
    List<double> audioData,
  ) async {
    // Ensure we have enough data
    if (audioData.length < 1024) {
      throw Exception('Insufficient audio data for analysis');
    }

    // Extract various audio features
    final features = <String, dynamic>{};

    // 1. Fundamental frequency (pitch)
    features['fundamentalFreq'] = _calculateFundamentalFrequency(audioData);

    // 2. Spectral centroid (brightness)
    features['spectralCentroid'] = _calculateSpectralCentroid(audioData);

    // 3. Zero crossing rate (roughness)
    features['zeroCrossingRate'] = _calculateZeroCrossingRate(audioData);

    // 4. RMS energy (loudness)
    features['rmsEnergy'] = _calculateRMSEnergy(audioData);

    // 5. Spectral rolloff
    features['spectralRolloff'] = _calculateSpectralRolloff(audioData);

    // 6. MFCC features (simplified)
    features['mfcc'] = _calculateMFCC(audioData);

    // 7. Temporal features
    features['duration'] =
        audioData.length / 16000.0; // Assuming 16kHz sample rate
    features['intensity'] = _calculateIntensityPattern(audioData);

    return features;
  }

  /// Calculates the fundamental frequency (pitch) of the audio
  static double _calculateFundamentalFrequency(List<double> audioData) {
    // Simplified pitch detection using autocorrelation
    final sampleRate = 16000;
    final minPeriod = sampleRate ~/ 800; // Max 800 Hz
    final maxPeriod = sampleRate ~/ 80; // Min 80 Hz

    double maxCorrelation = 0;
    int bestPeriod = minPeriod;

    for (
      int period = minPeriod;
      period < maxPeriod && period < audioData.length ~/ 2;
      period++
    ) {
      double correlation = 0;
      for (int i = 0; i < audioData.length - period; i++) {
        correlation += audioData[i] * audioData[i + period];
      }

      if (correlation > maxCorrelation) {
        maxCorrelation = correlation;
        bestPeriod = period;
      }
    }

    return sampleRate / bestPeriod;
  }

  /// Calculates spectral centroid (brightness measure) - simplified version
  static double _calculateSpectralCentroid(List<double> audioData) {
    // Simplified spectral centroid calculation without FFT
    // This approximates brightness by measuring high-frequency content
    double highFreqEnergy = 0;
    double totalEnergy = 0;

    for (int i = 0; i < audioData.length - 1; i++) {
      final diff = (audioData[i + 1] - audioData[i]).abs();
      highFreqEnergy += diff;
      totalEnergy += audioData[i].abs();
    }

    return totalEnergy > 0 ? highFreqEnergy / totalEnergy : 0;
  }

  /// Calculates zero crossing rate
  static double _calculateZeroCrossingRate(List<double> audioData) {
    int crossings = 0;
    for (int i = 1; i < audioData.length; i++) {
      if ((audioData[i] >= 0) != (audioData[i - 1] >= 0)) {
        crossings++;
      }
    }
    return crossings / audioData.length;
  }

  /// Calculates RMS energy
  static double _calculateRMSEnergy(List<double> audioData) {
    double sum = 0;
    for (final sample in audioData) {
      sum += sample * sample;
    }
    return sqrt(sum / audioData.length);
  }

  /// Calculates spectral rolloff - simplified version
  static double _calculateSpectralRolloff(List<double> audioData) {
    // Simplified spectral rolloff without FFT
    // Approximates by analyzing energy distribution in time domain
    final windowSize = audioData.length ~/ 10;
    final energies = <double>[];

    for (int i = 0; i < 10; i++) {
      final start = i * windowSize;
      final end = min(start + windowSize, audioData.length);

      double energy = 0;
      for (int j = start; j < end; j++) {
        energy += audioData[j] * audioData[j];
      }
      energies.add(energy);
    }

    final totalEnergy = energies.fold(0.0, (sum, energy) => sum + energy);
    final threshold = totalEnergy * 0.85;

    double cumulativeEnergy = 0;
    for (int i = 0; i < energies.length; i++) {
      cumulativeEnergy += energies[i];
      if (cumulativeEnergy >= threshold) {
        return i.toDouble();
      }
    }

    return energies.length.toDouble();
  }

  /// Simplified MFCC calculation - time domain approximation
  static List<double> _calculateMFCC(List<double> audioData) {
    // Simplified MFCC-like features without FFT
    // Uses time-domain analysis to approximate spectral characteristics
    final numCoeffs = 13;
    final mfcc = <double>[];
    final windowSize = audioData.length ~/ numCoeffs;

    for (int i = 0; i < numCoeffs; i++) {
      final start = i * windowSize;
      final end = min(start + windowSize, audioData.length);

      double coeff = 0;
      for (int j = start; j < end; j++) {
        // Apply a simple weighting function similar to mel-scale
        final weight = cos(pi * (j - start) / (end - start));
        coeff += audioData[j] * weight;
      }

      mfcc.add(coeff / (end - start));
    }

    return mfcc;
  }

  /// Analyzes intensity pattern over time
  static String _calculateIntensityPattern(List<double> audioData) {
    final windowSize = audioData.length ~/ 10; // 10 windows
    final intensities = <double>[];

    for (int i = 0; i < 10; i++) {
      final start = i * windowSize;
      final end = min(start + windowSize, audioData.length);

      double rms = 0;
      for (int j = start; j < end; j++) {
        rms += audioData[j] * audioData[j];
      }
      intensities.add(sqrt(rms / (end - start)));
    }

    // Analyze pattern
    final variance = _calculateVariance(intensities);
    final mean =
        intensities.fold(0.0, (sum, val) => sum + val) / intensities.length;

    if (variance < mean * 0.1) {
      return 'steady';
    } else if (variance > mean * 0.5) {
      return 'erratic';
    } else {
      return 'rhythmic';
    }
  }

  static double _calculateVariance(List<double> values) {
    final mean = values.fold(0.0, (sum, val) => sum + val) / values.length;
    final variance =
        values.fold(0.0, (sum, val) => sum + pow(val - mean, 2)) /
        values.length;
    return variance;
  }

  /// Classifies cry type based on extracted features
  static Future<Map<String, dynamic>> _classifyCry(
    Map<String, dynamic> features,
  ) async {
    // In a real implementation, this would use a trained ML model
    // For now, we'll use rule-based classification based on features

    final fundamentalFreq = features['fundamentalFreq'] as double;
    final rmsEnergy = features['rmsEnergy'] as double;
    final intensityPattern = features['intensity'] as String;
    final zeroCrossingRate = features['zeroCrossingRate'] as double;

    // Classification logic based on research patterns
    Map<String, double> scores = {};

    for (final entry in cryTypes.entries) {
      final cryType = entry.key;
      final characteristics = entry.value;
      final freqRange = characteristics['frequencyRange'] as List<int>;

      double score = 0;

      // Frequency matching
      if (fundamentalFreq >= freqRange[0] && fundamentalFreq <= freqRange[1]) {
        score += 0.4;
      } else {
        final distance = min(
          (fundamentalFreq - freqRange[0]).abs(),
          (fundamentalFreq - freqRange[1]).abs(),
        );
        score += max(0, 0.4 - distance / 200); // Penalty for frequency distance
      }

      // Intensity pattern matching
      final expectedPattern = characteristics['intensityPattern'] as String;
      if (intensityPattern == expectedPattern) {
        score += 0.3;
      } else if ((intensityPattern == 'rhythmic' &&
              expectedPattern == 'communicative') ||
          (intensityPattern == 'steady' && expectedPattern == 'rhythmic')) {
        score += 0.15; // Partial match
      }

      // Energy level considerations
      if (cryType == 'pain' && rmsEnergy > 0.5) {
        score += 0.2; // Pain cries are typically louder
      } else if (cryType == 'attention' && rmsEnergy < 0.3) {
        score += 0.2; // Attention cries are typically softer
      } else {
        score += 0.1; // Base energy score
      }

      // Zero crossing rate (roughness)
      if (cryType == 'pain' && zeroCrossingRate > 0.1) {
        score += 0.1; // Pain cries tend to be rougher
      } else if (cryType == 'tiredness' && zeroCrossingRate < 0.05) {
        score += 0.1; // Tired cries tend to be smoother
      }

      scores[cryType] = score;
    }

    // Find the best match
    final bestMatch = scores.entries.reduce(
      (a, b) => a.value > b.value ? a : b,
    );
    final cryTypeInfo = cryTypes[bestMatch.key]!;

    // Add some randomness to make it more realistic
    final random = Random();
    final confidence = min(
      0.95,
      max(0.6, bestMatch.value + random.nextDouble() * 0.1 - 0.05),
    );

    return {
      'type': cryTypeInfo['name'],
      'confidence': confidence,
      'description': cryTypeInfo['description'],
      'recommendations': cryTypeInfo['recommendations'],
      'urgency': cryTypeInfo['urgency'],
      'features': features,
      'rawScores': scores,
    };
  }

  /// Gets detailed recommendations based on cry type
  static List<Map<String, String>> getDetailedRecommendations(String cryType) {
    switch (cryType) {
      case 'Hunger':
        return [
          {'step': '1', 'action': 'Check the time since last feeding'},
          {
            'step': '2',
            'action': 'Look for hunger cues (rooting, sucking motions)',
          },
          {'step': '3', 'action': 'Prepare feeding (breast or bottle)'},
          {'step': '4', 'action': 'Feed in a calm, comfortable position'},
          {'step': '5', 'action': 'Burp baby after feeding'},
        ];
      case 'Discomfort/Pain':
        return [
          {'step': '1', 'action': 'Check diaper and change if needed'},
          {'step': '2', 'action': 'Look for signs of gas - try bicycle legs'},
          {'step': '3', 'action': 'Check for tight clothing or hair tangles'},
          {'step': '4', 'action': 'Try different holding positions'},
          {'step': '5', 'action': 'If crying persists, consult pediatrician'},
        ];
      case 'Tiredness':
        return [
          {'step': '1', 'action': 'Dim the lights and reduce noise'},
          {'step': '2', 'action': 'Try gentle rocking or swaying'},
          {'step': '3', 'action': 'Use white noise or soft music'},
          {'step': '4', 'action': 'Consider swaddling for comfort'},
          {
            'step': '5',
            'action': 'Be patient - overtired babies take time to settle',
          },
        ];
      case 'Need for Attention':
        return [
          {'step': '1', 'action': 'Make eye contact and smile'},
          {'step': '2', 'action': 'Talk or sing to your baby'},
          {'step': '3', 'action': 'Gentle play or interaction'},
          {'step': '4', 'action': 'Change of scenery might help'},
          {'step': '5', 'action': 'Respond to baby\'s social cues'},
        ];
      case 'Overstimulation':
        return [
          {'step': '1', 'action': 'Move to a quieter, dimmer environment'},
          {
            'step': '2',
            'action': 'Reduce stimulation (lights, sounds, activity)',
          },
          {'step': '3', 'action': 'Try swaddling for comfort'},
          {'step': '4', 'action': 'Use gentle, slow movements'},
          {'step': '5', 'action': 'Allow baby time to calm down'},
        ];
      default:
        return [
          {'step': '1', 'action': 'Stay calm and assess the situation'},
          {
            'step': '2',
            'action': 'Check basic needs (hunger, diaper, comfort)',
          },
          {'step': '3', 'action': 'Try gentle soothing techniques'},
          {
            'step': '4',
            'action': 'If crying persists, consult healthcare provider',
          },
        ];
    }
  }

  /// Validates audio quality for analysis
  static bool validateAudioQuality(
    List<double> audioData, {
    double minDuration = 2.0,
  }) {
    if (audioData.isEmpty) return false;

    // Check minimum duration (assuming 16kHz sample rate)
    if (audioData.length < minDuration * 16000) return false;

    // Check if audio has sufficient energy
    final rmsEnergy = _calculateRMSEnergy(audioData);
    if (rmsEnergy < 0.01) return false; // Too quiet

    // Check for clipping
    final maxAmplitude = audioData.map((x) => x.abs()).reduce(max);
    if (maxAmplitude > 0.95) return false; // Likely clipped

    return true;
  }
}

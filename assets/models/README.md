# Baby Cry Analysis Models

This directory contains machine learning models for baby cry analysis.

## Model Files

### cry_classifier.tflite
- **Purpose**: Classifies baby cries into different categories
- **Input**: Audio features (MFCC, spectral features, etc.)
- **Output**: Probability distribution over cry types
- **Categories**: 
  - Hunger
  - Discomfort/Pain
  - Tiredness
  - Need for Attention
  - Overstimulation

## Model Training

The model should be trained on a dataset of labeled baby cries with the following features:
- MFCC coefficients (13 coefficients)
- Spectral centroid
- Zero crossing rate
- RMS energy
- Spectral rolloff
- Fundamental frequency
- Temporal patterns

## Usage

The model is loaded and used by the `CryAnalysisService` class in the Flutter app.

## Future Improvements

1. **Personalization**: Train models specific to individual babies
2. **Context Awareness**: Include time of day, feeding schedule, etc.
3. **Multi-modal**: Combine audio with other sensors (movement, temperature)
4. **Continuous Learning**: Update models based on parent feedback

## Model Performance

Target performance metrics:
- Accuracy: >80%
- Precision: >75% for each class
- Recall: >75% for each class
- F1-Score: >75% for each class

## Data Requirements

For training a robust model, you would need:
- At least 1000 samples per cry type
- Diverse recording conditions
- Multiple babies (different ages, genders)
- Validated labels from pediatric experts
- Clean audio recordings (16kHz, mono)

## Implementation Notes

Currently, the app uses a rule-based system that simulates ML predictions. To implement actual ML:

1. Train a TensorFlow model
2. Convert to TensorFlow Lite format
3. Place the .tflite file in this directory
4. Update the `CryAnalysisService` to load and use the model
5. Add the model file to pubspec.yaml assets section

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class SymptomModelService {
  late Interpreter _interpreter;

  List<String> _symptomFeatures = [];
  List<String> _conditionLabels = [];

  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  Future<void> loadModel() async {
    // Load trained TensorFlow Lite model
    _interpreter = await Interpreter.fromAsset(
      'assets/ml/symptom_model.tflite',
    );

    // Load exact symptom feature order
    final featuresJson = await rootBundle.loadString(
      'assets/ml/symptom_features.json',
    );

    _symptomFeatures = List<String>.from(
      jsonDecode(featuresJson),
    );

    // Load condition labels
    final labelsJson = await rootBundle.loadString(
      'assets/ml/symptom_labels.json',
    );

    _conditionLabels = List<String>.from(
      jsonDecode(labelsJson),
    );

    _isLoaded = true;
  }

  Future<Map<String, dynamic>> predict(
      List<String> selectedSymptoms,
      ) async {
    if (!_isLoaded) {
      throw Exception('Symptoms model is not loaded.');
    }

    // Create input vector in the exact training order
    final inputVector = _symptomFeatures.map((feature) {
      return selectedSymptoms.contains(feature) ? 1.0 : 0.0;
    }).toList();

    final input = [inputVector];

    // Model output: probabilities for all conditions
    final output = [
      List<double>.filled(_conditionLabels.length, 0.0),
    ];

    _interpreter.run(input, output);

    final probabilities = output[0];

    int bestIndex = 0;

    for (int i = 1; i < probabilities.length; i++) {
      if (probabilities[i] > probabilities[bestIndex]) {
        bestIndex = i;
      }
    }

    return {
      'condition': _conditionLabels[bestIndex],
      'probability': probabilities[bestIndex],
    };
  }

  void close() {
    if (_isLoaded) {
      _interpreter.close();
      _isLoaded = false;
    }
  }
}

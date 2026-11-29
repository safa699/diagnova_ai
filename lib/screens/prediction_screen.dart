
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';

import '../services/firebase_service.dart';
import 'assessment_result_screen.dart';

// -----------------------------------------------------
// DIAGNOVA AI THEME COLORS
// -----------------------------------------------------

const Color predictionNavy = Color(0xFF102A43);
const Color predictionTeal = Color(0xFF087E8B);
const Color predictionMint = Color(0xFF65BFA9);
const Color predictionAqua = Color(0xFFDDF4F5);
const Color predictionGreen = Color(0xFFE8F7F2);
const Color predictionBackground = Color(0xFFF4FAF9);
const Color predictionBorder = Color(0xFFDDEFEA);

// -----------------------------------------------------
// PREDICTION SCREEN
// -----------------------------------------------------

class PredictionScreen extends StatefulWidget {
  final Map<String, dynamic> modelInput;
  final List<String> symptoms;

  const PredictionScreen({
    super.key,
    required this.modelInput,
    required this.symptoms,
  });

  @override
  State<PredictionScreen> createState() =>
      _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  bool isLoading = false;
  String? errorMessage;

  final FirebaseService _firebaseService = FirebaseService();

  // -----------------------------------------------------
  // TFLITE OFFLINE PREDICTION
  // -----------------------------------------------------

  Future<void> getPrediction() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    Interpreter? interpreter;

    try {
      debugPrint('TFLite input: ${widget.modelInput}');

      // 1. Load model feature names

      final featureJson = await rootBundle.loadString(
        'assets/symptom_features.json',
      );

      final List<dynamic> featureData =
      jsonDecode(featureJson);

      final List<String> features = featureData
          .map((item) => item.toString())
          .toList();

      // 2. Load output labels

      final labelJson = await rootBundle.loadString(
        'assets/symptom_labels.json',
      );

      final List<dynamic> labelData =
      jsonDecode(labelJson);

      final List<String> labels = labelData
          .map((item) => item.toString())
          .toList();

      if (features.isEmpty || labels.isEmpty) {
        throw Exception(
          'Model features ya labels empty hain.',
        );
      }

      // 3. Arrange input according to trained model feature order

      final List<double> inputRow =
      features.map((feature) {
        final value = widget.modelInput[feature];

        if (value == null) {
          throw Exception(
            'Missing model input: $feature',
          );
        }

        return (value as num).toDouble();
      }).toList();

      final List<List<double>> input = [inputRow];

      // 4. Load TFLite model directly on phone

      interpreter = await Interpreter.fromAsset(
        'assets/symptom_model.tflite',
      );

      interpreter.allocateTensors();

      // 5. Prepare output buffer

      final List<List<double>> output = [
        List<double>.filled(labels.length, 0.0),
      ];

      // 6. Run offline prediction

      interpreter.run(input, output);

      final List<double> scores = output[0];

      if (scores.length != labels.length) {
        throw Exception(
          'Model output aur labels ki length match nahi karti.',
        );
      }

      // 7. Find highest model score

      int bestIndex = 0;

      for (int i = 1; i < scores.length; i++) {
        if (scores[i] > scores[bestIndex]) {
          bestIndex = i;
        }
      }

      final String predictedCondition =
      labels[bestIndex];

      // Model score is not a clinically validated probability.

      final double modelScore = scores[bestIndex];

      debugPrint(
        'Predicted condition: $predictedCondition',
      );

      debugPrint('Model score: $modelScore');

      // 8. Save prediction history to Firestore

      // If Firebase fails, local prediction still works.

      try {
        await _firebaseService.savePrediction(
          symptoms: widget.symptoms,
          predictedCondition: predictedCondition,
          confidence: modelScore,
        );

        debugPrint('Prediction saved to Firestore.');
      } catch (firebaseError) {
        debugPrint(
          'Firestore save failed: $firebaseError',
        );
      }

      if (!mounted) return;

      // 9. Open result screen

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AssessmentResultScreen(
            condition: predictedCondition,
            confidence: modelScore,
            symptoms: widget.symptoms,
          ),
        ),
      );
    } catch (e) {
      debugPrint('TFLITE PREDICTION ERROR: $e');

      if (mounted) {
        setState(() {
          errorMessage =
          'Prediction complete nahi ho saki.\n'
              'Please model files aur input check karein.';
        });
      }
    } finally {
      interpreter?.close();

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // -----------------------------------------------------
  // BUILD SCREEN
  // -----------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: predictionBackground,

      appBar: AppBar(
        backgroundColor: predictionBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: predictionNavy,
          ),
        ),
        title: const Text(
          'Get Prediction',
          style: TextStyle(
            color: predictionNavy,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            20,
            12,
            20,
            25,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ------------------------------------------------
              // GRADIENT HEADER
              // ------------------------------------------------

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      predictionNavy,
                      predictionTeal,
                      predictionMint,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(23),
                  boxShadow: [
                    BoxShadow(
                      color: predictionTeal.withOpacity(0.18),
                      blurRadius: 17,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.16),
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'DIAGNOVA AI',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          const Text(
                            'Ready for\nAssessment?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              height: 1.25,
                            ),
                          ),

                          const SizedBox(height: 9),

                          Text(
                            'Your health assessment is ready to begin.',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 10),

                    Container(
                      height: 75,
                      width: 75,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.health_and_safety_rounded,
                        color: Colors.white,
                        size: 45,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ------------------------------------------------
              // OFFLINE MODEL INFORMATION
              // ------------------------------------------------

              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: predictionBorder,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 43,
                      width: 43,
                      decoration: BoxDecoration(
                        color: predictionGreen,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.phone_android_rounded,
                        color: predictionTeal,
                        size: 25,
                      ),
                    ),

                    const SizedBox(width: 13),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            'On-device AI Assessment',
                            style: TextStyle(
                              color: predictionNavy,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),

                          SizedBox(height: 6),

                          Text(
                            'Your selected symptoms will be processed directly on your phone using the Diagnova AI LiteRT model. No Flask server is required for prediction.',
                            style: TextStyle(
                              color: Colors.blueGrey,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // ------------------------------------------------
              // SELECTED SYMPTOMS HEADING
              // ------------------------------------------------

              Row(
                children: [
                  Container(
                    height: 37,
                    width: 37,
                    decoration: BoxDecoration(
                      color: predictionAqua,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.medical_services_outlined,
                      color: predictionTeal,
                      size: 21,
                    ),
                  ),

                  const SizedBox(width: 11),

                  const Text(
                    'Selected Symptoms',
                    style: TextStyle(
                      color: predictionNavy,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              const Text(
                'These symptoms will be used for your assessment.',
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 15),

              // ------------------------------------------------
              // SYMPTOM CHIPS
              // ------------------------------------------------

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: predictionBorder,
                  ),
                ),
                child: Wrap(
                  spacing: 9,
                  runSpacing: 10,
                  children: widget.symptoms.map((symptom) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: predictionAqua,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: predictionBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: predictionTeal,
                            size: 15,
                          ),

                          const SizedBox(width: 6),

                          Text(
                            symptom,
                            style: const TextStyle(
                              color: predictionNavy,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              // ------------------------------------------------
              // PRIVACY / OFFLINE INFORMATION
              // ------------------------------------------------

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: predictionGreen,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: predictionBorder,
                  ),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      color: predictionTeal,
                      size: 21,
                    ),

                    SizedBox(width: 11),

                    Expanded(
                      child: Text(
                        'Your model prediction runs locally on your device. Saving prediction history to Firestore requires an internet connection.',
                        style: TextStyle(
                          color: predictionNavy,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // ------------------------------------------------
              // ERROR MESSAGE
              // ------------------------------------------------

              if (errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: Colors.red.withOpacity(0.20),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Colors.red,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),
              ],

              // ------------------------------------------------
              // GET PREDICTION BUTTON
              // ------------------------------------------------

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: isLoading ? null : getPrediction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: predictionTeal,
                    disabledBackgroundColor:
                    predictionTeal.withOpacity(0.65),
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor:
                    predictionTeal.withOpacity(0.25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: isLoading
                      ? const Row(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.3,
                        ),
                      ),

                      SizedBox(width: 12),

                      Text(
                        'Analyzing Symptoms...',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                      : const Row(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 20,
                      ),

                      SizedBox(width: 10),

                      Text(
                        'Get Prediction',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(width: 9),

                      Icon(
                        Icons.arrow_forward_rounded,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 17),

              // ------------------------------------------------
              // MEDICAL DISCLAIMER
              // ------------------------------------------------

              const Text(
                'This result is for educational screening only and is not a medical diagnosis. Please consult a qualified healthcare professional for medical advice.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.blueGrey,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

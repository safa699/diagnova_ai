
import 'package:flutter/material.dart';
import 'package:diagnova_ai/services/symptom_model_service.dart';

// -----------------------------------------------------
// DIAGNOVA AI THEME COLORS
// -----------------------------------------------------

const Color resultNavy = Color(0xFF102A43);
const Color resultTeal = Color(0xFF087E8B);
const Color resultMint = Color(0xFF65BFA9);
const Color resultAqua = Color(0xFFDDF4F5);
const Color resultGreen = Color(0xFFE8F7F2);
const Color resultBlue = Color(0xFFE7F0FA);
const Color resultBackground = Color(0xFFF4FAF9);
const Color resultBorder = Color(0xFFDDEFEA);

// -----------------------------------------------------
// ASSESSMENT RESULT SCREEN
// -----------------------------------------------------

class AssessmentResultScreen extends StatefulWidget {
  final List<String> symptoms;

  const AssessmentResultScreen({
    super.key,
    this.symptoms = const [],
  });

  @override
  State<AssessmentResultScreen> createState() =>
      _AssessmentResultScreenState();
}

class _AssessmentResultScreenState
    extends State<AssessmentResultScreen> {

  final SymptomModelService _modelService = SymptomModelService();

  String condition = 'Assessment Pending';
  double confidence = 0.0;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _runOfflineAssessment();
  }

  // -----------------------------------------------------
  // RUN OFFLINE MODEL
  // -----------------------------------------------------

  Future<void> _runOfflineAssessment() async {
    try {
      await _modelService.loadModel();

      final result = await _modelService.predict(widget.symptoms);

      if (!mounted) return;

      setState(() {
        condition = result['condition'] as String;
        confidence = (result['probability'] as num).toDouble();
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  // -----------------------------------------------------
  // RETRY ASSESSMENT
  // -----------------------------------------------------

  void _retryAssessment() {
    setState(() {
      condition = 'Assessment Pending';
      confidence = 0.0;
      _errorMessage = null;
      _isLoading = true;
    });

    _runOfflineAssessment();
  }

  @override
  void dispose() {
    _modelService.close();
    super.dispose();
  }

  // -----------------------------------------------------
  // BUILD SCREEN
  // -----------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final bool predictionReceived =
        condition != 'Assessment Pending' && condition.isNotEmpty;

    return Scaffold(
      backgroundColor: resultBackground,

      appBar: AppBar(
        backgroundColor: resultBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: resultNavy,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Assessment Result',
          style: TextStyle(
            color: resultNavy,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ------------------------------------------------
              // RESULT HEADER
              // ------------------------------------------------

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 26,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      resultNavy,
                      resultTeal,
                      resultMint,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),

                child: Column(
                  children: [

                    Container(
                      height: 78,
                      width: 78,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),
                      child: const Icon(
                        Icons.health_and_safety_rounded,
                        color: Colors.white,
                        size: 43,
                      ),
                    ),

                    const SizedBox(height: 17),

                    const Text(
                      'Your Health Assessment',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      predictionReceived
                          ? 'Your symptom analysis is complete.'
                          : _isLoading
                          ? 'Analyzing your symptoms on this device...'
                          : 'Your assessment could not be completed.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.88),
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.17),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          Icon(
                            predictionReceived
                                ? Icons.check_circle_rounded
                                : _isLoading
                                ? Icons.pending_rounded
                                : Icons.error_outline_rounded,
                            color: Colors.white,
                            size: 16,
                          ),

                          const SizedBox(width: 7),

                          Text(
                            predictionReceived
                                ? 'Prediction Received'
                                : _isLoading
                                ? 'Analyzing...'
                                : 'Prediction Failed',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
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
              // PREDICTION OVERVIEW
              // ------------------------------------------------

              const Text(
                'Prediction Overview',
                style: TextStyle(
                  color: resultNavy,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 13),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(21),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: resultBorder),
                  boxShadow: [
                    BoxShadow(
                      color: resultNavy.withOpacity(0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [

                        Container(
                          height: 42,
                          width: 42,
                          decoration: BoxDecoration(
                            color: resultAqua,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.medical_information_rounded,
                            color: resultTeal,
                          ),
                        ),

                        const SizedBox(width: 12),

                        const Expanded(
                          child: Text(
                            'Possible Condition',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    if (_isLoading) ...[
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: CircularProgressIndicator(
                            color: resultTeal,
                          ),
                        ),
                      ),
                    ] else if (_errorMessage != null) ...[
                      Text(
                        'Unable to run the offline model.\n\n'
                            'Details: $_errorMessage',
                        style: const TextStyle(
                          color: resultTeal,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _retryAssessment,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Try Again'),
                          style: TextButton.styleFrom(
                            foregroundColor: resultTeal,
                          ),
                        ),
                      ),
                    ] else ...[
                      Text(
                        condition.replaceAll('_', ' '),
                        style: const TextStyle(
                          color: resultNavy,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],

                    if (confidence > 0) ...[
                      const SizedBox(height: 19),
                      const Divider(color: resultBorder),
                      const SizedBox(height: 12),

                      Row(
                        children: [

                          const Icon(
                            Icons.analytics_outlined,
                            color: resultTeal,
                            size: 20,
                          ),

                          const SizedBox(width: 9),

                          const Expanded(
                            child: Text(
                              'Model Output Score',
                              style: TextStyle(
                                color: resultNavy,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          Text(
                            '${(confidence * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(
                              color: resultTeal,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // ------------------------------------------------
              // YOUR SYMPTOMS
              // ------------------------------------------------

              const Text(
                'Your Symptoms',
                style: TextStyle(
                  color: resultNavy,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 13),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: resultBorder),
                  boxShadow: [
                    BoxShadow(
                      color: resultNavy.withOpacity(0.03),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),

                child: widget.symptoms.isEmpty
                    ? const Text(
                  'No symptoms provided.',
                  style: TextStyle(color: Colors.grey),
                )
                    : Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: widget.symptoms.map((symptom) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: resultAqua,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: resultBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          const Icon(
                            Icons.check_circle_rounded,
                            color: resultTeal,
                            size: 14,
                          ),

                          const SizedBox(width: 6),

                          Text(
                            symptom,
                            style: const TextStyle(
                              color: resultNavy,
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

              const SizedBox(height: 23),

              // ------------------------------------------------
              // HEALTH GUIDANCE
              // ------------------------------------------------

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      resultAqua,
                      resultGreen,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(
                    color: resultMint.withOpacity(0.3),
                  ),
                ),

                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [

                        Icon(
                          Icons.info_outline_rounded,
                          color: resultTeal,
                          size: 23,
                        ),

                        SizedBox(width: 10),

                        Text(
                          'Health Guidance',
                          style: TextStyle(
                            color: resultNavy,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 12),

                    Text(
                      'This result is generated by your trained '
                          'machine learning model using the submitted '
                          'symptoms. It is an educational prediction '
                          'and should not be considered a confirmed '
                          'medical diagnosis.',
                      style: TextStyle(
                        color: resultNavy,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ------------------------------------------------
              // DISCLAIMER
              // ------------------------------------------------

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: resultBlue,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Icon(
                      Icons.shield_outlined,
                      color: resultTeal,
                      size: 20,
                    ),

                    SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        'Disclaimer: Diagnova AI is an academic '
                            'health project. It does not replace '
                            'professional medical advice, diagnosis, '
                            'or treatment. Consult a qualified '
                            'healthcare professional for medical concerns.',
                        style: TextStyle(
                          color: resultNavy,
                          fontSize: 11,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // ------------------------------------------------
              // BACK BUTTON
              // ------------------------------------------------

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text(
                    'Back to Symptoms',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: resultTeal,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

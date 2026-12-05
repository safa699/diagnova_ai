
import 'package:flutter/material.dart';

import 'package:diagnova_ai/constants/app_colors.dart';
import 'package:diagnova_ai/services/symptom_model_service.dart';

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

class _AssessmentResultScreenState extends State<AssessmentResultScreen> {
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

  // Run offline machine learning model.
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

  // Retry assessment.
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

  @override
  Widget build(BuildContext context) {
    final bool predictionReceived =
        condition != 'Assessment Pending' && condition.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.navy,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Assessment Result',
          style: TextStyle(
            color: AppColors.navy,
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
                      AppColors.navy,
                      AppColors.teal,
                      AppColors.mint,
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
                        color: AppColors.white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Icon(
                        Icons.health_and_safety_rounded,
                        color: AppColors.white,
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
                        color: AppColors.white,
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
                        color: AppColors.white.withValues(alpha: 0.88),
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
                        color: AppColors.white.withValues(alpha: 0.17),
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
                            color: AppColors.white,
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
                              color: AppColors.white,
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
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 13),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(21),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.04),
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
                            color: AppColors.aqua,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.medical_information_rounded,
                            color: AppColors.teal,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Possible Condition',
                            style: TextStyle(
                              color: AppColors.textSecondary,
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
                            color: AppColors.teal,
                          ),
                        ),
                      ),
                    ] else if (_errorMessage != null) ...[
                      Text(
                        'Unable to run the offline model.\n\n'
                            'Details: $_errorMessage',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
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
                            foregroundColor: AppColors.teal,
                          ),
                        ),
                      ),
                    ] else ...[
                      Text(
                        condition.replaceAll('_', ' '),
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],

                    if (confidence > 0) ...[
                      const SizedBox(height: 19),
                      const Divider(color: AppColors.border),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.analytics_outlined,
                            color: AppColors.teal,
                            size: 20,
                          ),
                          const SizedBox(width: 9),
                          const Expanded(
                            child: Text(
                              'Model Output Score',
                              style: TextStyle(
                                color: AppColors.navy,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${(confidence * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(
                              color: AppColors.teal,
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
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 13),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.03),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: widget.symptoms.isEmpty
                    ? const Text(
                  'No symptoms provided.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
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
                        color: AppColors.aqua,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.teal,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            symptom,
                            style: const TextStyle(
                              color: AppColors.navy,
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
                      AppColors.aqua,
                      AppColors.green,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(
                    color: AppColors.mint.withValues(alpha: 0.3),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.teal,
                          size: 23,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Health Guidance',
                          style: TextStyle(
                            color: AppColors.navy,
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
                        color: AppColors.navy,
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
                  color: AppColors.blueSoft,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: AppColors.teal,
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
                          color: AppColors.navy,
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
                    backgroundColor: AppColors.teal,
                    foregroundColor: AppColors.white,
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

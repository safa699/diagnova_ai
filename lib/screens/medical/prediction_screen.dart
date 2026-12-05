
import 'package:flutter/material.dart';

import 'package:diagnova_ai/constants/app_colors.dart';
import 'assessment_result_screen.dart';

// ============================================================
// PREDICTION SCREEN
// ============================================================

class PredictionScreen extends StatefulWidget {
  final List<String> symptoms;

  const PredictionScreen({
    super.key,
    required this.symptoms,
  });

  @override
  State<PredictionScreen> createState() =>
      _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  @override
  void initState() {
    super.initState();

    // Open Assessment Result after the first frame.
    // The AI model runs inside AssessmentResultScreen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AssessmentResultScreen(
            symptoms: widget.symptoms,
          ),
        ),
      );
    });
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.gradientStart,
              AppColors.background,
              AppColors.aqua,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // AI ICON
                  Container(
                    height: 100,
                    width: 100,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.border,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.teal.withValues(
                            alpha: 0.12,
                          ),
                          blurRadius: 22,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.health_and_safety_rounded,
                      color: AppColors.teal,
                      size: 48,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // TITLE
                  const Text(
                    'Preparing Your Assessment',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // DESCRIPTION
                  const Text(
                    'Your selected symptoms are being '
                        'prepared for AI assessment.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // LOADING INDICATOR
                  const SizedBox(
                    height: 30,
                    width: 30,
                    child: CircularProgressIndicator(
                      color: AppColors.teal,
                      strokeWidth: 3,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // STATUS
                  const Text(
                    'Please wait...',
                    style: TextStyle(
                      color: AppColors.teal,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

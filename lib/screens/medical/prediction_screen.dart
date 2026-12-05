
import 'package:flutter/material.dart';
import 'assessment_result_screen.dart';

class PredictionScreen extends StatefulWidget {
  final List<String> symptoms;

  const PredictionScreen({
    super.key,
    required this.symptoms,
  });

  @override
  State<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  @override
  void initState() {
    super.initState();

    // Directly open Assessment Result.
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

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

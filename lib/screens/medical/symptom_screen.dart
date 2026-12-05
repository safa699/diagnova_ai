
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:diagnova_ai/screens/medical/assessment_result_screen.dart';

// =====================================================
// DIAGNOVA AI THEME COLORS - ORIGINAL DESIGN
// =====================================================

const Color symptomNavy = Color(0xFF102A43);
const Color symptomTeal = Color(0xFF087E8B);
const Color symptomMint = Color(0xFF65BFA9);
const Color symptomAqua = Color(0xFFDDF4F5);
const Color symptomGreen = Color(0xFFE8F7F2);
const Color symptomBackground = Color(0xFFF4FAF9);
const Color symptomBorder = Color(0xFFDDEFEA);

// =====================================================
// SYMPTOM SCREEN
// =====================================================

class SymptomScreen extends StatefulWidget {
  const SymptomScreen({super.key});

  @override
  State<SymptomScreen> createState() => _SymptomScreenState();
}

class _SymptomScreenState extends State<SymptomScreen> {
  final TextEditingController ageController = TextEditingController();

  String? selectedGender;
  String selectedDuration = '1–2 days';
  String selectedSeverity = 'Moderate';

  final Set<String> selectedSymptoms = {};

  // Symptoms JSON se load hongi.
  List<String> symptoms = [];

  bool isLoadingSymptoms = true;
  String? symptomLoadError;

  @override
  void initState() {
    super.initState();
    loadSymptoms();
  }

  @override
  void dispose() {
    ageController.dispose();
    super.dispose();
  }

  // =====================================================
  // LOAD SYMPTOMS FROM JSON
  // =====================================================

  Future<void> loadSymptoms() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'assets/ml/symptom_features.json',
      );

      final dynamic decoded = jsonDecode(jsonString);

      if (decoded is! List) {
        throw const FormatException(
          'Symptom features JSON must contain a list.',
        );
      }

      final List<String> loadedSymptoms = decoded
          .map((item) => item.toString())
          .toList();

      if (!mounted) return;

      setState(() {
        symptoms = loadedSymptoms;
        isLoadingSymptoms = false;
        symptomLoadError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingSymptoms = false;
        symptomLoadError = 'Symptoms could not be loaded.';
      });

      debugPrint('Symptom loading error: $e');
    }
  }

  // =====================================================
  // DISPLAY NAME
  // Original feature key remains unchanged for the model.
  // =====================================================

  String symptomDisplayName(String feature) {
    String cleaned = feature
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Hide duplicate suffix only for display.
    // Example: fluid_overload.1 -> Fluid Overload
    cleaned = cleaned.replaceAll(RegExp(r'\.1$'), '');

    return cleaned
        .split(' ')
        .map((word) {
      if (word.isEmpty) return word;

      return word[0].toUpperCase() + word.substring(1);
    })
        .join(' ');
  }

  // =====================================================
  // SYMPTOM ICONS
  // =====================================================

  IconData symptomIcon(String feature) {
    final String name = feature.toLowerCase();

    if (name.contains('fever') ||
        name.contains('shivering') ||
        name.contains('chills')) {
      return Icons.thermostat_rounded;
    }

    if (name.contains('pain') ||
        name.contains('cramp') ||
        name.contains('ache')) {
      return Icons.personal_injury_rounded;
    }

    if (name.contains('skin') ||
        name.contains('rash') ||
        name.contains('itch') ||
        name.contains('pimple') ||
        name.contains('blister') ||
        name.contains('blackhead')) {
      return Icons.face_rounded;
    }

    if (name.contains('cough') ||
        name.contains('throat') ||
        name.contains('sputum') ||
        name.contains('breath') ||
        name.contains('sneeze') ||
        name.contains('nose') ||
        name.contains('phlegm')) {
      return Icons.air_rounded;
    }

    if (name.contains('urine') ||
        name.contains('urination') ||
        name.contains('bladder')) {
      return Icons.water_drop_rounded;
    }

    if (name.contains('eye') ||
        name.contains('vision') ||
        name.contains('visual')) {
      return Icons.visibility_rounded;
    }

    if (name.contains('stomach') ||
        name.contains('abdominal') ||
        name.contains('vomit') ||
        name.contains('nausea') ||
        name.contains('diarrhoea') ||
        name.contains('diarrhea') ||
        name.contains('appetite') ||
        name.contains('bowel')) {
      return Icons.sick_rounded;
    }

    if (name.contains('fatigue') ||
        name.contains('weakness') ||
        name.contains('lethargy') ||
        name.contains('malaise')) {
      return Icons.battery_1_bar_rounded;
    }

    if (name.contains('heart') ||
        name.contains('pulse') ||
        name.contains('palpitation')) {
      return Icons.favorite_rounded;
    }

    if (name.contains('swelling') ||
        name.contains('swollen') ||
        name.contains('edema')) {
      return Icons.healing_rounded;
    }

    if (name.contains('dizziness') ||
        name.contains('balance') ||
        name.contains('sensorium') ||
        name.contains('coma')) {
      return Icons.psychology_rounded;
    }

    return Icons.medical_services_rounded;
  }

  // =====================================================
  // SELECT / UNSELECT SYMPTOM
  // =====================================================

  void toggleSymptom(String feature) {
    setState(() {
      if (selectedSymptoms.contains(feature)) {
        selectedSymptoms.remove(feature);
      } else {
        selectedSymptoms.add(feature);
      }
    });
  }

  // =====================================================
  // CONTINUE TO REVIEW
  // =====================================================

  void continueToReview() {
    final int? age = int.tryParse(ageController.text.trim());

    if (age == null || age < 1 || age > 120) {
      showMessage('Please enter a valid age.');
      return;
    }

    if (selectedGender == null) {
      showMessage('Please select your gender.');
      return;
    }

    if (selectedSymptoms.isEmpty) {
      showMessage('Please select at least one symptom.');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SymptomReviewScreen(
          age: age,
          gender: selectedGender!,
          symptoms: selectedSymptoms.toList(),
          duration: selectedDuration,
          severity: selectedSeverity,
        ),
      ),
    );
  }

  // =====================================================
  // SNACKBAR
  // =====================================================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: symptomNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // =====================================================
  // ORIGINAL SCREEN UI
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: symptomBackground,
      appBar: AppBar(
        backgroundColor: symptomBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: symptomNavy,
          ),
        ),
        title: const Text(
          'Symptom Checker',
          style: TextStyle(
            color: symptomNavy,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // INTRODUCTION CARD

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      symptomNavy,
                      symptomTeal,
                      symptomMint,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: symptomTeal.withOpacity(0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Let’s understand\nhow you feel',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.3,
                            ),
                          ),
                          SizedBox(height: 9),
                          Text(
                            'Share your symptoms to get a preliminary health assessment.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      height: 65,
                      width: 65,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.health_and_safety_rounded,
                        size: 37,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // PERSONAL INFORMATION

              sectionHeading(
                'Personal Information',
                Icons.person_outline_rounded,
              ),

              const SizedBox(height: 15),

              const Text(
                'Your Age',
                style: TextStyle(
                  color: symptomNavy,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 9),

              TextField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: inputDecoration(
                  hint: 'Enter your age',
                  icon: Icons.person_outline_rounded,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Gender',
                style: TextStyle(
                  color: symptomNavy,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(child: genderButton('Male')),
                  const SizedBox(width: 10),
                  Expanded(child: genderButton('Female')),
                  const SizedBox(width: 10),
                  Expanded(child: genderButton('Other')),
                ],
              ),

              const SizedBox(height: 27),

              // SYMPTOMS

              sectionHeading(
                'Select Your Symptoms',
                Icons.medical_services_outlined,
              ),

              const SizedBox(height: 7),

              const Text(
                'Choose all symptoms you are experiencing.',
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 15),

              // Dynamic symptom grid.
              // Original card design preserved.

              buildSymptomGrid(),

              const SizedBox(height: 27),

              // DURATION

              sectionHeading(
                'Symptom Duration',
                Icons.access_time_rounded,
              ),

              const SizedBox(height: 9),

              const Text(
                'How long have you had these symptoms?',
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: selectedDuration,
                isExpanded: true,
                decoration: inputDecoration(
                  hint: 'Select duration',
                  icon: Icons.calendar_month_rounded,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Less than 24 hours',
                    child: Text('Less than 24 hours'),
                  ),
                  DropdownMenuItem(
                    value: '1–2 days',
                    child: Text('1–2 days'),
                  ),
                  DropdownMenuItem(
                    value: '3–7 days',
                    child: Text('3–7 days'),
                  ),
                  DropdownMenuItem(
                    value: 'More than a week',
                    child: Text('More than a week'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedDuration = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 27),

              // SEVERITY

              sectionHeading(
                'Symptom Severity',
                Icons.monitor_heart_outlined,
              ),

              const SizedBox(height: 8),

              const Text(
                'How severe are your symptoms?',
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 13),

              Row(
                children: [
                  severityButton('Mild'),
                  const SizedBox(width: 10),
                  severityButton('Moderate'),
                  const SizedBox(width: 10),
                  severityButton('Severe'),
                ],
              ),

              const SizedBox(height: 30),

              // REVIEW BUTTON

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: continueToReview,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: symptomTeal,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: symptomTeal.withOpacity(0.25),
                    padding: const EdgeInsets.symmetric(vertical: 17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Review Symptoms',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward_rounded),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'For educational purposes only. This app does not replace professional medical advice.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // DYNAMIC SYMPTOM GRID
  // ORIGINAL CARD STYLE
  // =====================================================

  Widget buildSymptomGrid() {
    if (isLoadingSymptoms) {
      return const Padding(
        padding: EdgeInsets.all(30),
        child: Center(
          child: CircularProgressIndicator(
            color: symptomTeal,
          ),
        ),
      );
    }

    if (symptomLoadError != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: symptomBorder),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: symptomTeal,
              size: 35,
            ),
            const SizedBox(height: 10),
            Text(
              symptomLoadError!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: symptomNavy,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  isLoadingSymptoms = true;
                  symptomLoadError = null;
                });

                loadSymptoms();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: symptomTeal,
                foregroundColor: Colors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: symptoms.length,
      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.25,
      ),
      itemBuilder: (context, index) {
        // Exact feature key from JSON.
        final String feature = symptoms[index];

        final bool isSelected =
        selectedSymptoms.contains(feature);

        return InkWell(
          onTap: () => toggleSymptom(feature),
          borderRadius: BorderRadius.circular(17),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? symptomAqua
                  : Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: isSelected
                    ? symptomTeal
                    : symptomBorder,
                width: isSelected ? 1.6 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: symptomNavy.withOpacity(0.035),
                  blurRadius: 9,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? symptomTeal.withOpacity(0.13)
                        : symptomGreen,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    symptomIcon(feature),
                    color: symptomTeal,
                    size: 21,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  symptomDisplayName(feature),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: symptomNavy,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(
                  height: 17,
                  child: isSelected
                      ? const Icon(
                    Icons.check_circle_rounded,
                    color: symptomTeal,
                    size: 15,
                  )
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =====================================================
  // REUSABLE WIDGETS
  // =====================================================

  Widget sectionHeading(String title, IconData icon) {
    return Row(
      children: [
        Container(
          height: 37,
          width: 37,
          decoration: BoxDecoration(
            color: symptomAqua,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: symptomTeal,
            size: 21,
          ),
        ),
        const SizedBox(width: 11),
        Text(
          title,
          style: const TextStyle(
            color: symptomNavy,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  InputDecoration inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: symptomTeal),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: symptomBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: symptomTeal,
          width: 1.5,
        ),
      ),
    );
  }

  Widget genderButton(String gender) {
    final bool isSelected = selectedGender == gender;

    return InkWell(
      onTap: () {
        setState(() {
          selectedGender = gender;
        });
      },
      borderRadius: BorderRadius.circular(13),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? symptomAqua : Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isSelected ? symptomTeal : symptomBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          gender,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? symptomTeal : symptomNavy,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget severityButton(String severity) {
    final bool isSelected = selectedSeverity == severity;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedSeverity = severity;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? symptomAqua : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? symptomTeal : symptomBorder,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Text(
            severity,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? symptomTeal : symptomNavy,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// SYMPTOM REVIEW SCREEN
// ORIGINAL REVIEW DESIGN
// =====================================================

class SymptomReviewScreen extends StatelessWidget {
  final int age;
  final String gender;
  final List<String> symptoms;
  final String duration;
  final String severity;

  const SymptomReviewScreen({
    super.key,
    required this.age,
    required this.gender,
    required this.symptoms,
    required this.duration,
    required this.severity,
  });

  // =====================================================
  // FRIENDLY SYMPTOM NAME
  // =====================================================

  String symptomDisplayName(String feature) {
    String cleaned = feature
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    cleaned = cleaned.replaceAll(RegExp(r'\.1$'), '');

    return cleaned
        .split(' ')
        .map((word) {
      if (word.isEmpty) return word;

      return word[0].toUpperCase() + word.substring(1);
    })
        .join(' ');
  }

  // =====================================================
  // DIRECT NAVIGATION TO ASSESSMENT RESULT
  // =====================================================

  void startAssessment(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AssessmentResultScreen(
          symptoms: symptoms,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: symptomBackground,
      appBar: AppBar(
        backgroundColor: symptomBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: symptomNavy,
          ),
        ),
        title: const Text(
          'Review Information',
          style: TextStyle(
            color: symptomNavy,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      symptomNavy,
                      symptomTeal,
                      symptomMint,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Confirm Your Details',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Review your information before starting the assessment.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Icon(
                      Icons.fact_check_rounded,
                      size: 43,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              reviewCard(
                title: 'Personal Information',
                icon: Icons.person_rounded,
                children: [
                  reviewRow('Age', '$age years'),
                  reviewRow('Gender', gender),
                ],
              ),

              const SizedBox(height: 17),

              reviewCard(
                title: 'Selected Symptoms',
                icon: Icons.medical_services_rounded,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 9,
                    children: symptoms.map((feature) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: symptomAqua,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: symptomBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: symptomTeal,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              symptomDisplayName(feature),
                              style: const TextStyle(
                                color: symptomNavy,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),

              const SizedBox(height: 17),

              reviewCard(
                title: 'Symptom Details',
                icon: Icons.access_time_rounded,
                children: [
                  reviewRow('Duration', duration),
                  reviewRow('Severity', severity),
                ],
              ),

              const SizedBox(height: 20),

              // DISCLAIMER

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: symptomGreen,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: symptomBorder),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: symptomTeal,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'The assessment result is for educational purposes and is not a medical diagnosis. Consult a healthcare professional for medical advice.',
                        style: TextStyle(
                          color: symptomNavy,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // GET PREDICTION BUTTON

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => startAssessment(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: symptomTeal,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: symptomTeal.withOpacity(0.25),
                    padding: const EdgeInsets.symmetric(vertical: 17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Get Prediction',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 9),
                      Icon(Icons.arrow_forward_rounded),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 13),

              // EDIT BUTTON

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: symptomTeal,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    side: const BorderSide(
                      color: symptomTeal,
                      width: 1.3,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'Edit Symptoms',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // REVIEW CARD
  // =====================================================

  Widget reviewCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: symptomBorder),
        boxShadow: [
          BoxShadow(
            color: symptomNavy.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: symptomAqua,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: symptomTeal,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Text(
                title,
                style: const TextStyle(
                  color: symptomNavy,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          ...children,
        ],
      ),
    );
  }

  // =====================================================
  // REVIEW ROW
  // =====================================================

  Widget reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.blueGrey,
                fontSize: 13,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: symptomNavy,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

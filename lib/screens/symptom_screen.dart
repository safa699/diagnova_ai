
import 'package:flutter/material.dart';
import 'package:diagnova_ai/screens/prediction_screen.dart';

// -----------------------------------------------------
// DIAGNOVA AI THEME COLORS
// -----------------------------------------------------

const Color symptomNavy = Color(0xFF102A43);
const Color symptomTeal = Color(0xFF087E8B);
const Color symptomMint = Color(0xFF65BFA9);
const Color symptomAqua = Color(0xFFDDF4F5);
const Color symptomGreen = Color(0xFFE8F7F2);
const Color symptomBlue = Color(0xFFE7F0FA);
const Color symptomBackground = Color(0xFFF4FAF9);
const Color symptomBorder = Color(0xFFDDEFEA);

// -----------------------------------------------------
// SYMPTOM SCREEN
// -----------------------------------------------------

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

  final List<Map<String, dynamic>> symptoms = [
    {'name': 'Fever', 'icon': Icons.thermostat_rounded},
    {'name': 'Headache', 'icon': Icons.psychology_rounded},
    {'name': 'Cough', 'icon': Icons.sick_rounded},
    {'name': 'Fatigue', 'icon': Icons.battery_1_bar_rounded},
    {'name': 'Sore Throat', 'icon': Icons.record_voice_over_rounded},
    {'name': 'Nausea', 'icon': Icons.sick_outlined},
    {'name': 'Body Pain', 'icon': Icons.accessibility_new_rounded},
    {'name': 'Runny Nose', 'icon': Icons.water_drop_rounded},
  ];

  @override
  void dispose() {
    ageController.dispose();
    super.dispose();
  }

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
        builder: (context) => SymptomReviewScreen(
          age: age,
          gender: selectedGender!,
          symptoms: selectedSymptoms.toList(),
          duration: selectedDuration,
          severity: selectedSeverity,
        ),
      ),
    );
  }

  // -----------------------------------------------------
  // BUILD SCREEN
  // -----------------------------------------------------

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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Let’s understand\nhow you feel',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            'Share your symptoms to get a preliminary health assessment.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.85),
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

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: symptoms.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,

                  // Increased card height to prevent overflow.
                  childAspectRatio: 1.25,
                ),
                itemBuilder: (context, index) {
                  final symptom = symptoms[index];
                  final String name = symptom['name'];
                  final IconData icon = symptom['icon'];

                  final bool isSelected =
                  selectedSymptoms.contains(name);

                  return InkWell(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          selectedSymptoms.remove(name);
                        } else {
                          selectedSymptoms.add(name);
                        }
                      });
                    },
                    borderRadius: BorderRadius.circular(17),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? symptomAqua : Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: isSelected ? symptomTeal : symptomBorder,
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
                              icon,
                              color: symptomTeal,
                              size: 21,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            name,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: symptomNavy,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          // Fixed-height selection indicator area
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
              ),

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
                value: selectedDuration,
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

              // CONTINUE BUTTON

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

  // -----------------------------------------------------
  // REUSABLE WIDGETS
  // -----------------------------------------------------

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

// -----------------------------------------------------
// SYMPTOM REVIEW SCREEN
// -----------------------------------------------------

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

  // -----------------------------------------------------
  // SEND INPUT TO TFLITE PREDICTION SCREEN
  // -----------------------------------------------------

  void startAssessment(BuildContext context) {
    final Map<String, int> modelInput = {
      'fever': symptoms.contains('Fever') ? 1 : 0,
      'cough': symptoms.contains('Cough') ? 1 : 0,
      'headache': symptoms.contains('Headache') ? 1 : 0,
      'sore_throat': symptoms.contains('Sore Throat') ? 1 : 0,
      'runny_nose': symptoms.contains('Runny Nose') ? 1 : 0,
      'fatigue': symptoms.contains('Fatigue') ? 1 : 0,
      'nausea': symptoms.contains('Nausea') ? 1 : 0,
      'body_pain': symptoms.contains('Body Pain') ? 1 : 0,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PredictionScreen(
          modelInput: modelInput,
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
                    children: symptoms.map((symptom) {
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
                              symptom,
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

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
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

  // -----------------------------------------------------
  // REVIEW CARD
  // -----------------------------------------------------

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

  // -----------------------------------------------------
  // REVIEW ROW
  // -----------------------------------------------------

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

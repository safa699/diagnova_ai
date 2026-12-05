
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color bookingTeal = Color(0xFF087E8B);
const Color bookingNavy = Color(0xFF102A43);
const Color bookingMint = Color(0xFF65BFA9);
const Color bookingAqua = Color(0xFFDDF4F5);
const Color bookingGreen = Color(0xFFE8F7F2);
const Color bookingBlue = Color(0xFFE7F0FA);
const Color bookingBackground = Color(0xFFF4FAF9);

class AppointmentBookingScreen extends StatefulWidget {
  final Map<String, dynamic> doctor;

  const AppointmentBookingScreen({
    super.key,
    required this.doctor,
  });

  @override
  State<AppointmentBookingScreen> createState() =>
      _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState
    extends State<AppointmentBookingScreen> {
  final TextEditingController patientController =
  TextEditingController();

  DateTime selectedDate =
  DateTime.now().add(const Duration(days: 1));

  String selectedTime = '10:00 AM';
  String appointmentType = 'In-person';

  bool isBooking = false;

  final List<String> timeSlots = [
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
  ];

  @override
  void dispose() {
    patientController.dispose();
    super.dispose();
  }

  Future<void> selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 90),
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: bookingTeal,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: bookingNavy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  // =====================================================
  // CONFIRM APPOINTMENT + FIRESTORE NOTIFICATION
  // =====================================================

  Future<void> confirmBooking() async {
    if (patientController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter patient name'),
          backgroundColor: bookingTeal,
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login before booking'),
        ),
      );
      return;
    }

    if (isBooking) return;

    setState(() {
      isBooking = true;
    });

    try {
      final firestore = FirebaseFirestore.instance;

      final String patientName =
      patientController.text.trim();

      final String doctorName =
          widget.doctor['name']?.toString() ?? 'Doctor';

      final DateTime appointmentDate = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
      );

      final String dateText =
          '${appointmentDate.day}/'
          '${appointmentDate.month}/'
          '${appointmentDate.year}';

      final appointmentRef =
      firestore.collection('appointments').doc();

      final notificationRef =
      firestore.collection('notifications').doc();

      final batch = firestore.batch();

      // Save appointment
      batch.set(appointmentRef, {
        'patientId': user.uid,
        'patientName': patientName,
        'doctorId': widget.doctor['id'] ?? '',
        'doctorName': doctorName,
        'specialty': widget.doctor['specialty'] ?? '',
        'doctorFee': widget.doctor['fee'] ?? '',
        'image': widget.doctor['image'] ?? '',
        'appointmentDate':
        Timestamp.fromDate(appointmentDate),
        'appointmentTime': selectedTime,
        'appointmentType': appointmentType,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Save notification in Firestore
      batch.set(notificationRef, {
        'userId': user.uid,
        'title': 'Appointment Request Submitted',
        'message':
        'Your appointment with $doctorName '
            'is booked for $dateText at $selectedTime. '
            'Status: Pending.',
        'type': 'appointment',
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
        'appointmentId': appointmentRef.id,
      });

      // Commit both documents together
      await batch.commit();

      if (!mounted) return;

      // =================================================
      // SUCCESS POPUP
      // =================================================

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            contentPadding: const EdgeInsets.fromLTRB(
              22, 24, 22, 12,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 70,
                  width: 70,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        bookingAqua,
                        bookingGreen,
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: bookingTeal,
                    size: 46,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Appointment Booked!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: bookingNavy,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your appointment with $doctorName '
                      'has been submitted successfully.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF526E85),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: bookingGreen,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        color: bookingTeal,
                        size: 17,
                      ),
                      SizedBox(width: 7),
                      Text(
                        'Status: Pending Confirmation',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: bookingTeal,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actionsPadding: const EdgeInsets.fromLTRB(
              20, 8, 20, 18,
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: bookingTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 13,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: const Text(
                    'View Confirmation',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      // Open appointment confirmation screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              AppointmentConfirmationScreen(
                doctorName: doctorName,
                patientName: patientName,
                date: selectedDate,
                time: selectedTime,
                appointmentType: appointmentType,
              ),
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Booking failed: ${e.message ?? e.code}',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Something went wrong. Please try again.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isBooking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String doctorName =
        widget.doctor['name']?.toString() ?? 'Doctor';

    final String specialty =
        widget.doctor['specialty']?.toString() ??
            'Medical Specialist';

    final String imageUrl =
        widget.doctor['image']?.toString() ?? '';

    return Scaffold(
      backgroundColor: bookingBackground,
      body: Stack(
        children: [
          Positioned(
            top: 250,
            right: -100,
            child: backgroundCircle(220, bookingAqua),
          ),
          Positioned(
            bottom: 50,
            left: -100,
            child: backgroundCircle(220, bookingBlue),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      18, 22, 18, 30,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _buildDoctorCard(
                          doctorName,
                          specialty,
                          imageUrl,
                        ),
                        const SizedBox(height: 25),
                        _sectionTitle(
                          'Patient Information',
                          Icons.person_outline_rounded,
                        ),
                        const SizedBox(height: 12),
                        _buildPatientField(),
                        const SizedBox(height: 25),
                        _sectionTitle(
                          'Appointment Date',
                          Icons.calendar_month_rounded,
                        ),
                        const SizedBox(height: 12),
                        _buildDatePicker(),
                        const SizedBox(height: 25),
                        _sectionTitle(
                          'Available Time',
                          Icons.access_time_rounded,
                        ),
                        const SizedBox(height: 12),
                        _buildTimeSlots(),
                        const SizedBox(height: 25),
                        _sectionTitle(
                          'Appointment Type',
                          Icons.medical_services_outlined,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: appointmentTypeCard(
                                'In-person',
                                Icons.local_hospital_outlined,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: appointmentTypeCard(
                                'Online',
                                Icons.video_call_outlined,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),
                        _buildBookingSummary(),
                        const SizedBox(height: 25),
                        _buildConfirmButton(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget backgroundCircle(double size, Color color) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.55),
      ),
    );
  }

  // =====================================================
  // HEADER
  // =====================================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF102A43),
            Color(0xFF087E8B),
            Color(0xFF65BFA9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.0, 0.55, 1.0],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: bookingAqua,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: bookingTeal,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Diagnova AI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: bookingMint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.health_and_safety_rounded,
                  color: bookingNavy,
                  size: 23,
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'Book Appointment',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Schedule your visit with a healthcare professional',
            style: TextStyle(
              color: Colors.white.withOpacity(0.92),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFDDF4F5),
                  Color(0xFFCDEFE5),
                ],
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Colors.white.withOpacity(0.35),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.favorite_rounded,
                  color: bookingTeal,
                  size: 21,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your health deserves the best care',
                    style: TextStyle(
                      color: bookingNavy,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          height: 34,
          width: 34,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [bookingAqua, bookingGreen],
            ),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: bookingTeal,
            size: 19,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: bookingNavy,
          ),
        ),
      ],
    );
  }

  // =====================================================
  // DOCTOR CARD
  // =====================================================

  Widget _buildDoctorCard(
      String doctorName,
      String specialty,
      String imageUrl,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: const Color(0xFFDDEFEA),
        ),
        boxShadow: [
          BoxShadow(
            color: bookingTeal.withOpacity(0.07),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 82,
            width: 82,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [bookingTeal, bookingMint],
              ),
              borderRadius: BorderRadius.circular(19),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: imageUrl.isNotEmpty
                  ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) {
                  return doctorPlaceholder();
                },
              )
                  : doctorPlaceholder(),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctorName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: bookingNavy,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  specialty,
                  style: const TextStyle(
                    color: bookingTeal,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: bookingGreen,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Selected Doctor',
                    style: TextStyle(
                      color: bookingTeal,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget doctorPlaceholder() {
    return Container(
      color: bookingAqua,
      child: const Icon(
        Icons.person_rounded,
        size: 43,
        color: bookingTeal,
      ),
    );
  }

  // =====================================================
  // PATIENT FIELD
  // =====================================================

  Widget _buildPatientField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFDDEFEA),
        ),
      ),
      child: TextField(
        controller: patientController,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          hintText: 'Enter patient full name',
          hintStyle: const TextStyle(
            color: Color(0xFF9AAEAD),
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.person_outline_rounded,
            color: bookingTeal,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 17,
          ),
        ),
      ),
    );
  }

  // =====================================================
  // DATE PICKER
  // =====================================================

  Widget _buildDatePicker() {
    return InkWell(
      onTap: selectDate,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [bookingAqua, bookingGreen],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFCDE9E3),
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 43,
              width: 43,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.calendar_month_rounded,
                color: bookingTeal,
                size: 23,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selected Date',
                    style: TextStyle(
                      color: Color(0xFF78918F),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                    style: const TextStyle(
                      color: bookingNavy,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.edit_calendar_rounded,
              color: bookingTeal,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // TIME SLOTS
  // =====================================================

  Widget _buildTimeSlots() {
    return Wrap(
      spacing: 10,
      runSpacing: 11,
      children: timeSlots.map((time) {
        final bool isSelected = selectedTime == time;

        return ChoiceChip(
          label: Text(time),
          selected: isSelected,
          selectedColor: bookingTeal,
          backgroundColor: Colors.white,
          showCheckmark: false,
          side: BorderSide(
            color: isSelected
                ? bookingTeal
                : const Color(0xFFDDEFEA),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : bookingNavy,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          onSelected: (selected) {
            setState(() {
              selectedTime = time;
            });
          },
        );
      }).toList(),
    );
  }

  // =====================================================
  // APPOINTMENT TYPE
  // =====================================================

  Widget appointmentTypeCard(String type, IconData icon) {
    final bool selected = appointmentType == type;

    return InkWell(
      onTap: () {
        setState(() {
          appointmentType = type;
        });
      },
      borderRadius: BorderRadius.circular(17),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(
          vertical: 19,
          horizontal: 10,
        ),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
            colors: [bookingAqua, bookingGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected
                ? bookingTeal
                : const Color(0xFFDDEFEA),
            width: selected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: bookingTeal.withOpacity(0.04),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: bookingTeal,
              size: 29,
            ),
            const SizedBox(height: 9),
            Text(
              type,
              style: const TextStyle(
                color: bookingNavy,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 5),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.circle_outlined,
              color: bookingTeal,
              size: 17,
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // BOOKING SUMMARY
  // =====================================================

  Widget _buildBookingSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFE8F7F2),
            Color(0xFFE7F0FA),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFD5EAE7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.receipt_long_rounded,
                color: bookingTeal,
                size: 21,
              ),
              SizedBox(width: 9),
              Text(
                'Booking Summary',
                style: TextStyle(
                  color: bookingNavy,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          _summaryRow(
            'Date',
            '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
          ),
          _summaryRow('Time', selectedTime),
          _summaryRow('Appointment Type', appointmentType),
          _summaryRow('Status', 'Pending'),
        ],
      ),
    );
  }

  Widget _summaryRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF78918F),
                fontSize: 12,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: bookingNavy,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // CONFIRM BUTTON
  // =====================================================

  Widget _buildConfirmButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: isBooking ? null : confirmBooking,
        style: ElevatedButton.styleFrom(
          backgroundColor: bookingTeal,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
          bookingTeal.withOpacity(0.6),
          elevation: 3,
          shadowColor: bookingTeal.withOpacity(0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: isBooking
            ? const CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2.5,
        )
            : const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_month_rounded,
              size: 20,
            ),
            SizedBox(width: 10),
            Text(
              'Confirm Appointment',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// APPOINTMENT CONFIRMATION SCREEN
// =====================================================

class AppointmentConfirmationScreen extends StatelessWidget {
  final String doctorName;
  final String patientName;
  final DateTime date;
  final String time;
  final String appointmentType;

  const AppointmentConfirmationScreen({
    super.key,
    required this.doctorName,
    required this.patientName,
    required this.date,
    required this.time,
    required this.appointmentType,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bookingBackground,
      body: Stack(
        children: [
          Positioned(
            top: -90,
            right: -80,
            child: Container(
              height: 240,
              width: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bookingAqua.withOpacity(0.6),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildConfirmationHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      20, 20, 20, 25,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Container(
                          height: 100,
                          width: 100,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                bookingAqua,
                                bookingGreen,
                                bookingBlue,
                              ],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            color: bookingTeal,
                            size: 65,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Booking Request Saved!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: bookingNavy,
                          ),
                        ),
                        const SizedBox(height: 9),
                        const Text(
                          'Your appointment request has been submitted successfully.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF78918F),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildConfirmationDetails(),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: bookingAqua,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: bookingTeal,
                                size: 21,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Your appointment is currently Pending confirmation.',
                                  style: TextStyle(
                                    color: bookingNavy,
                                    fontSize: 11,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.popUntil(
                                context,
                                    (route) => route.isFirst,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: bookingTeal,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: const Text(
                              'Back to Home',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 23),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF102A43),
            Color(0xFF087E8B),
            Color(0xFF65BFA9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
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
                  color: bookingAqua,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: bookingTeal,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Diagnova AI',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Appointment Confirmation',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Your booking details are ready',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationDetails() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFDDEFEA),
        ),
        boxShadow: [
          BoxShadow(
            color: bookingTeal.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Appointment Details',
            style: TextStyle(
              color: bookingNavy,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          _detailRow('Doctor', doctorName),
          _detailRow('Patient', patientName),
          _detailRow(
            'Date',
            '${date.day}/${date.month}/${date.year}',
          ),
          _detailRow('Time', time),
          _detailRow('Type', appointmentType),
          _detailRow('Status', 'Pending'),
        ],
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF829B99),
                fontSize: 12,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: bookingNavy,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

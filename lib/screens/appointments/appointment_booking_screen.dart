
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:diagnova_ai/constants/app_colors.dart';
import 'package:diagnova_ai/widgets/custom_button.dart';
import 'package:diagnova_ai/widgets/custom_text_field.dart';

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
              primary: AppColors.teal,
              onPrimary: AppColors.white,
              surface: AppColors.white,
              onSurface: AppColors.navy,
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
          backgroundColor: AppColors.teal,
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

      // Save notification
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

      // Success popup
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            contentPadding: const EdgeInsets.fromLTRB(
              22,
              24,
              22,
              12,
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
                        AppColors.aqua,
                        AppColors.green,
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.teal,
                    size: 46,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Appointment Booked!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.navy,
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
                    color: AppColors.bodyText,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        color: AppColors.teal,
                        size: 17,
                      ),
                      SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          'Status: Pending Confirmation',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.teal,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actionsPadding: const EdgeInsets.fromLTRB(
              20,
              8,
              20,
              18,
            ),
            actions: [
              CustomButton(
                text: 'View Confirmation',
                icon: Icons.check_circle_outline_rounded,
                height: 46,
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      // Open confirmation screen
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
          backgroundColor: AppColors.error,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Something went wrong. Please try again.',
          ),
          backgroundColor: AppColors.error,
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
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 250,
            right: -100,
            child: backgroundCircle(
              220,
              AppColors.aqua,
            ),
          ),
          Positioned(
            bottom: 50,
            left: -100,
            child: backgroundCircle(
              220,
              AppColors.blueSoft,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      18,
                      22,
                      18,
                      30,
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
        color: color.withValues(alpha: 0.55),
      ),
    );
  }

  // =====================================================
  // HEADER
  // =====================================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        20,
        15,
        20,
        22,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.navy,
            AppColors.teal,
            AppColors.mint,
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
                  color: AppColors.aqua,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: AppColors.teal,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Diagnova AI',
                  style: TextStyle(
                    color: AppColors.white,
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
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.health_and_safety_rounded,
                  color: AppColors.navy,
                  size: 23,
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'Book Appointment',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Schedule your visit with a healthcare professional',
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.92),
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
                  AppColors.aqua,
                  AppColors.greenSoft,
                ],
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.35),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.favorite_rounded,
                  color: AppColors.teal,
                  size: 21,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your health deserves the best care',
                    style: TextStyle(
                      color: AppColors.navy,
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
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.aqua,
                AppColors.green,
              ],
            ),
            borderRadius: BorderRadius.all(
              Radius.circular(11),
            ),
          ),
          child: Icon(
            icon,
            color: AppColors.teal,
            size: 19,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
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
        color: AppColors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.07),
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
                colors: [
                  AppColors.teal,
                  AppColors.mint,
                ],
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
                    color: AppColors.navy,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  specialty,
                  style: const TextStyle(
                    color: AppColors.teal,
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
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Selected Doctor',
                    style: TextStyle(
                      color: AppColors.teal,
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
      color: AppColors.aqua,
      child: const Icon(
        Icons.person_rounded,
        size: 43,
        color: AppColors.teal,
      ),
    );
  }

  // =====================================================
  // PATIENT FIELD
  // =====================================================

  Widget _buildPatientField() {
    return CustomTextField(
      controller: patientController,
      label: 'Patient Name',
      hint: 'Enter patient full name',
      prefixIcon: Icons.person_outline_rounded,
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
            colors: [
              AppColors.aqua,
              AppColors.green,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.borderSoft,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 43,
              width: 43,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.calendar_month_rounded,
                color: AppColors.teal,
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
                      color: AppColors.labelMuted,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.edit_calendar_rounded,
              color: AppColors.teal,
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
          selectedColor: AppColors.teal,
          backgroundColor: AppColors.white,
          showCheckmark: false,
          side: BorderSide(
            color: isSelected
                ? AppColors.teal
                : AppColors.border,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          labelStyle: TextStyle(
            color: isSelected
                ? AppColors.white
                : AppColors.navy,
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

  Widget appointmentTypeCard(
      String type,
      IconData icon,
      ) {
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
            colors: [
              AppColors.aqua,
              AppColors.green,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : null,
          color: selected ? null : AppColors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected
                ? AppColors.teal
                : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.teal.withValues(alpha: 0.04),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: AppColors.teal,
              size: 29,
            ),
            const SizedBox(height: 9),
            Text(
              type,
              style: const TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 5),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.circle_outlined,
              color: AppColors.teal,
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
            AppColors.green,
            AppColors.blueSoft,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.borderMuted,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.receipt_long_rounded,
                color: AppColors.teal,
                size: 21,
              ),
              SizedBox(width: 9),
              Text(
                'Booking Summary',
                style: TextStyle(
                  color: AppColors.navy,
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
                color: AppColors.labelMuted,
                fontSize: 12,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.navy,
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
    return CustomButton(
      text: 'Confirm Appointment',
      icon: Icons.calendar_month_rounded,
      height: 55,
      isLoading: isBooking,
      onPressed: isBooking ? null : confirmBooking,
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
      backgroundColor: AppColors.background,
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
                color: AppColors.aqua.withValues(alpha: 0.6),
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
                      20,
                      20,
                      20,
                      25,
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
                                AppColors.aqua,
                                AppColors.green,
                                AppColors.blueSoft,
                              ],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.teal,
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
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 9),
                        const Text(
                          'Your appointment request has been submitted successfully.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.labelMuted,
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
                            color: AppColors.aqua,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: AppColors.teal,
                                size: 21,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Your appointment is currently Pending confirmation.',
                                  style: TextStyle(
                                    color: AppColors.navy,
                                    fontSize: 11,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        CustomButton(
                          text: 'Back to Home',
                          icon: Icons.home_rounded,
                          height: 54,
                          onPressed: () {
                            Navigator.popUntil(
                              context,
                                  (route) => route.isFirst,
                            );
                          },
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
      padding: const EdgeInsets.fromLTRB(
        20,
        15,
        20,
        23,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.navy,
            AppColors.teal,
            AppColors.mint,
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
                  color: AppColors.aqua,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: AppColors.teal,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Diagnova AI',
                style: TextStyle(
                  color: AppColors.white,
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
              color: AppColors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Your booking details are ready',
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.9),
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
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.06),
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
              color: AppColors.navy,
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
                color: AppColors.detailMuted,
                fontSize: 12,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.navy,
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

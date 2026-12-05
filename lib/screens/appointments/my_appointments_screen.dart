
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:diagnova_ai/constants/app_colors.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() =>
      _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  int selectedTab = 0;

  final User? currentUser = FirebaseAuth.instance.currentUser;

  Stream<QuerySnapshot<Map<String, dynamic>>> getAppointments() {
    return FirebaseFirestore.instance
        .collection('appointments')
        .where('patientId', isEqualTo: currentUser!.uid)
        .snapshots();
  }

  bool isUpcoming(String status) {
    final normalizedStatus = status.toLowerCase();

    return normalizedStatus == 'pending' ||
        normalizedStatus == 'upcoming' ||
        normalizedStatus == 'confirmed';
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> filterAppointments(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> appointments,
      ) {
    if (selectedTab == 0) {
      return appointments.where((doc) {
        final status = doc.data()['status']?.toString() ?? '';
        return isUpcoming(status);
      }).toList();
    }

    if (selectedTab == 1) {
      return appointments.where((doc) {
        final status =
        (doc.data()['status']?.toString() ?? '').toLowerCase();
        return status == 'completed';
      }).toList();
    }

    return appointments.where((doc) {
      final status =
      (doc.data()['status']?.toString() ?? '').toLowerCase();
      return status == 'cancelled';
    }).toList();
  }

  Future<void> cancelAppointment(String documentId) async {
    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(documentId)
          .update({
        'status': 'Cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appointment cancelled successfully'),
          backgroundColor: AppColors.teal,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to cancel appointment: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void showCancelDialog(String documentId) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Cancel Appointment?',
            style: TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to cancel this appointment?',
            style: TextStyle(
              color: Colors.black54,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'No, Keep It',
                style: TextStyle(color: AppColors.teal),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
                cancelAppointment(documentId);
              },
              child: const Text('Yes, Cancel'),
            ),
          ],
        );
      },
    );
  }

  String formatDate(dynamic date) {
    DateTime? parsedDate;

    if (date is Timestamp) {
      parsedDate = date.toDate();
    } else if (date is DateTime) {
      parsedDate = date;
    } else if (date is String) {
      parsedDate = DateTime.tryParse(date);
    }

    if (parsedDate == null) {
      return date?.toString() ?? 'Date not available';
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${parsedDate.day} ${months[parsedDate.month - 1]} ${parsedDate.year}';
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.danger;
      case 'confirmed':
        return AppColors.teal;
      default:
        return AppColors.warning;
    }
  }

  Color getStatusBackground(String status) {
    return getStatusColor(status).withValues(alpha: 0.12);
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text(
            'Please login to view your appointments',
            style: TextStyle(color: AppColors.navy),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -80,
            child: _backgroundCircle(
              250,
              AppColors.gradientMint,
            ),
          ),
          Positioned(
            top: 300,
            left: -100,
            child: _backgroundCircle(
              220,
              AppColors.aqua,
            ),
          ),
          Positioned(
            bottom: -100,
            right: -60,
            child: _backgroundCircle(
              240,
              AppColors.blueSoft,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 22),
                _buildTabs(),
                const SizedBox(height: 18),
                Expanded(
                  child: StreamBuilder<
                      QuerySnapshot<Map<String, dynamic>>>(
                    stream: getAppointments(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.teal,
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return _buildMessage(
                          Icons.error_outline,
                          'Something went wrong',
                          'Please try again later.',
                        );
                      }

                      if (!snapshot.hasData ||
                          snapshot.data!.docs.isEmpty) {
                        return _buildMessage(
                          Icons.calendar_month_outlined,
                          'No Appointments Yet',
                          'Your appointments will appear here.',
                        );
                      }

                      final allAppointments =
                      snapshot.data!.docs.toList();

                      allAppointments.sort((a, b) {
                        final dateA =
                            a.data()['appointmentDate']?.toString() ?? '';
                        final dateB =
                            b.data()['appointmentDate']?.toString() ?? '';

                        return dateA.compareTo(dateB);
                      });

                      final appointments =
                      filterAppointments(allAppointments);

                      if (appointments.isEmpty) {
                        return _buildMessage(
                          Icons.event_available_outlined,
                          'No Appointments Found',
                          'There are no appointments in this category.',
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          18,
                          4,
                          18,
                          25,
                        ),
                        itemCount: appointments.length,
                        itemBuilder: (context, index) {
                          final doc = appointments[index];

                          return _buildAppointmentCard(
                            doc.data(),
                            doc.id,
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _backgroundCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.55),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 25),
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
                height: 45,
                width: 45,
                decoration: BoxDecoration(
                  color: AppColors.aqua,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: AppColors.teal,
                  size: 25,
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
                  Icons.notifications_none_rounded,
                  color: AppColors.navy,
                  size: 23,
                ),
              ),
            ],
          ),
          const SizedBox(height: 27),
          const Text(
            'My Appointments',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Manage and track your doctor appointments',
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.92),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.aqua,
                  AppColors.gradientMint,
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.35),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.health_and_safety_rounded,
                  color: AppColors.teal,
                  size: 22,
                ),
                SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'Your health journey, organized in one place',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.teal,
                  size: 13,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // APPOINTMENT TABS
  Widget _buildTabs() {
    final tabs = [
      'Upcoming',
      'Completed',
      'Cancelled',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.teal.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: List.generate(tabs.length, (index) {
            final isSelected = selectedTab == index;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    selectedTab = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                      colors: [
                        AppColors.navy,
                        AppColors.teal,
                        AppColors.mint,
                      ],
                    )
                        : null,
                    color: isSelected ? null : Colors.transparent,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Center(
                    child: Text(
                      tabs[index],
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.white
                            : AppColors.navy.withValues(alpha: 0.65),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // APPOINTMENT CARD
  Widget _buildAppointmentCard(
      Map<String, dynamic> data,
      String documentId,
      ) {
    final doctorName =
        data['doctorName']?.toString() ?? 'Doctor';

    final specialty =
        data['specialty']?.toString() ?? 'General Physician';

    final date = formatDate(data['appointmentDate']);

    final time =
        data['appointmentTime']?.toString() ?? 'Not specified';

    final type =
        data['appointmentType']?.toString() ?? 'Consultation';

    final status =
        data['status']?.toString() ?? 'Pending';

    final imageUrl = data['image']?.toString() ?? '';

    final canCancel = isUpcoming(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 17),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.075),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 70,
                  width: 70,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.aqua,
                        AppColors.gradientMint,
                        AppColors.blueSoft,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) {
                      return const Icon(
                        Icons.person_rounded,
                        color: AppColors.teal,
                        size: 38,
                      );
                    },
                  )
                      : const Icon(
                    Icons.person_rounded,
                    color: AppColors.teal,
                    size: 38,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        specialty,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.teal,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: getStatusBackground(status),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: getStatusColor(status),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.more_horiz_rounded,
                  color: AppColors.textHint,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              color: AppColors.border.withValues(alpha: 0.9),
              height: 1,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
            child: Row(
              children: [
                Expanded(
                  child: _detailItem(
                    Icons.calendar_month_rounded,
                    'Date',
                    date,
                    AppColors.greenSoft,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _detailItem(
                    Icons.access_time_rounded,
                    'Time',
                    time,
                    AppColors.aqua,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 15),
            child: Row(
              children: [
                Expanded(
                  child: _detailItem(
                    Icons.medical_services_outlined,
                    'Appointment',
                    type,
                    AppColors.blueSoft,
                  ),
                ),
              ],
            ),
          ),
          if (canCancel)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: () {
                    showCancelDialog(documentId);
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 17,
                  ),
                  label: const Text(
                    'Cancel Appointment',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: BorderSide(
                      color: AppColors.danger.withValues(alpha: 0.25),
                    ),
                    backgroundColor:
                    AppColors.danger.withValues(alpha: 0.045),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // APPOINTMENT DETAIL ITEM
  Widget _detailItem(
      IconData icon,
      String title,
      String value,
      Color background,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.teal,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.labelMuted,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY / ERROR MESSAGE
  Widget _buildMessage(
      IconData icon,
      String title,
      String subtitle,
      ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 35),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 100,
              width: 100,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.aqua,
                    AppColors.gradientMint,
                    AppColors.blueSoft,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 46,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

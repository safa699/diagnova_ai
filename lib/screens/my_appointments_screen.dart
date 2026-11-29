
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() =>
      _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState
    extends State<MyAppointmentsScreen> {
  int selectedTab = 0;

  // Diagnova AI Theme Colors
  static const Color primaryTeal = Color(0xFF087E8B);
  static const Color darkNavy = Color(0xFF102A43);
  static const Color mintGreen = Color(0xFF65BFA9);
  static const Color lightGreen = Color(0xFFE8F7F2);
  static const Color aqua = Color(0xFFDDF4F5);
  static const Color softBlue = Color(0xFFE7F0FA);
  static const Color backgroundColor = Color(0xFFF4FAF9);

  final User? currentUser = FirebaseAuth.instance.currentUser;

  Stream<QuerySnapshot> getAppointments() {
    return FirebaseFirestore.instance
        .collection('appointments')
        .where('patientId', isEqualTo: currentUser!.uid)
        .snapshots();
  }

  bool isUpcoming(String status) {
    return status.toLowerCase() == 'pending' ||
        status.toLowerCase() == 'upcoming' ||
        status.toLowerCase() == 'confirmed';
  }

  List<QueryDocumentSnapshot> filterAppointments(
      List<QueryDocumentSnapshot> appointments,
      ) {
    if (selectedTab == 0) {
      return appointments.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final status = data['status']?.toString() ?? '';
        return isUpcoming(status);
      }).toList();
    }

    if (selectedTab == 1) {
      return appointments.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final status =
        (data['status']?.toString() ?? '').toLowerCase();
        return status == 'completed';
      }).toList();
    }

    return appointments.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final status =
      (data['status']?.toString() ?? '').toLowerCase();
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
          backgroundColor: primaryTeal,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to cancel appointment: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void showCancelDialog(String documentId) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Cancel Appointment?',
            style: TextStyle(
              color: darkNavy,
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
                style: TextStyle(color: primaryTeal),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryTeal,
                foregroundColor: Colors.white,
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
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return '${parsedDate.day} ${months[parsedDate.month - 1]} ${parsedDate.year}';
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF239B75);
      case 'cancelled':
        return const Color(0xFFE36D6D);
      case 'confirmed':
        return const Color(0xFF2586B8);
      default:
        return const Color(0xFFB58B32);
    }
  }

  Color getStatusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFFE2F6ED);
      case 'cancelled':
        return const Color(0xFFFFEAEA);
      case 'confirmed':
        return const Color(0xFFE4F3FC);
      default:
        return const Color(0xFFFFF5DC);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login to view your appointments'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // Soft colorful background
          Positioned(
            top: -100,
            right: -80,
            child: _backgroundCircle(
              250,
              const Color(0xFFD4F0E8),
            ),
          ),
          Positioned(
            top: 300,
            left: -100,
            child: _backgroundCircle(
              220,
              const Color(0xFFDDF3F5),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -60,
            child: _backgroundCircle(
              240,
              const Color(0xFFE0F0FA),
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
                  child: StreamBuilder<QuerySnapshot>(
                    stream: getAppointments(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: primaryTeal,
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
                        final dataA =
                        a.data() as Map<String, dynamic>;
                        final dataB =
                        b.data() as Map<String, dynamic>;

                        final dateA =
                            dataA['appointmentDate']?.toString() ?? '';
                        final dateB =
                            dataB['appointmentDate']?.toString() ?? '';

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
                          18, 4, 18, 25,
                        ),
                        itemCount: appointments.length,
                        itemBuilder: (context, index) {
                          final doc = appointments[index];
                          final data =
                          doc.data() as Map<String, dynamic>;

                          return _buildAppointmentCard(
                            data,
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
        color: color.withOpacity(0.55),
      ),
    );
  }

  // Updated Medical Records Matching Header
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 25),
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
              // Light Aqua Icon Tile
              Container(
                height: 45,
                width: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDF4F5),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: primaryTeal,
                  size: 25,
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

              // Mint Green Icon Tile
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: mintGreen,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: darkNavy,
                  size: 23,
                ),
              ),
            ],
          ),

          const SizedBox(height: 27),

          const Text(
            'My Appointments',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.2,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            'Manage and track your doctor appointments',
            style: TextStyle(
              color: Colors.white.withOpacity(0.92),
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 20),

          // Aqua and Mint Information Strip
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFDDF4F5),
                  Color(0xFFCDEFE5),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.35),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.health_and_safety_rounded,
                  color: primaryTeal,
                  size: 22,
                ),
                SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'Your health journey, organized in one place',
                    style: TextStyle(
                      color: darkNavy,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: primaryTeal,
                  size: 13,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Appointment Tabs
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
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: const Color(0xFFDCEFEA),
          ),
          boxShadow: [
            BoxShadow(
              color: primaryTeal.withOpacity(0.06),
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
                        Color(0xFF102A43),
                        Color(0xFF087E8B),
                        Color(0xFF65BFA9),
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
                            ? Colors.white
                            : darkNavy.withOpacity(0.65),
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

  // Appointment Card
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
        color: Colors.white.withOpacity(0.97),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFFDDEFEA),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryTeal.withOpacity(0.075),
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
                        Color(0xFFDDF4F5),
                        Color(0xFFCDEFE5),
                        Color(0xFFE7F0FA),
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
                        color: primaryTeal,
                        size: 38,
                      );
                    },
                  )
                      : const Icon(
                    Icons.person_rounded,
                    color: primaryTeal,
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
                          color: darkNavy,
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
                          color: primaryTeal,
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
                  color: Color(0xFF9BB5B3),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              color: const Color(0xFFDDEFEA).withOpacity(0.9),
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
                    lightGreen,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _detailItem(
                    Icons.access_time_rounded,
                    'Time',
                    time,
                    aqua,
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
                    softBlue,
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
                    foregroundColor: const Color(0xFFE16D6D),
                    side: const BorderSide(
                      color: Color(0xFFF3CACA),
                    ),
                    backgroundColor: const Color(0xFFFFF7F6),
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

  // Appointment Detail Item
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
            color: primaryTeal,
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
                    color: Color(0xFF78918F),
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
                    color: darkNavy,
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

  // Empty / Error Message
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
                    Color(0xFFDDF4F5),
                    Color(0xFFCDEFE5),
                    Color(0xFFE7F0FA),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 46,
                color: primaryTeal,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: darkNavy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF829B99),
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

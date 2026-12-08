import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:diagnova_ai/constants/app_colors.dart';

import 'package:diagnova_ai/screens/medical/symptom_screen.dart';
import 'package:diagnova_ai/screens/appointments/doctor_finder_screen.dart';
import 'package:diagnova_ai/screens/appointments/my_appointments_screen.dart';
import 'package:diagnova_ai/screens/medical/medical_records_screen.dart';
import 'package:diagnova_ai/screens/profile/profile_screen.dart';
import 'package:diagnova_ai/screens/notifications/notifications_screen.dart';
import 'package:diagnova_ai/screens/ai/ai_assistant_screen.dart';
import 'package:diagnova_ai/screens/medicine/medicine_reminder_screen.dart';
import 'package:diagnova_ai/screens/medicine/medicine_store_screen.dart';
import 'package:diagnova_ai/screens/prescription/scan_prescription_screen.dart';

// =====================================================
// HOME SCREEN
// =====================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    DashboardScreen(),
    MyAppointmentsScreen(),
    MedicalRecordsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      body: SafeArea(
        child: screens[selectedIndex],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 5, 14, 8),
          padding: const EdgeInsets.symmetric(
            horizontal: 5,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: AppColors.navBarSurface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.navBorder),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.13),
                blurRadius: 18,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                selected: selectedIndex == 0,
                onTap: () => setState(() => selectedIndex = 0),
              ),
              _NavItem(
                icon: Icons.calendar_month_rounded,
                label: 'Appointments',
                selected: selectedIndex == 1,
                onTap: () => setState(() => selectedIndex = 1),
              ),

              // CENTER PRESCRIPTION SCANNER
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ScanPrescriptionScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(22),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 43,
                          width: 43,
                          decoration: BoxDecoration(
                            color: AppColors.teal,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.teal.withValues(alpha: 0.25),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.document_scanner_rounded,
                            color: Colors.white,
                            size: 23,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Scan',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.teal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              _NavItem(
                icon: Icons.folder_rounded,
                label: 'Records',
                selected: selectedIndex == 2,
                onTap: () => setState(() => selectedIndex = 2),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: 'Profile',
                selected: selectedIndex == 3,
                onTap: () => setState(() => selectedIndex = 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// BOTTOM NAVIGATION ITEM
// =====================================================

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.navSelectedText
        : AppColors.navUnselectedText;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(
            vertical: 9,
            horizontal: 2,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.navSelectedBackground
                : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 26, color: color),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                  selected ? FontWeight.bold : FontWeight.w600,
                  color: color,
                ),
              ),
              if (selected)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  height: 3,
                  width: 24,
                  decoration: BoxDecoration(
                    color: AppColors.navSelectedText,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// DASHBOARD
// =====================================================

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void openPage(BuildContext context, Widget page) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => page,
      ),
    );
  }

  void showAllServices(BuildContext context) {
    final dashboardContext = context;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 5,
                    width: 45,
                    decoration: BoxDecoration(
                      color: AppColors.sheetHandle,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'All Services',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 18),

                  _AllServiceTile(
                    icon: Icons.medical_services_rounded,
                    title: 'Symptom Checker',
                    subtitle: 'Check your symptoms',
                    color: AppColors.teal,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      openPage(dashboardContext, const SymptomScreen());
                    },
                  ),

                  _AllServiceTile(
                    icon: Icons.calendar_month_rounded,
                    title: 'Appointments',
                    subtitle: 'Find and book a doctor',
                    color: AppColors.serviceBlue,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      openPage(
                        dashboardContext,
                        const DoctorFinderScreen(),
                      );
                    },
                  ),

                  _AllServiceTile(
                    icon: Icons.medication_rounded,
                    title: 'Medicine Reminder',
                    subtitle: 'Manage medicines and daily reminders',
                    color: AppColors.teal,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      openPage(
                        dashboardContext,
                        const MedicineReminderScreen(),
                      );
                    },
                  ),

                  _AllServiceTile(
                    icon: Icons.local_pharmacy_rounded,
                    title: 'Medicine Store',
                    subtitle: 'Browse medicines and product details',
                    color: AppColors.serviceGreen,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      openPage(
                        dashboardContext,
                        MedicineStoreScreen(),
                      );
                    },
                  ),

                  _AllServiceTile(
                    icon: Icons.event_available_rounded,
                    title: 'My Appointments',
                    subtitle: 'View your Firebase bookings',
                    color: AppColors.serviceGreen,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      openPage(
                        dashboardContext,
                        const MyAppointmentsScreen(),
                      );
                    },
                  ),

                  _AllServiceTile(
                    icon: Icons.folder_rounded,
                    title: 'Medical Records',
                    subtitle: 'Manage your reports',
                    color: AppColors.servicePurple,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      openPage(
                        dashboardContext,
                        const MedicalRecordsScreen(),
                      );
                    },
                  ),

                  _AllServiceTile(
                    icon: Icons.document_scanner_rounded,
                    title: 'Prescription Scanner',
                    subtitle: 'Scan and save your prescription',
                    color: AppColors.teal,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      openPage(
                        dashboardContext,
                        const ScanPrescriptionScreen(),
                      );
                    },
                  ),

                  _AllServiceTile(
                    icon: Icons.smart_toy_rounded,
                    title: 'AI Assistant',
                    subtitle: 'Health guidance',
                    color: AppColors.teal,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      openPage(
                        dashboardContext,
                        const AiAssistantScreen(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.dashboardGradient1,
            AppColors.dashboardGradient2,
            AppColors.dashboardGradient3,
            AppColors.dashboardGradient4,
          ],
        ),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==========================================
            // HEADER - UNCHANGED
            // ==========================================

            Row(
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.logoGradientStart,
                        AppColors.logoGradientEnd,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.teal.withValues(alpha: 0.25),
                        blurRadius: 13,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.monitor_heart_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DIAGNOVA AI',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                          letterSpacing: 0.6,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Your Smart Health Companion',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.bodyText,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.navy.withValues(alpha: 0.08),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: IconButton(
                    onPressed: () {
                      openPage(context, const NotificationsScreen());
                    },
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.navy,
                      size: 27,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ==========================================
            // HERO CARD - UNCHANGED
            // ==========================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppColors.heroGradientStart,
                    AppColors.teal,
                    Color(0xFF159EAA),
                    AppColors.heroGradientEnd,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(27),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.heroGradientStart.withValues(
                      alpha: 0.28,
                    ),
                    blurRadius: 22,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -35,
                    right: 50,
                    child: _CircleDecoration(
                      size: 110,
                      color: Colors.white.withValues(alpha: 0.09),
                    ),
                  ),
                  Positioned(
                    bottom: -45,
                    right: -20,
                    child: _CircleDecoration(
                      size: 130,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  const Positioned(
                    right: 3,
                    bottom: 35,
                    child: Icon(
                      Icons.add_circle_outline_rounded,
                      color: Color(0x66FFFFFF),
                      size: 48,
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.favorite_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(height: 13),
                            const Text(
                              'Your Health,\nOur Priority',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 9),
                            const Text(
                              'Your personal health companion '
                                  'is always here to help.',
                              style: TextStyle(
                                color: AppColors.heroSubtitle,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  openPage(context, const SymptomScreen());
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.navy,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Check Symptoms',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 5),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        flex: 4,
                        child: DoctorRobot(),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ==========================================
            // EXPLORE OUR SERVICES
            // ==========================================

            const SizedBox(height: 25),

            Row(
              children: [
                Container(
                  height: 25,
                  width: 4,
                  decoration: BoxDecoration(
                    color: AppColors.teal,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text(
                    'Explore Our Services',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => showAllServices(context),
                  child: const Row(
                    children: [
                      Text(
                        'View All',
                        style: TextStyle(
                          color: AppColors.teal,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: AppColors.teal,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),

            const Text(
              'Everything you need for smarter healthcare.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.bodyText,
              ),
            ),

            const SizedBox(height: 16),

            // SERVICE GRID
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 13,
              mainAxisSpacing: 13,
              childAspectRatio: 1.08,
              children: [
                ServiceCard(
                  title: 'Symptom Checker',
                  favoriteId: 'symptom_checker',
                  subtitle: 'Analyze your symptoms',
                  icon: Icons.health_and_safety_rounded,
                  color: AppColors.serviceTeal,
                  background: AppColors.serviceTealBackground,
                  onTap: () => openPage(
                    context,
                    const SymptomScreen(),
                  ),
                ),
                ServiceCard(
                  title: 'Find a Doctor',
                  favoriteId: 'find_doctor',
                  subtitle: 'Book your appointment',
                  icon: Icons.calendar_month_rounded,
                  color: AppColors.serviceBlue,
                  background: AppColors.serviceBlueBackground,
                  onTap: () => openPage(
                    context,
                    const DoctorFinderScreen(),
                  ),
                ),
                ServiceCard(
                  title: 'Medical Records',
                  favoriteId: 'medical_records',
                  subtitle: 'Access your health reports',
                  icon: Icons.folder_copy_rounded,
                  color: AppColors.servicePurple,
                  background: AppColors.servicePurpleBackground,
                  onTap: () => openPage(
                    context,
                    const MedicalRecordsScreen(),
                  ),
                ),
                ServiceCard(
                  title: 'AI Assistant',
                  favoriteId: 'ai_assistant',
                  subtitle: 'Ask health-related questions',
                  icon: Icons.smart_toy_rounded,
                  color: AppColors.teal,
                  background: AppColors.serviceAquaBackground,
                  onTap: () => openPage(
                    context,
                    const AiAssistantScreen(),
                  ),
                ),
                ServiceCard(
                  title: 'Prescription Scanner',
                  favoriteId: 'prescription_scanner',
                  subtitle: 'Scan prescriptions with AI',
                  icon: Icons.document_scanner_rounded,
                  color: AppColors.serviceTeal,
                  background: AppColors.serviceTealBackground,
                  onTap: () => openPage(
                    context,
                    const ScanPrescriptionScreen(),
                  ),
                ),
                ServiceCard(
                  title: 'Medicine Reminder',
                  favoriteId: 'medicine_reminder',
                  subtitle: 'Keep track of your medicines',
                  icon: Icons.medication_rounded,
                  color: AppColors.serviceBlue,
                  background: AppColors.serviceBlueBackground,
                  onTap: () => openPage(
                    context,
                    const MedicineReminderScreen(),
                  ),
                ),
              ],
            ),

            // ==========================================
            // QUICK ACCESS
            // ==========================================

            const SizedBox(height: 27),

            Row(
              children: [
                Container(
                  height: 24,
                  width: 4,
                  decoration: BoxDecoration(
                    color: AppColors.teal,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(width: 9),
                const Text(
                  'Quick Access',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),

            const Text(
              'Your frequently used healthcare options.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.bodyText,
              ),
            ),

            const SizedBox(height: 15),

            _DashboardWideTile(
              icon: Icons.event_available_rounded,
              title: 'My Appointments',
              subtitle: 'View your booked doctor appointments',
              onTap: () => openPage(
                context,
                const MyAppointmentsScreen(),
              ),
            ),

            const SizedBox(height: 12),

            _DashboardWideTile(
              icon: Icons.local_pharmacy_rounded,
              title: 'Medicine Store',
              subtitle: 'Explore medicines and product details',
              onTap: () => openPage(
                context,
                MedicineStoreScreen(),
              ),
            ),

            // ==========================================
            // MY FAVORITES
            // ==========================================

            const SizedBox(height: 27),

            const _SectionHeading(
              title: 'My Favorites',
              subtitle: 'Your saved healthcare services.',
            ),

            const SizedBox(height: 15),

            _FavoritesSection(
              onOpen: (serviceId) {
                switch (serviceId) {
                  case 'symptom_checker':
                    openPage(context, const SymptomScreen());
                    break;
                  case 'find_doctor':
                    openPage(context, const DoctorFinderScreen());
                    break;
                  case 'medical_records':
                    openPage(context, const MedicalRecordsScreen());
                    break;
                  case 'ai_assistant':
                    openPage(context, const AiAssistantScreen());
                    break;
                  case 'prescription_scanner':
                    openPage(context, const ScanPrescriptionScreen());
                    break;
                  case 'medicine_reminder':
                    openPage(context, const MedicineReminderScreen());
                    break;
                }
              },
            ),

            // ==========================================
            // HEALTH OVERVIEW
            // ==========================================

            const SizedBox(height: 25),

            const _SectionHeading(
              title: 'Health Overview',
              subtitle: 'A summary of your health activity.',
            ),

            const SizedBox(height: 15),

            const _HealthOverviewCard(),

            // ==========================================
            // DAILY HEALTH TIP
            // ==========================================

            const SizedBox(height: 18),

            const _DailyHealthTipCard(),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// DASHBOARD WIDE TILE
// =====================================================

class _DashboardWideTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashboardWideTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.medicineGradientStart,
                AppColors.medicineGradientEnd,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.medicineBorder),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  color: AppColors.serviceGreen,
                  size: 28,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.bodyText,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: AppColors.serviceGreen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// REUSABLE DASHBOARD SECTION HEADING
// =====================================================

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeading({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 24,
              width: 4,
              decoration: BoxDecoration(
                color: AppColors.teal,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: 9),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.bodyText,
          ),
        ),
      ],
    );
  }
}

// =====================================================
// MY FAVORITES SECTION
// =====================================================

class _FavoritesSection extends StatelessWidget {
  final ValueChanged<String> onOpen;

  const _FavoritesSection({required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const _EmptyFavoritesCard();
    }

    final favoritesStream = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .orderBy('createdAt', descending: true)
        .snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: favoritesStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _FavoritesMessage(
            icon: Icons.cloud_off_rounded,
            message: 'Favorites could not be loaded. Please try again.',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 22),
            child: Center(
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.teal,
                ),
              ),
            ),
          );
        }

        final favorites = snapshot.data?.docs ?? [];

        if (favorites.isEmpty) {
          return const _EmptyFavoritesCard();
        }

        return Column(
          children: favorites.map((document) {
            final data = document.data();
            final serviceId = data['serviceId']?.toString() ?? document.id;
            final title = data['title']?.toString() ?? 'Saved service';
            final subtitle = data['subtitle']?.toString() ?? '';
            final iconCode = data['iconCodePoint'] as int? ??
                Icons.favorite_rounded.codePoint;
            final colorValue = data['colorValue'] as int? ??
                AppColors.teal.toARGB32();
            final color = Color(colorValue);

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                child: InkWell(
                  onTap: () => onOpen(serviceId),
                  borderRadius: BorderRadius.circular(17),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        color: color.withValues(alpha: 0.18),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.navy.withValues(alpha: 0.035),
                          blurRadius: 9,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 45,
                          width: 45,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7F5F4),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            IconData(
                              iconCode,
                              fontFamily: 'MaterialIcons',
                            ),
                            color: color,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.navy,
                                ),
                              ),
                              if (subtitle.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  subtitle,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.bodyText,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: AppColors.teal,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _EmptyFavoritesCard extends StatelessWidget {
  const _EmptyFavoritesCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 19),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.teal.withValues(alpha: 0.16),
        ),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.favorite_border_rounded,
            color: AppColors.teal,
            size: 27,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No favorites yet',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Tap the heart on any service card to save it here.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: AppColors.bodyText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoritesMessage extends StatelessWidget {
  final IconData icon;
  final String message;

  const _FavoritesMessage({
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.navBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.teal),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.bodyText,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// HEALTH OVERVIEW CARD
// =====================================================

class _HealthOverviewCard extends StatelessWidget {
  const _HealthOverviewCard();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return _buildCard(
        appointments: 0,
        records: 0,
        symptomChecks: 0,
      );
    }

    final firestore = FirebaseFirestore.instance;

    final appointmentsStream = firestore
        .collection('appointments')
        .where('patientId', isEqualTo: user.uid)
        .snapshots();

    final recordsStream = firestore
        .collection('medical_records')
        .where('patientId', isEqualTo: user.uid)
        .snapshots();

    final symptomChecksStream = firestore
        .collection('users')
        .doc(user.uid)
        .collection('prediction_history')
        .snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: appointmentsStream,
      builder: (context, appointmentSnapshot) {
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: recordsStream,
          builder: (context, recordsSnapshot) {
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: symptomChecksStream,
              builder: (context, symptomSnapshot) {
                return _buildCard(
                  appointments:
                  appointmentSnapshot.data?.docs.length ?? 0,
                  records: recordsSnapshot.data?.docs.length ?? 0,
                  symptomChecks:
                  symptomSnapshot.data?.docs.length ?? 0,
                  isLoading:
                  appointmentSnapshot.connectionState ==
                      ConnectionState.waiting ||
                      recordsSnapshot.connectionState ==
                          ConnectionState.waiting ||
                      symptomSnapshot.connectionState ==
                          ConnectionState.waiting,
                  hasError: appointmentSnapshot.hasError ||
                      recordsSnapshot.hasError ||
                      symptomSnapshot.hasError,
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildCard({
    required int appointments,
    required int records,
    required int symptomChecks,
    bool isLoading = false,
    bool hasError = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.heroGradientStart,
            AppColors.teal,
            Color(0xFF159EAA),
            AppColors.heroGradientEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.overviewBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.09),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Your health activity',
                  style: TextStyle(
                    color: AppColors.overviewTitle,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (isLoading)
                const SizedBox(
                  height: 17,
                  width: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              else if (hasError)
                const Icon(
                  Icons.cloud_off_rounded,
                  color: AppColors.overviewWarning,
                  size: 19,
                )
              else
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.overviewSuccess,
                  size: 19,
                ),
            ],
          ),

          const SizedBox(height: 17),

          Row(
            children: [
              Expanded(
                child: _OverviewCountItem(
                  icon: Icons.calendar_month_rounded,
                  label: 'Appointments',
                  count: appointments,
                  background: AppColors.serviceBlueBackground,
                  iconColor: AppColors.serviceBlue,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _OverviewCountItem(
                  icon: Icons.folder_rounded,
                  label: 'Medical Records',
                  count: records,
                  background: AppColors.servicePurpleBackground,
                  iconColor: AppColors.servicePurple,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _OverviewCountItem(
                  icon: Icons.medical_services_rounded,
                  label: 'Symptom Checks',
                  count: symptomChecks,
                  background: AppColors.serviceBlueBackground,
                  iconColor: AppColors.serviceBlue,
                ),
              ),
            ],
          ),

          if (hasError) ...[
            const SizedBox(height: 10),
            const Text(
              'Some counts could not be loaded. Check your connection.',
              style: TextStyle(
                color: AppColors.overviewWarning,
                fontSize: 10,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// =====================================================
// OVERVIEW COUNT ITEM
// =====================================================

class _OverviewCountItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color background;
  final Color iconColor;

  const _OverviewCountItem({
    required this.icon,
    required this.label,
    required this.count,
    required this.background,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 105),
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 21),
          const SizedBox(height: 7),
          Text(
            '$count',
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.bodyText,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// DAILY HEALTH TIP CARD
// =====================================================

class _DailyHealthTipCard extends StatelessWidget {
  const _DailyHealthTipCard();

  static const List<Map<String, String>> dailyTips = [
    {
      'title': 'Stay Hydrated',
      'tip': 'Drink enough water throughout the day to keep your body hydrated.',
    },
    {
      'title': 'Eat Healthy',
      'tip': 'Include fresh fruits and vegetables in your daily meals.',
    },
    {
      'title': 'Stay Active',
      'tip': 'Take a short walk and include regular physical activity in your routine.',
    },
    {
      'title': 'Get Enough Sleep',
      'tip': 'Maintain a regular sleep schedule and give your body enough rest.',
    },
    {
      'title': 'Wash Your Hands',
      'tip': 'Wash your hands regularly to help prevent the spread of germs.',
    },
    {
      'title': 'Take Screen Breaks',
      'tip': 'Give your eyes regular breaks when using phones or computers.',
    },
    {
      'title': 'Eat Balanced Meals',
      'tip': 'Choose a variety of nutritious foods for a balanced diet.',
    },
    {
      'title': 'Manage Stress',
      'tip': 'Take time to relax, breathe deeply, and enjoy activities you like.',
    },
    {
      'title': 'Maintain Good Hygiene',
      'tip': 'Follow daily personal hygiene habits to support your wellbeing.',
    },
    {
      'title': 'Limit Sugary Drinks',
      'tip': 'Choose water more often instead of sugary beverages.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final dayNumber = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(
      DateTime(now.year, 1, 1),
    ).inDays;

    final todayTip = dailyTips[dayNumber % dailyTips.length];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.medicineGradientStart,
            AppColors.tipGradientMiddle,
            AppColors.medicineGradientEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.tipBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.tipSunStart,
                  AppColors.tipSunEnd,
                ],
              ),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.wb_sunny_rounded,
              color: AppColors.tipSunIcon,
              size: 30,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Daily Tip',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.serviceTealBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'TODAY',
                        style: TextStyle(
                          color: AppColors.serviceTeal,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  todayTip['title']!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.teal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  todayTip['tip']!,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: AppColors.bodyText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// DECORATIVE CIRCLE
// =====================================================

class _CircleDecoration extends StatelessWidget {
  final double size;
  final Color color;

  const _CircleDecoration({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

// =====================================================
// DOCTOR ROBOT - UNCHANGED
// =====================================================

class DoctorRobot extends StatelessWidget {
  const DoctorRobot({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 165,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 125,
            width: 112,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(32),
            ),
          ),
          Positioned(
            bottom: 5,
            child: Container(
              height: 75,
              width: 76,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Colors.white,
                    AppColors.aqua,
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: AppColors.heroRobotBorder,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.13),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.medical_services_rounded,
                  color: AppColors.teal,
                  size: 32,
                ),
              ),
            ),
          ),
          Positioned(
            top: 14,
            child: Container(
              height: 65,
              width: 92,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF173D59),
                    AppColors.navy,
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFF83DCD9),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.20),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.circle,
                    color: AppColors.heroRobotHighlight,
                    size: 14,
                  ),
                  SizedBox(width: 13),
                  Icon(
                    Icons.circle,
                    color: AppColors.heroRobotHighlight,
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            child: Container(
              height: 15,
              width: 3,
              color: const Color(0xFFB9FFF5),
            ),
          ),
          Positioned(
            top: -3,
            child: Container(
              height: 9,
              width: 9,
              decoration: const BoxDecoration(
                color: Color(0xFFB9FFF5),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 27,
            child: Container(
              height: 32,
              width: 32,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: Color(0xFF0A9C91),
                size: 19,
              ),
            ),
          ),
          const Positioned(
            top: 17,
            right: 0,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.heroRobotDecoration,
              size: 19,
            ),
          ),
          const Positioned(
            left: 0,
            bottom: 48,
            child: Icon(
              Icons.star_rounded,
              color: AppColors.heroRobotDecoration,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// PROFESSIONAL SERVICE CARD
// =====================================================


class ServiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;
  final String favoriteId;

  const ServiceCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
    required this.favoriteId,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return _buildCard(context, false, null);
    }

    final favoriteRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(favoriteId);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: favoriteRef.snapshots(),
      builder: (context, snapshot) {
        return _buildCard(
          context,
          snapshot.data?.exists ?? false,
          favoriteRef,
        );
      },
    );
  }

  Widget _buildCard(
      BuildContext context,
      bool isFavorite,
      DocumentReference<Map<String, dynamic>>? favoriteRef,
      ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                background,
                Color.lerp(background, Colors.white, 0.22)!,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: color.withValues(alpha: 0.16),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.10),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: 49,
                      width: 49,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        icon,
                        color: color,
                        size: 27,
                      ),
                    ),
                    Material(
                      color: Colors.white.withValues(alpha: 0.75),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: favoriteRef == null
                            ? null
                            : () async {
                          try {
                            if (isFavorite) {
                              await favoriteRef.delete();
                            } else {
                              await favoriteRef.set({
                                'serviceId': favoriteId,
                                'title': title,
                                'subtitle': subtitle,
                                'iconCodePoint': icon.codePoint,
                                'colorValue': color.toARGB32(),
                                'backgroundValue': background.toARGB32(),
                                'createdAt': FieldValue.serverTimestamp(),
                              });
                            }
                          } catch (error) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Could not update favorites: $error',
                                ),
                              ),
                            );
                          }
                        },
                        child: SizedBox(
                          height: 34,
                          width: 34,
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFavorite ? Colors.redAccent : color,
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        height: 1.35,
                        color: AppColors.bodyText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// ALL SERVICES TILE
// =====================================================

class _AllServiceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _AllServiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 3,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
        ),
        tileColor: AppColors.dashboardBackground,
        leading: Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.bodyText,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 14,
          color: color,
        ),
      ),
    );
  }
}
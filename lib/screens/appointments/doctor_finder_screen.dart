
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:diagnova_ai/constants/app_colors.dart';
import 'package:diagnova_ai/widgets/custom_text_field.dart';
import 'package:diagnova_ai/screens/appointments/appointment_booking_screen.dart';

class DoctorFinderScreen extends StatefulWidget {
  const DoctorFinderScreen({super.key});

  @override
  State<DoctorFinderScreen> createState() => _DoctorFinderScreenState();
}

class _DoctorFinderScreenState extends State<DoctorFinderScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedSpecialty = 'All';

  late Stream<QuerySnapshot<Map<String, dynamic>>> doctorsStream;

  final List<String> specialties = [
    'All',
    'General Physician',
    'Cardiologist',
    'Dermatologist',
    'Neurologist',
  ];

  @override
  void initState() {
    super.initState();
    _initializeDoctorsStream();
  }

  void _initializeDoctorsStream() {
    doctorsStream = FirebaseFirestore.instance
        .collection('doctors')
        .snapshots();
  }

  void _refreshDoctors() {
    setState(() {
      _initializeDoctorsStream();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> filterDoctors(
      List<Map<String, dynamic>> doctors,
      ) {
    final search = searchController.text.toLowerCase().trim();

    return doctors.where((doctor) {
      final name = (doctor['name'] ?? '').toString().toLowerCase();

      final specialty =
      (doctor['specialty'] ?? '').toString().toLowerCase();

      final matchesSearch =
          name.contains(search) || specialty.contains(search);

      final matchesSpecialty = selectedSpecialty == 'All' ||
          doctor['specialty'] == selectedSpecialty;

      return matchesSearch && matchesSpecialty;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 300,
            right: -100,
            child: _backgroundCircle(210, AppColors.aqua),
          ),
          Positioned(
            bottom: 50,
            left: -110,
            child: _backgroundCircle(220, AppColors.blueSoft),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 20),
                _buildSpecialtyHeading(),
                const SizedBox(height: 11),
                _buildSpecialties(),
                const SizedBox(height: 12),
                Expanded(
                  child: StreamBuilder<
                      QuerySnapshot<Map<String, dynamic>>>(
                    stream: doctorsStream,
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
                        return _buildError();
                      }

                      final documents = snapshot.data?.docs ?? [];

                      final doctors = documents.map((document) {
                        return <String, dynamic>{
                          ...document.data(),
                          'id': document.id,
                        };
                      }).toList();

                      final filteredDoctors = filterDoctors(doctors);

                      if (doctors.isEmpty) {
                        return _buildEmptyDatabase();
                      }

                      if (filteredDoctors.isEmpty) {
                        return _buildNoResults();
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 25),
                        itemCount: filteredDoctors.length,
                        itemBuilder: (context, index) {
                          final doctor = filteredDoctors[index];

                          return DoctorCard(
                            doctor: doctor,
                            onBook: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      AppointmentBookingScreen(
                                        doctor: doctor,
                                      ),
                                ),
                              );
                            },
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
      height: size,
      width: size,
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
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 23),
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
                  Icons.medical_services_rounded,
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
          const SizedBox(height: 24),
          const Text(
            'Find the Right Doctor',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Connect with trusted healthcare specialists',
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.9),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 19),

          // Reusable Search Field
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: CustomTextField(
              controller: searchController,
              label: 'Search',
              hint: 'Doctor or specialty',
              prefixIcon: Icons.search_rounded,
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 11,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.aqua,
                  AppColors.gradientMint,
                ],
              ),
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.favorite_rounded,
                  color: AppColors.teal,
                  size: 19,
                ),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Your health deserves the best care',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 11,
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

  // SPECIALTY HEADING
  Widget _buildSpecialtyHeading() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Icon(
            Icons.category_rounded,
            color: AppColors.teal,
            size: 20,
          ),
          SizedBox(width: 9),
          Text(
            'Medical Specialties',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // SPECIALTY FILTERS
  Widget _buildSpecialties() {
    return SizedBox(
      height: 43,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: specialties.length,
        itemBuilder: (context, index) {
          final specialty = specialties[index];
          final isSelected = selectedSpecialty == specialty;

          return Padding(
            padding: const EdgeInsets.only(right: 9),
            child: ChoiceChip(
              label: Text(specialty),
              selected: isSelected,
              selectedColor: AppColors.teal,
              backgroundColor: AppColors.white,
              showCheckmark: false,
              side: BorderSide(
                color: isSelected ? AppColors.teal : AppColors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
              labelStyle: TextStyle(
                color: isSelected ? AppColors.white : AppColors.navy,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (selected) {
                setState(() {
                  selectedSpecialty = specialty;
                });
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildNoResults() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            color: AppColors.teal,
            size: 55,
          ),
          SizedBox(height: 12),
          Text(
            'No doctors found.',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // FIRESTORE ERROR
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.redAccent,
              size: 45,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load doctors.',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please check your internet connection and Firestore permissions.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.labelMuted,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _refreshDoctors,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  // EMPTY DATABASE
  Widget _buildEmptyDatabase() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medical_services_outlined,
              size: 60,
              color: AppColors.teal,
            ),
            SizedBox(height: 16),
            Text(
              'No doctors added yet.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Add doctor documents in your Firestore doctors collection.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.labelMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// DOCTOR CARD

class DoctorCard extends StatelessWidget {
  final Map<String, dynamic> doctor;
  final VoidCallback onBook;

  const DoctorCard({
    super.key,
    required this.doctor,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = (doctor['image'] ?? '').toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.07),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.teal,
                      AppColors.mint,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                    imageUrl,
                    width: 85,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _doctorPlaceholder();
                    },
                  )
                      : _doctorPlaceholder(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (doctor['name'] ?? 'Doctor').toString(),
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
                      (doctor['specialty'] ?? '').toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.teal,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.work_outline_rounded,
                          color: AppColors.mint,
                          size: 15,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            (doctor['experience'] ?? '').toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.detailMuted,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: AppColors.ratingStar,
                          size: 19,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          (doctor['rating'] ?? 'New').toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.navy,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 1,
            color: AppColors.border,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Consultation Fee',
                      style: TextStyle(
                        color: AppColors.detailMuted,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rs. ${doctor['fee'] ?? '0'}',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ElevatedButton.icon(
                  onPressed: onBook,
                  icon: const Icon(
                    Icons.calendar_month_rounded,
                    size: 17,
                  ),
                  label: const Text(
                    'Book Appointment',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    foregroundColor: AppColors.white,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _doctorPlaceholder() {
    return Container(
      width: 85,
      height: 100,
      color: AppColors.aqua,
      child: const Icon(
        Icons.person_rounded,
        size: 45,
        color: AppColors.teal,
      ),
    );
  }
}

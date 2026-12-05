
import 'package:flutter/material.dart';
import 'package:diagnova_ai/constants/app_colors.dart';
import 'package:diagnova_ai/screens/prescription/scan_prescription_screen.dart';

class MedicineStoreScreen extends StatefulWidget {
  const MedicineStoreScreen({super.key});

  @override
  State<MedicineStoreScreen> createState() => _MedicineStoreScreenState();
}

class _MedicineStoreScreenState extends State<MedicineStoreScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedCategory = 'All';

  final List<String> categories = const [
    'All',
    'Pain Relief',
    'Vitamins',
    'First Aid',
    'Healthcare',
  ];

  final List<MedicineItem> medicines = const [
    MedicineItem(
      name: 'Paracetamol',
      generic: 'Paracetamol',
      category: 'Pain Relief',
      form: 'Tablet',
      strength: '500 mg',
      manufacturer: 'Generic',
      description:
      'A commonly available over-the-counter medicine used for temporary relief of pain and fever. Follow the product label and consult a pharmacist when needed.',
      image: 'assets/images/medicines/paracetamol.png',
      icon: Icons.medication_rounded,
      color: Color(0xFF087E8B),
    ),
    MedicineItem(
      name: 'ORS Sachet',
      generic: 'Oral Rehydration Salts',
      category: 'Healthcare',
      form: 'Powder',
      strength: 'As labelled',
      manufacturer: 'Generic',
      description:
      'An oral rehydration product used to help replace fluids and electrolytes. Prepare exactly as instructed on the packet.',
      image: 'assets/images/medicines/ors.png',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF278BBA),
    ),
    MedicineItem(
      name: 'Vitamin C',
      generic: 'Ascorbic Acid',
      category: 'Vitamins',
      form: 'Tablet',
      strength: '500 mg',
      manufacturer: 'Generic',
      description:
      'A vitamin supplement containing vitamin C. Check the product label and ask a healthcare professional if you are unsure whether it is suitable.',
      image: 'assets/images/medicines/vitamin_c.png',
      icon: Icons.local_pharmacy_rounded,
      color: Color(0xFFE6A23C),
    ),
    MedicineItem(
      name: 'Multivitamin',
      generic: 'Multivitamin Supplement',
      category: 'Vitamins',
      form: 'Tablet',
      strength: 'As labelled',
      manufacturer: 'Generic',
      description:
      'A supplement containing a combination of vitamins. Ingredients and amounts can vary by brand.',
      image: 'assets/images/medicines/multivitamin.png',
      icon: Icons.health_and_safety_rounded,
      color: Color(0xFF36A879),
    ),
    MedicineItem(
      name: 'Antiseptic Solution',
      generic: 'Antiseptic',
      category: 'First Aid',
      form: 'Liquid',
      strength: 'As labelled',
      manufacturer: 'Generic',
      description:
      'An antiseptic product for appropriate first-aid use. Follow its label instructions and avoid use where the product is not intended.',
      image: 'assets/images/medicines/antiseptic.png',
      icon: Icons.sanitizer_rounded,
      color: Color(0xFF8B75C8),
    ),
    MedicineItem(
      name: 'Adhesive Bandages',
      generic: 'Wound Dressing',
      category: 'First Aid',
      form: 'Bandage',
      strength: 'Pack',
      manufacturer: 'Generic',
      description:
      'Adhesive bandages designed to cover minor cuts and scratches. Keep the affected area clean and seek medical help for serious wounds.',
      image: 'assets/images/medicines/bandages.png',
      icon: Icons.healing_rounded,
      color: Color(0xFFDB8B72),
    ),
    MedicineItem(
      name: 'Digital Thermometer',
      generic: 'Digital Thermometer',
      category: 'Healthcare',
      form: 'Device',
      strength: 'Reusable',
      manufacturer: 'Generic',
      description:
      'A digital device used to measure body temperature. Follow the device instructions for accurate readings.',
      image: 'assets/images/medicines/thermometer.png',
      icon: Icons.thermostat_rounded,
      color: Color(0xFF278BBA),
    ),
    MedicineItem(
      name: 'Saline Nasal Spray',
      generic: 'Sodium Chloride Solution',
      category: 'Healthcare',
      form: 'Nasal Spray',
      strength: 'As labelled',
      manufacturer: 'Generic',
      description:
      'A saline-based nasal product. Check the label for ingredients, intended use and age suitability.',
      image: 'assets/images/medicines/saline_spray.png',
      icon: Icons.spa_rounded,
      color: Color(0xFF36A879),
    ),
  ];

  List<MedicineItem> get filteredMedicines {
    final query = searchController.text.trim().toLowerCase();

    return medicines.where((medicine) {
      final matchesCategory = selectedCategory == 'All' ||
          medicine.category == selectedCategory;

      final matchesSearch = query.isEmpty ||
          medicine.name.toLowerCase().contains(query) ||
          medicine.generic.toLowerCase().contains(query) ||
          medicine.category.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void showMedicineDetails(MedicineItem medicine) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return MedicineDetailsSheet(medicine: medicine);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedMedicines = filteredMedicines;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 15, 18, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 22),
                    _buildStoreBanner(),
                    const SizedBox(height: 22),
                    _buildSearchField(),
                    const SizedBox(height: 21),
                    _buildSectionHeading(),
                    const SizedBox(height: 12),
                    _buildCategories(),
                    const SizedBox(height: 19),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Available Products',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        Text(
                          '${displayedMedicines.length} items',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                  ],
                ),
              ),
            ),
            if (displayedMedicines.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 25),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final medicine = displayedMedicines[index];

                      return MedicineProductCard(
                        medicine: medicine,
                        onTap: () => showMedicineDetails(medicine),
                      );
                    },
                    childCount: displayedMedicines.length,
                  ),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 13,
                    mainAxisSpacing: 13,
                    mainAxisExtent: 235,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          height: 45,
          width: 45,
          decoration: BoxDecoration(
            color: AppColors.aqua,
            borderRadius: BorderRadius.circular(14),
          ),
          child: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 19,
              color: AppColors.navy,
            ),
          ),
        ),
        const SizedBox(width: 13),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Medicine Store',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Explore healthcare products',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.local_pharmacy_rounded,
            color: AppColors.teal,
            size: 23,
          ),
        ),
      ],
    );
  }

  Widget _buildStoreBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.navy,
            AppColors.teal,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.20),
            blurRadius: 17,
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'HEALTHCARE COLLECTION',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  'Your Health,\nOur Priority',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 13),

                SizedBox(
                  height: 38,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ScanPrescriptionScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.document_scanner_rounded,
                      size: 17,
                    ),
                    label: const Text(
                      'Scan Prescription',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.teal,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Explore everyday healthcare essentials.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 105,
            width: 100,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.medication_liquid_rounded,
              color: Colors.white,
              size: 65,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: searchController,
      onChanged: (_) => setState(() {}),
      style: const TextStyle(
        color: AppColors.navy,
        fontSize: 13,
      ),
      decoration: InputDecoration(
        hintText: 'Search medicine or healthcare product...',
        hintStyle: const TextStyle(
          color: AppColors.textHint,
          fontSize: 11,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.teal,
        ),
        suffixIcon: searchController.text.isNotEmpty
            ? IconButton(
          onPressed: () {
            searchController.clear();
            setState(() {});
          },
          icon: const Icon(
            Icons.close_rounded,
            color: AppColors.textSecondary,
          ),
        )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.teal,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeading() {
    return const Text(
      'Browse Categories',
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: AppColors.navy,
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 39,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = category;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.teal : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected ? AppColors.teal : AppColors.border,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.bodyText,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 75,
              width: 75,
              decoration: const BoxDecoration(
                color: AppColors.aqua,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 37,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'No products found',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try another search or select a different category.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// MEDICINE MODEL
// =====================================================

class MedicineItem {
  final String name;
  final String generic;
  final String category;
  final String form;
  final String strength;
  final String manufacturer;
  final String description;
  final String image;
  final IconData icon;
  final Color color;

  const MedicineItem({
    required this.name,
    required this.generic,
    required this.category,
    required this.form,
    required this.strength,
    required this.manufacturer,
    required this.description,
    required this.image,
    required this.icon,
    required this.color,
  });
}

// =====================================================
// PRODUCT CARD
// =====================================================

class MedicineProductCard extends StatelessWidget {
  final MedicineItem medicine;
  final VoidCallback onTap;

  const MedicineProductCard({
    super.key,
    required this.medicine,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.035),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: medicine.color.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          medicine.image,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) {
                            return Center(
                              child: Icon(
                                medicine.icon,
                                size: 54,
                                color: medicine.color,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned(
                      top: 7,
                      left: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          medicine.category,
                          style: const TextStyle(
                            color: AppColors.bodyText,
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                medicine.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${medicine.form} • ${medicine.strength}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'View details',
                      style: TextStyle(
                        color: AppColors.teal,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: medicine.color,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// MEDICINE DETAILS BOTTOM SHEET
// =====================================================

class MedicineDetailsSheet extends StatelessWidget {
  final MedicineItem medicine;

  const MedicineDetailsSheet({
    super.key,
    required this.medicine,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.82,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(27),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 13, 20, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 5,
                width: 43,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Product Details',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.bodyText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              height: 175,
              width: double.infinity,
              decoration: BoxDecoration(
                color: medicine.color.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(20),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  medicine.image,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return Icon(
                      medicine.icon,
                      size: 78,
                      color: medicine.color,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              medicine.name,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              medicine.generic,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 17),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _DetailChip(
                  label: medicine.category,
                  icon: Icons.category_rounded,
                ),
                _DetailChip(
                  label: medicine.form,
                  icon: Icons.medication_rounded,
                ),
                _DetailChip(
                  label: medicine.strength,
                  icon: Icons.info_outline_rounded,
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Product Information',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              medicine.description,
              style: const TextStyle(
                fontSize: 12,
                height: 1.6,
                color: AppColors.bodyText,
              ),
            ),
            const SizedBox(height: 16),
            _DetailRow(
              label: 'Manufacturer',
              value: medicine.manufacturer,
            ),
            _DetailRow(
              label: 'Product form',
              value: medicine.form,
            ),
            _DetailRow(
              label: 'Strength',
              value: medicine.strength,
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.aqua,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.teal,
                    size: 20,
                  ),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'This catalog is for general information only. '
                          'Always read the product label and consult a '
                          'qualified pharmacist or doctor before using medicine.',
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.5,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _DetailChip({
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.aqua,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.teal),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

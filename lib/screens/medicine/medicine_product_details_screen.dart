
import 'package:flutter/material.dart';
import 'package:diagnova_ai/constants/app_colors.dart';

class MedicineItem {
  final String name;
  final String brand;
  final String generic;
  final String category;
  final String form;
  final String strength;
  final String manufacturer;
  final String description;
  final String image;
  final IconData icon;
  final Color color;
  final int price;

  const MedicineItem({
    required this.name,
    required this.brand,
    required this.generic,
    required this.category,
    required this.form,
    required this.strength,
    required this.manufacturer,
    required this.description,
    required this.image,
    required this.icon,
    required this.color,
    required this.price,
  });
}

class MedicineProductDetailScreen extends StatelessWidget {
  final MedicineItem medicine;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  const MedicineProductDetailScreen({
    super.key,
    required this.medicine,
    required this.onAddToCart,
    required this.onBuyNow,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.navy,
        elevation: 0,
        title: const Text(
          'Product Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 245,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: medicine.color.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset(
                    medicine.image,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) {
                      return Center(
                        child: Icon(
                          medicine.icon,
                          color: medicine.color,
                          size: 95,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                medicine.name,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                medicine.generic,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 13),

              Text(
                'Rs. ${medicine.price}',
                style: const TextStyle(
                  color: AppColors.teal,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 17),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoChip(
                    icon: Icons.category_rounded,
                    label: medicine.category,
                  ),
                  _InfoChip(
                    icon: Icons.medication_rounded,
                    label: medicine.form,
                  ),
                  _InfoChip(
                    icon: Icons.info_outline_rounded,
                    label: medicine.strength,
                  ),
                ],
              ),

              const SizedBox(height: 22),
              const Text(
                'Product Information',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                medicine.description,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color: AppColors.bodyText,
                ),
              ),
              const SizedBox(height: 18),

              _InfoRow(label: 'Brand', value: medicine.brand),
              _InfoRow(
                label: 'Manufacturer',
                value: medicine.manufacturer,
              ),
              _InfoRow(label: 'Product form', value: medicine.form),
              _InfoRow(label: 'Strength', value: medicine.strength),

              const SizedBox(height: 17),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppColors.aqua,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.teal,
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Demo product information and prices. '
                            'Check the original packaging and consult '
                            'a qualified pharmacist or doctor before '
                            'using any medicine.',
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

              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 51,
                      child: OutlinedButton.icon(
                        onPressed: onAddToCart,
                        icon: const Icon(
                          Icons.add_shopping_cart_rounded,
                          size: 18,
                        ),
                        label: const Text(
                          'Add to Cart',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.teal,
                          side: const BorderSide(
                            color: AppColors.teal,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: SizedBox(
                      height: 51,
                      child: ElevatedButton.icon(
                        onPressed: onBuyNow,
                        icon: const Icon(
                          Icons.shopping_bag_rounded,
                          size: 18,
                        ),
                        label: const Text(
                          'Buy Now',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.teal,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                      ),
                    ),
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: AppColors.aqua,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.teal),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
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
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

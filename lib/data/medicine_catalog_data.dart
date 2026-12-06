
import 'package:flutter/material.dart';

// ==========================================
// MEDICINE MODEL
// ==========================================

class MedicineItem {
  final String id;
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
    required this.id,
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

// ==========================================
// MEDICINE CATALOG
// Sample catalog data - prices are illustrative
// ==========================================

const List<MedicineItem> medicineCatalog = [

  MedicineItem(
    id: 'MED001',
    name: 'Panadol',
    brand: 'Panadol',
    generic: 'Paracetamol',
    category: 'Pain Relief',
    form: 'Tablet',
    strength: '500 mg',
    manufacturer: 'GSK',
    price: 120,
    description: 'Paracetamol medicine. Check the original packaging and consult a pharmacist before use.',
    image: 'assets/images/medicines/panadol.png',
    icon: Icons.medication_rounded,
    color: Color(0xFF087E8B),
  ),

  MedicineItem(
    id: 'MED002',
    name: 'ORS Sachet',
    brand: 'ORS',
    generic: 'Oral Rehydration Salts',
    category: 'Healthcare',
    form: 'Powder',
    strength: 'As labelled',
    manufacturer: 'Generic',
    price: 80,
    description: 'Oral rehydration salts. Prepare according to packet instructions.',
    image: 'assets/images/medicines/ors.png',
    icon: Icons.water_drop_rounded,
    color: Color(0xFF278BBA),
  ),

  MedicineItem(
    id: 'MED003',
    name: 'Vitamin C',
    brand: 'Vitamin C',
    generic: 'Ascorbic Acid',
    category: 'Vitamins',
    form: 'Tablet',
    strength: '500 mg',
    manufacturer: 'Generic',
    price: 250,
    description: 'Vitamin C supplement. Check ingredients and product label.',
    image: 'assets/images/medicines/vitamin_c.png',
    icon: Icons.local_pharmacy_rounded,
    color: Color(0xFFE6A23C),
  ),

  MedicineItem(
    id: 'MED004',
    name: 'Multivitamin',
    brand: 'Multivitamin',
    generic: 'Multivitamin Supplement',
    category: 'Vitamins',
    form: 'Tablet',
    strength: 'As labelled',
    manufacturer: 'Generic',
    price: 350,
    description: 'A supplement containing a combination of vitamins.',
    image: 'assets/images/medicines/multivitamin.png',
    icon: Icons.health_and_safety_rounded,
    color: Color(0xFF36A879),
  ),

  MedicineItem(
    id: 'MED005',
    name: 'Antiseptic Solution',
    brand: 'Antiseptic',
    generic: 'Antiseptic Solution',
    category: 'First Aid',
    form: 'Liquid',
    strength: 'As labelled',
    manufacturer: 'Generic',
    price: 180,
    description: 'Antiseptic solution for appropriate first-aid use.',
    image: 'assets/images/medicines/antiseptic.png',
    icon: Icons.sanitizer_rounded,
    color: Color(0xFF8B75C8),
  ),

  MedicineItem(
    id: 'MED006',
    name: 'Adhesive Bandages',
    brand: 'Bandages',
    generic: 'Wound Dressing',
    category: 'First Aid',
    form: 'Bandage',
    strength: 'Pack',
    manufacturer: 'Generic',
    price: 150,
    description: 'Adhesive wound dressings for minor cuts and scratches.',
    image: 'assets/images/medicines/bandages.png',
    icon: Icons.healing_rounded,
    color: Color(0xFFDB8B72),
  ),

  MedicineItem(
    id: 'MED007',
    name: 'Digital Thermometer',
    brand: 'Digital Thermometer',
    generic: 'Digital Thermometer',
    category: 'Healthcare',
    form: 'Device',
    strength: 'Reusable',
    manufacturer: 'Generic',
    price: 850,
    description: 'Digital device for measuring body temperature.',
    image: 'assets/images/medicines/thermometer.png',
    icon: Icons.thermostat_rounded,
    color: Color(0xFF278BBA),
  ),

  MedicineItem(
    id: 'MED008',
    name: 'Healthcare Drops',
    brand: 'Healthcare Drops',
    generic: 'Product details to be verified',
    category: 'Healthcare',
    form: 'Drops',
    strength: 'As labelled',
    manufacturer: 'Check packaging',
    price: 200,
    description: 'Verify product identity and ingredients from original packaging.',
    image: 'assets/images/medicines/drops.png',
    icon: Icons.medication_liquid_rounded,
    color: Color(0xFF36A879),
  ),
];

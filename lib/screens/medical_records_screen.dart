
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

const Color medicalNavy = Color(0xFF102A43);
const Color medicalTeal = Color(0xFF087E8B);
const Color medicalBackground = Color(0xFFF4FAF9);
const Color medicalMint = Color(0xFF65BFA9);
const Color medicalAqua = Color(0xFFDDF4F5);
const Color medicalLightGreen = Color(0xFFE8F7F2);
const Color medicalSoftBlue = Color(0xFFE7F0FA);

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({super.key});

  @override
  State<MedicalRecordsScreen> createState() =>
      _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState
    extends State<MedicalRecordsScreen> {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  String get userId =>
      FirebaseAuth.instance.currentUser!.uid;

  DocumentReference<Map<String, dynamic>> get userDocument =>
      _firestore.collection('users').doc(userId);

  CollectionReference<Map<String, dynamic>> get recordsCollection =>
      _firestore.collection('medical_records');

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: medicalBackground,
        body: Center(
          child: Text('Please login to view medical records.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: medicalBackground,
      floatingActionButton: FloatingActionButton.extended(
        elevation: 5,
        backgroundColor: medicalTeal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Record',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        onPressed: _addRecord,
      ),
      body: Stack(
        children: [
          Positioned(
            top: -90,
            right: -90,
            child: _backgroundCircle(
              230,
              const Color(0xFFD5F0E7),
            ),
          ),
          Positioned(
            top: 420,
            left: -110,
            child: _backgroundCircle(
              230,
              const Color(0xFFDDF3F5),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -80,
            child: _backgroundCircle(
              230,
              const Color(0xFFE2F0FA),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      18,
                      22,
                      18,
                      100,
                    ),
                    children: [
                      _buildSectionHeading(
                        'Personal Health Information',
                        'Your important health details',
                        Icons.health_and_safety_outlined,
                      ),
                      const SizedBox(height: 14),
                      _buildHealthInformation(),
                      const SizedBox(height: 27),
                      _buildRecordsHeading(),
                      const SizedBox(height: 14),
                      _buildRecordsList(),
                    ],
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
        color: color.withOpacity(0.55),
        shape: BoxShape.circle,
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF102A43), // Deep Navy
            Color(0xFF087E8B), // Teal
            Color(0xFF65BFA9), // Mint Green
          ],
          stops: [0.0, 0.58, 1.0],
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
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDF4F5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.folder_shared_outlined,
                  color: Color(0xFF087E8B),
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
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF65BFA9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.health_and_safety_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'Medical Records',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Your health information, safely organized.',
            style: TextStyle(
              color: Color(0xFFE0F5EF),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 19),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF087E8B),
                  Color(0xFF42A99D),
                ],
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Colors.white24,
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  color: Colors.white,
                  size: 19,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Keep your medical history in one place',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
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


  // SECTION HEADING

  Widget _buildSectionHeading(
      String title,
      String subtitle,
      IconData icon,
      ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFD9F2E9),
                Color(0xFFDDF2F6),
              ],
            ),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: medicalTeal,
            size: 22,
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
                  color: medicalNavy,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF829B99),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // PERSONAL HEALTH INFORMATION

  Widget _buildHealthInformation() {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: userDocument.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _errorCard(
            'Could not load health information.',
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(
                color: medicalTeal,
              ),
            ),
          );
        }

        final data = snapshot.data?.data() ?? {};

        final medicalInfo = Map<String, dynamic>.from(
          data['medicalInfo'] ?? {},
        );

        final items = [
          {
            'title': 'Blood Group',
            'icon': Icons.bloodtype_outlined,
            'value': medicalInfo['Blood Group'] ?? 'Not added',
            'color': const Color(0xFFFFE7E7),
            'iconColor': const Color(0xFFD66B73),
          },
          {
            'title': 'Allergies',
            'icon': Icons.warning_amber_rounded,
            'value': medicalInfo['Allergies'] ?? 'Not added',
            'color': const Color(0xFFFFF1D9),
            'iconColor': const Color(0xFFC18A35),
          },
          {
            'title': 'Medications',
            'icon': Icons.medication_outlined,
            'value': medicalInfo['Medications'] ?? 'Not added',
            'color': medicalAqua,
            'iconColor': medicalTeal,
          },
          {
            'title': 'Medical Conditions',
            'icon': Icons.health_and_safety_outlined,
            'value':
            medicalInfo['Medical Conditions'] ?? 'Not added',
            'color': medicalSoftBlue,
            'iconColor': const Color(0xFF5486B5),
          },
        ];

        return Column(
          children: items.map((item) {
            return _healthInfoCard(
              title: item['title'] as String,
              icon: item['icon'] as IconData,
              value: item['value'].toString(),
              cardColor: item['color'] as Color,
              iconColor: item['iconColor'] as Color,
            );
          }).toList(),
        );
      },
    );
  }

  Widget _healthInfoCard({
    required String title,
    required IconData icon,
    required String value,
    required Color cardColor,
    required Color iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: cardColor.withOpacity(0.9),
        ),
        boxShadow: [
          BoxShadow(
            color: medicalTeal.withOpacity(0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 22,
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
                    color: medicalNavy,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF829B99),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit $title',
            icon: const Icon(
              Icons.edit_outlined,
              color: medicalTeal,
              size: 21,
            ),
            onPressed: () => _editHealthInfo(title, value),
          ),
        ],
      ),
    );
  }

  // MEDICAL DOCUMENTS HEADING

  Widget _buildRecordsHeading() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: medicalLightGreen,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.folder_open_outlined,
            color: medicalTeal,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Medical Documents',
                style: TextStyle(
                  color: medicalNavy,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Your saved reports and prescriptions',
                style: TextStyle(
                  color: Color(0xFF829B99),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 9,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: medicalAqua,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Firebase',
            style: TextStyle(
              color: medicalTeal,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  // MEDICAL RECORDS LIST

  Widget _buildRecordsList() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: recordsCollection
          .where('patientId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _errorCard(
            'Could not load records. Please check your internet connection and Firestore rules.',
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(25),
            child: Center(
              child: CircularProgressIndicator(
                color: medicalTeal,
              ),
            ),
          );
        }

        final documents = snapshot.data?.docs ?? [];

        if (documents.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFDDEFEA),
              ),
            ),
            child: Column(
              children: [
                Container(
                  height: 82,
                  width: 82,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFD9F2E9),
                        Color(0xFFDDF2F6),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.folder_open_outlined,
                    size: 39,
                    color: medicalTeal,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'No Medical Records Yet',
                  style: TextStyle(
                    color: medicalNavy,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Tap Add Record to save your first medical document.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF829B99),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        }

        final sortedDocuments = [...documents];

        sortedDocuments.sort((a, b) {
          final aDate = _getDate(a.data()['recordDate']);
          final bDate = _getDate(b.data()['recordDate']);
          return bDate.compareTo(aDate);
        });

        return Column(
          children: sortedDocuments.map((document) {
            final record = document.data();

            return _recordCard(
              recordId: document.id,
              record: record,
            );
          }).toList(),
        );
      },
    );
  }

  Widget _recordCard({
    required String recordId,
    required Map<String, dynamic> record,
  }) {
    final title =
        record['title']?.toString() ?? 'Medical Record';

    final type =
        record['type']?.toString() ?? 'Other';

    final doctor =
        record['doctor']?.toString() ?? 'Not specified';

    final date = _formatDate(record['recordDate']);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFDDEFEA),
        ),
        boxShadow: [
          BoxShadow(
            color: medicalTeal.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFD9F2E9),
                  Color(0xFFDDF2F6),
                ],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              _recordIcon(type),
              color: medicalTeal,
              size: 26,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: medicalNavy,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$type • $date',
                  style: const TextStyle(
                    color: medicalTeal,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Doctor: $doctor',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF829B99),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: medicalTeal,
            ),
            onSelected: (value) {
              if (value == 'view') {
                _viewRecord(record);
              } else if (value == 'delete') {
                _deleteRecord(recordId);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'view',
                child: Row(
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      color: medicalTeal,
                      size: 19,
                    ),
                    SizedBox(width: 9),
                    Text('View Details'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                      size: 19,
                    ),
                    SizedBox(width: 9),
                    Text('Delete Record'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // EDIT HEALTH INFORMATION

  Future<void> _editHealthInfo(
      String title,
      String currentValue,
      ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return EditHealthInfoDialog(
          title: title,
          currentValue:
          currentValue == 'Not added' ? '' : currentValue,
        );
      },
    );

    if (!mounted || result == null) return;

    try {
      await userDocument.set({
        'medicalInfo': {title: result},
      }, SetOptions(merge: true));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$title updated successfully'),
          backgroundColor: medicalTeal,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not save health information: $e',
          ),
        ),
      );
    }
  }

  // ADD MEDICAL RECORD

  Future<void> _addRecord() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return const AddMedicalRecordDialog();
      },
    );

    if (!mounted || result == null) return;

    try {
      await recordsCollection.add({
        'patientId': userId,
        'title': result['title'],
        'type': result['type'],
        'doctor': result['doctor'],
        'notes': result['notes'],
        'recordDate': Timestamp.fromDate(
          result['recordDate'] as DateTime,
        ),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Medical record saved successfully'),
          backgroundColor: medicalTeal,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not add record: $e'),
        ),
      );
    }
  }

  // DELETE MEDICAL RECORD

  Future<void> _deleteRecord(String recordId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Delete Medical Record',
            style: TextStyle(
              color: medicalNavy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to delete this record?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: medicalTeal),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE36D6D),
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    try {
      await recordsCollection.doc(recordId).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Medical record deleted'),
          backgroundColor: medicalTeal,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete record: $e'),
        ),
      );
    }
  }

  // VIEW RECORD DETAILS

  void _viewRecord(Map<String, dynamic> record) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            record['title']?.toString() ?? 'Medical Record',
            style: const TextStyle(
              color: medicalNavy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _detailRow(
                  'Type',
                  record['type']?.toString() ?? 'Other',
                ),
                _detailRow(
                  'Date',
                  _formatDate(record['recordDate']),
                ),
                _detailRow(
                  'Doctor',
                  record['doctor']?.toString() ??
                      'Not specified',
                ),
                const SizedBox(height: 12),
                const Text(
                  'Notes',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: medicalNavy,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  record['notes']?.toString().trim().isNotEmpty ==
                      true
                      ? record['notes'].toString()
                      : 'No notes added.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(),
              child: const Text(
                'Close',
                style: TextStyle(color: medicalTeal),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 75,
            child: Text(
              '$title:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: medicalNavy,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _errorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF2D5D5),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.redAccent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _recordIcon(String type) {
    switch (type.toLowerCase()) {
      case 'lab report':
      case 'test report':
        return Icons.biotech_outlined;
      case 'prescription':
        return Icons.medication_outlined;
      case 'scan':
      case 'x-ray':
        return Icons.image_outlined;
      case 'discharge summary':
        return Icons.description_outlined;
      default:
        return Icons.folder_outlined;
    }
  }

  DateTime _getDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime(2000);
    }
    return DateTime(2000);
  }

  String _formatDate(dynamic value) {
    final date = _getDate(value);

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

// ------------------------------------------------------------
// EDIT HEALTH INFORMATION DIALOG
// ------------------------------------------------------------

class EditHealthInfoDialog extends StatefulWidget {
  final String title;
  final String currentValue;

  const EditHealthInfoDialog({
    super.key,
    required this.title,
    required this.currentValue,
  });

  @override
  State<EditHealthInfoDialog> createState() =>
      _EditHealthInfoDialogState();
}

class _EditHealthInfoDialogState
    extends State<EditHealthInfoDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.currentValue,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(
        'Edit ${widget.title}',
        style: const TextStyle(
          color: medicalNavy,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        decoration: InputDecoration(
          hintText: 'Enter ${widget.title.toLowerCase()}',
          filled: true,
          fillColor: medicalBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: medicalTeal,
              width: 2,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: medicalTeal),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: medicalTeal,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            Navigator.of(context).pop(
              _controller.text.trim(),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------
// ADD MEDICAL RECORD DIALOG
// ------------------------------------------------------------

class AddMedicalRecordDialog extends StatefulWidget {
  const AddMedicalRecordDialog({super.key});

  @override
  State<AddMedicalRecordDialog> createState() =>
      _AddMedicalRecordDialogState();
}

class _AddMedicalRecordDialogState
    extends State<AddMedicalRecordDialog> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _doctorController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedType = 'Lab Report';
  DateTime _selectedDate = DateTime.now();

  final List<String> _recordTypes = [
    'Lab Report',
    'Prescription',
    'Scan',
    'X-Ray',
    'Discharge Summary',
    'Other',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _doctorController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: medicalTeal,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: medicalNavy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (!mounted || selected == null) return;

    setState(() {
      _selectedDate = selected;
    });
  }

  void _saveRecord() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop({
      'title': _titleController.text.trim(),
      'type': _selectedType,
      'doctor': _doctorController.text.trim(),
      'notes': _notesController.text.trim(),
      'recordDate': _selectedDate,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      title: const Text(
        'Add Medical Record',
        style: TextStyle(
          color: medicalNavy,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: _inputDecoration('Record Title'),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 13),
                DropdownButtonFormField<String>(
                  value: _selectedType,
                  decoration: _inputDecoration('Record Type'),
                  items: _recordTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _selectedType = value;
                    });
                  },
                ),
                const SizedBox(height: 13),
                TextFormField(
                  controller: _doctorController,
                  decoration: _inputDecoration('Doctor Name'),
                ),
                const SizedBox(height: 13),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: _inputDecoration('Notes'),
                ),
                const SizedBox(height: 13),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(13),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: medicalLightGreen,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: const Color(0xFFD4EAE3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          color: medicalTeal,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Date: ${_selectedDate.day.toString().padLeft(2, '0')}/'
                                '${_selectedDate.month.toString().padLeft(2, '0')}/'
                                '${_selectedDate.year}',
                            style: const TextStyle(
                              color: medicalNavy,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: medicalTeal,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: medicalTeal),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: medicalTeal,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          onPressed: _saveRecord,
          child: const Text('Save Record'),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: medicalBackground,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFDCEAE7),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: medicalTeal,
          width: 2,
        ),
      ),
    );
  }
}

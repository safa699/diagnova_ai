
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:diagnova_ai/constants/app_colors.dart';

const int maxMedicalFileSize = 10 * 1024 * 1024;

// ============================================================
// MEDICAL RECORDS SCREEN
// ============================================================

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({super.key});

  @override
  State<MedicalRecordsScreen> createState() =>
      _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get _currentUser => FirebaseAuth.instance.currentUser;

  String get userId => _currentUser!.uid;

  DocumentReference<Map<String, dynamic>> get userDocument =>
      _firestore.collection('users').doc(userId);

  CollectionReference<Map<String, dynamic>> get recordsCollection =>
      _firestore.collection('medical_records');

  bool _isSaving = false;
  bool _isDeleting = false;

  // ==========================================================
  // LOCAL STORAGE DIRECTORY
  // ==========================================================

  Future<Directory> _getMedicalRecordsDirectory() async {
    final appDirectory = await getApplicationDocumentsDirectory();

    final recordsDirectory = Directory(
      p.join(
        appDirectory.path,
        'medical_records',
        userId,
      ),
    );

    if (!await recordsDirectory.exists()) {
      await recordsDirectory.create(recursive: true);
    }

    return recordsDirectory;
  }

  // ==========================================================
  // SAVE FILE LOCALLY
  // ==========================================================

  Future<Map<String, dynamic>> _saveFileLocally(
      PlatformFile selectedFile,
      ) async {
    final fileSize = await selectedFile.length();

    if (fileSize == null || fileSize <= 0) {
      throw Exception('Could not read selected file.');
    }

    if (fileSize > maxMedicalFileSize) {
      throw Exception('File must be smaller than 10 MB.');
    }

    final bytes = await selectedFile.readAsBytes();

    if (bytes.isEmpty) {
      throw Exception('Selected file is empty.');
    }

    if (bytes.length > maxMedicalFileSize) {
      throw Exception('File must be smaller than 10 MB.');
    }

    final directory = await _getMedicalRecordsDirectory();

    final originalName = p.basename(selectedFile.name);
    final extension = p.extension(originalName);

    final safeName = p
        .basenameWithoutExtension(originalName)
        .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');

    final uniqueName =
        '${DateTime.now().microsecondsSinceEpoch}_$safeName$extension';

    final filePath = p.join(directory.path, uniqueName);

    final savedFile = File(filePath);

    await savedFile.writeAsBytes(
      bytes,
      flush: true,
    );

    if (!await savedFile.exists()) {
      throw Exception('File could not be saved on this device.');
    }

    return {
      'localPath': savedFile.path,
      'fileName': originalName,
      'fileSize': bytes.length,
      'storageProvider': 'local',
    };
  }

  // ==========================================================
  // DELETE LOCAL FILE
  // ==========================================================

  Future<void> _deleteLocalFile(String? filePath) async {
    if (filePath == null || filePath.trim().isEmpty) {
      return;
    }

    final file = File(filePath);

    if (await file.exists()) {
      await file.delete();
    }
  }

  // ==========================================================
  // OPEN LOCAL FILE
  // ==========================================================

  Future<void> _openRecordFile(
      Map<String, dynamic> record,
      ) async {
    final localPath = record['localPath']?.toString();

    if (localPath == null || localPath.trim().isEmpty) {
      _showMessage(
        'File path is not available.',
        isError: true,
      );
      return;
    }

    try {
      final file = File(localPath);

      if (!await file.exists()) {
        _showMessage(
          'File not found on this device. Please attach it again.',
          isError: true,
        );
        return;
      }

      final extension = p.extension(localPath).toLowerCase();

      String mimeType;

      switch (extension) {
        case '.pdf':
          mimeType = 'application/pdf';
          break;
        case '.jpg':
        case '.jpeg':
          mimeType = 'image/jpeg';
          break;
        case '.png':
          mimeType = 'image/png';
          break;
        case '.webp':
          mimeType = 'image/webp';
          break;
        default:
          mimeType = '*/*';
      }

      final result = await OpenFilex.open(
        localPath,
        type: mimeType,
      );

      if (!mounted) return;

      if (result.type != ResultType.done) {
        _showMessage(
          result.message.isNotEmpty
              ? result.message
              : 'No suitable application found to open this file.',
          isError: true,
        );
      }
    } catch (e) {
      debugPrint('Open medical file error: $e');

      _showMessage(
        'Could not open file: $e',
        isError: true,
      );
    }
  }

  // ==========================================================
  // SNACKBAR
  // ==========================================================

  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
          isError ? AppColors.error : AppColors.teal,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // ==========================================================
  // MAIN SCREEN
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text('Please login to view medical records.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        elevation: 5,
        backgroundColor: AppColors.teal,
        foregroundColor: AppColors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Record',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        onPressed: _isSaving ? null : _addRecord,
      ),
      body: Stack(
        children: [
          Positioned(
            top: -90,
            right: -90,
            child: _backgroundCircle(
              230,
              AppColors.gradientMint,
            ),
          ),
          Positioned(
            top: 420,
            left: -110,
            child: _backgroundCircle(
              230,
              AppColors.aqua,
            ),
          ),
          Positioned(
            bottom: -100,
            right: -80,
            child: _backgroundCircle(
              230,
              AppColors.gradientBlue,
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

  // ==========================================================
  // BACKGROUND
  // ==========================================================

  Widget _backgroundCircle(double size, Color color) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.55),
        shape: BoxShape.circle,
      ),
    );
  }

  // ==========================================================
  // HEADER
  // ==========================================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.navy,
            AppColors.teal,
            AppColors.mint,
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
                  color: AppColors.aqua,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.folder_shared_outlined,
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
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.health_and_safety_outlined,
                  color: AppColors.white,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'Medical Records',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Your health information, safely organized.',
            style: TextStyle(
              color: AppColors.aqua,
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
                  AppColors.teal,
                  AppColors.tealLight,
                ],
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.white.withValues(alpha: 0.24)),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.phone_android_rounded,
                  color: AppColors.white,
                  size: 19,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your medical files are saved on this device',
                    style: TextStyle(
                      color: AppColors.white,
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

  // ==========================================================
  // SECTION HEADING
  // ==========================================================

  Widget _buildSectionHeading(
      String title,
      String subtitle,
      IconData icon,
      ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.gradientStart,
                AppColors.aqua,
              ],
            ),
            borderRadius: BorderRadius.all(Radius.circular(13)),
          ),
          child: const Icon(
            Icons.health_and_safety_outlined,
            color: AppColors.teal,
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
                  color: AppColors.navy,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.detailMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // PERSONAL HEALTH INFORMATION
  // ==========================================================

  Widget _buildHealthInformation() {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: userDocument.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _errorCard(
            'Could not load health information.',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(
                color: AppColors.teal,
              ),
            ),
          );
        }

        final data = snapshot.data?.data() ?? {};
        final rawInfo = data['medicalInfo'];

        final medicalInfo = rawInfo is Map
            ? Map<String, dynamic>.from(rawInfo)
            : <String, dynamic>{};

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
            'color': AppColors.aqua,
            'iconColor': AppColors.teal,
          },
          {
            'title': 'Medical Conditions',
            'icon': Icons.health_and_safety_outlined,
            'value': medicalInfo['Medical Conditions'] ?? 'Not added',
            'color': AppColors.blueSoft,
            'iconColor': AppColors.bodyText,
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
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: cardColor.withValues(alpha: 0.9),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.045),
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
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.detailMuted,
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
              color: AppColors.teal,
              size: 21,
            ),
            onPressed: () => _editHealthInfo(title, value),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // MEDICAL DOCUMENTS HEADING
  // ==========================================================

  Widget _buildRecordsHeading() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: const BoxDecoration(
            color: AppColors.green,
            borderRadius: BorderRadius.all(Radius.circular(13)),
          ),
          child: const Icon(
            Icons.folder_open_outlined,
            color: AppColors.teal,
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
                  color: AppColors.navy,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Your saved reports and prescriptions',
                style: TextStyle(
                  color: AppColors.detailMuted,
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
            color: AppColors.aqua,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Local Storage',
            style: TextStyle(
              color: AppColors.teal,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // FIRESTORE RECORDS STREAM
  // ==========================================================

  Widget _buildRecordsList() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: recordsCollection
          .where('patientId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _errorCard(
            'Could not load records. Check internet connection '
                'and Firestore rules.',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(25),
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.teal,
              ),
            ),
          );
        }

        final documents = snapshot.data?.docs ?? [];

        if (documents.isEmpty) {
          return _emptyRecordsCard();
        }

        final sortedDocuments = [...documents];

        sortedDocuments.sort((a, b) {
          return _getDate(
            b.data()['recordDate'],
          ).compareTo(
            _getDate(a.data()['recordDate']),
          );
        });

        return Column(
          children: sortedDocuments.map((document) {
            return _recordCard(
              recordId: document.id,
              record: document.data(),
            );
          }).toList(),
        );
      },
    );
  }

  // ==========================================================
  // EMPTY RECORDS CARD
  // ==========================================================

  Widget _emptyRecordsCard() {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            height: 82,
            width: 82,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.gradientStart,
                  AppColors.aqua,
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.folder_open_outlined,
              size: 39,
              color: AppColors.teal,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'No Medical Records Yet',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Tap Add Record to save your first medical document.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.detailMuted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // RECORD CARD
  // ==========================================================

  Widget _recordCard({
    required String recordId,
    required Map<String, dynamic> record,
  }) {
    final title = record['title']?.toString() ?? 'Medical Record';
    final type = record['type']?.toString() ?? 'Other';
    final doctor = record['doctor']?.toString() ?? 'Not specified';
    final date = _formatDate(record['recordDate']);

    final localPath = record['localPath']?.toString() ?? '';
    final hasFile = localPath.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.05),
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
                  AppColors.gradientStart,
                  AppColors.aqua,
                ],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              _recordIcon(type),
              color: AppColors.teal,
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
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$type • $date',
                  style: const TextStyle(
                    color: AppColors.teal,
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
                    color: AppColors.detailMuted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                if (hasFile)
                  Row(
                    children: [
                      const Icon(
                        Icons.attach_file_rounded,
                        size: 13,
                        color: AppColors.teal,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          record['fileName']?.toString() ??
                              'File attached',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.teal,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  const Text(
                    'No local file attached',
                    style: TextStyle(
                      color: AppColors.error,
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: AppColors.teal,
            ),
            onSelected: (value) {
              if (value == 'view') {
                _viewRecord(record);
              } else if (value == 'file') {
                _openRecordFile(record);
              } else if (value == 'delete') {
                _deleteRecord(recordId, record);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'view',
                child: Row(
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      color: AppColors.teal,
                      size: 19,
                    ),
                    SizedBox(width: 9),
                    Text('View Details'),
                  ],
                ),
              ),
              if (hasFile)
                const PopupMenuItem(
                  value: 'file',
                  child: Row(
                    children: [
                      Icon(
                        Icons.file_open_outlined,
                        color: AppColors.teal,
                        size: 19,
                      ),
                      SizedBox(width: 9),
                      Text('Open File'),
                    ],
                  ),
                ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      color: AppColors.error,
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

  // ==========================================================
  // EDIT HEALTH INFORMATION
  // ==========================================================

  Future<void> _editHealthInfo(
      String title,
      String currentValue,
      ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => EditHealthInfoDialog(
        title: title,
        currentValue:
        currentValue == 'Not added' ? '' : currentValue,
      ),
    );

    if (!mounted || result == null) return;

    try {
      await userDocument.set({
        'medicalInfo': {
          title: result,
        },
      }, SetOptions(merge: true));

      _showMessage('$title updated successfully');
    } catch (e) {
      _showMessage(
        'Could not save health information: $e',
        isError: true,
      );
    }
  }

  // ==========================================================
  // ADD MEDICAL RECORD
  // ==========================================================

  Future<void> _addRecord() async {
    if (_isSaving) return;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) =>
      const AddMedicalRecordDialog(),
    );

    if (!mounted || result == null) return;

    final selectedFile = result['file'] as PlatformFile?;

    if (selectedFile == null) {
      _showMessage(
        'Please attach a medical report before saving.',
        isError: true,
      );
      return;
    }

    setState(() => _isSaving = true);

    String? savedLocalPath;

    try {
      _showMessage('Saving medical document on your device...');

      // STEP 1: Save the actual file locally.
      final localResult = await _saveFileLocally(selectedFile);

      savedLocalPath = localResult['localPath']?.toString();

      if (savedLocalPath == null || savedLocalPath.isEmpty) {
        throw Exception('Local file path is missing.');
      }

      // STEP 2: Save file metadata in Firestore.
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
        'localPath': savedLocalPath,
        'fileName': localResult['fileName'],
        'fileSize': localResult['fileSize'],
        'storageProvider': 'local',
      });

      savedLocalPath = null;

      _showMessage(
        'Medical record saved successfully on this device!',
      );
    } catch (e) {
      debugPrint('Medical record save error: $e');

      // Remove copied file if Firestore save fails.
      if (savedLocalPath != null) {
        try {
          await _deleteLocalFile(savedLocalPath);
        } catch (deleteError) {
          debugPrint('Local cleanup failed: $deleteError');
        }
      }

      _showMessage(
        'Could not save medical record: $e',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // ==========================================================
  // DELETE RECORD AND LOCAL FILE
  // ==========================================================

  Future<void> _deleteRecord(
      String recordId,
      Map<String, dynamic> record,
      ) async {
    if (_isDeleting) return;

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
              color: AppColors.navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to delete this record '
                'and its saved file from this device?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.teal),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.white,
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

    setState(() => _isDeleting = true);

    try {
      final localPath = record['localPath']?.toString();

      // Delete Firestore metadata first.
      await recordsCollection.doc(recordId).delete();

      // Then remove local file.
      if (localPath != null && localPath.isNotEmpty) {
        try {
          await _deleteLocalFile(localPath);
        } catch (fileError) {
          debugPrint('Local file deletion error: $fileError');

          _showMessage(
            'Record deleted, but local file could not be removed: '
                '$fileError',
            isError: true,
          );

          return;
        }
      }

      _showMessage('Medical record and local file deleted.');
    } catch (e) {
      _showMessage(
        'Could not delete record: $e',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  // ==========================================================
  // VIEW RECORD DETAILS
  // ==========================================================

  void _viewRecord(Map<String, dynamic> record) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final hasFile =
            record['localPath']?.toString().isNotEmpty == true;

        final notes = record['notes']?.toString().trim() ?? '';

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            record['title']?.toString() ?? 'Medical Record',
            style: const TextStyle(
              color: AppColors.navy,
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
                  record['doctor']?.toString() ?? 'Not specified',
                ),
                const SizedBox(height: 12),
                const Text(
                  'Notes',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  notes.isNotEmpty ? notes : 'No notes added.',
                ),
                if (hasFile) ...[
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.attach_file_rounded,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            record['fileName']?.toString() ??
                                'Attached file',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (record['fileSize'] is num)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'File size: ${_formatFileSize(record['fileSize'] as num)}',
                        style: const TextStyle(
                          color: AppColors.detailMuted,
                          fontSize: 11,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          actions: [
            if (hasFile)
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _openRecordFile(record);
                },
                child: const Text(
                  'Open File',
                  style: TextStyle(color: AppColors.teal),
                ),
              ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(),
              child: const Text(
                'Close',
                style: TextStyle(color: AppColors.teal),
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================
  // DETAIL ROW
  // ==========================================================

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
                color: AppColors.navy,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  // ==========================================================
  // ERROR CARD
  // ==========================================================

  Widget _errorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.error.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.error,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // RECORD ICON
  // ==========================================================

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

  // ==========================================================
  // DATE HELPERS
  // ==========================================================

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

  String _formatFileSize(num bytes) {
    if (bytes < 1024) {
      return '${bytes.toInt()} B';
    }

    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

// ============================================================
// EDIT HEALTH INFORMATION DIALOG
// ============================================================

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
          color: AppColors.navy,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        decoration: InputDecoration(
          hintText: 'Enter ${widget.title.toLowerCase()}',
          filled: true,
          fillColor: AppColors.background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: AppColors.teal,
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
            style: TextStyle(color: AppColors.teal),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.teal,
            foregroundColor: AppColors.white,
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

// ============================================================
// ADD MEDICAL RECORD DIALOG
// ============================================================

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

  PlatformFile? _selectedFile;

  bool _isPickingFile = false;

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

  // ==========================================================
  // PICK FILE
  // ==========================================================

  Future<void> _pickMedicalFile() async {
    if (_isPickingFile) return;

    setState(() => _isPickingFile = true);

    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'jpg',
          'jpeg',
          'png',
          'webp',
        ],
      );

      if (!mounted || file == null) return;

      final fileLength = await file.length();

      if (fileLength == null || fileLength <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not read selected file.'),
          ),
        );
        return;
      }

      if (fileLength > maxMedicalFileSize) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File must be smaller than 10 MB.'),
          ),
        );
        return;
      }

      setState(() {
        _selectedFile = file;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('File selection failed: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingFile = false);
      }
    }
  }

  // ==========================================================
  // PICK DATE
  // ==========================================================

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

    if (!mounted || selected == null) return;

    setState(() => _selectedDate = selected);
  }

  // ==========================================================
  // SAVE RECORD
  // ==========================================================

  void _saveRecord() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please choose a PDF or image before saving.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    Navigator.of(context).pop({
      'title': _titleController.text.trim(),
      'type': _selectedType,
      'doctor': _doctorController.text.trim(),
      'notes': _notesController.text.trim(),
      'recordDate': _selectedDate,
      'file': _selectedFile,
    });
  }

  // ==========================================================
  // INPUT DECORATION
  // ==========================================================

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: AppColors.borderSoft,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: AppColors.teal,
          width: 2,
        ),
      ),
    );
  }

  // ==========================================================
  // DIALOG UI
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      title: const Text(
        'Add Medical Record',
        style: TextStyle(
          color: AppColors.navy,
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
                    if (value == null || value.trim().isEmpty) {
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

                    setState(() => _selectedType = value);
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
                      color: AppColors.green,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: AppColors.borderSoft,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Date: '
                                '${_selectedDate.day.toString().padLeft(2, '0')}/'
                                '${_selectedDate.month.toString().padLeft(2, '0')}/'
                                '${_selectedDate.year}',
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.teal,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                _buildAttachmentSection(),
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
            style: TextStyle(color: AppColors.teal),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.teal,
            foregroundColor: AppColors.white,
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

  // ==========================================================
  // ATTACHMENT SECTION
  // ==========================================================

  Widget _buildAttachmentSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.borderSoft,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.attach_file_rounded,
                color: AppColors.teal,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Attach Medical Report',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _selectedFile == null
                ? 'PDF or image • Maximum 10 MB'
                : _selectedFile!.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.detailMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                  _isPickingFile ? null : _pickMedicalFile,
                  icon: _isPickingFile
                      ? const SizedBox(
                    height: 17,
                    width: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.teal,
                    ),
                  )
                      : const Icon(Icons.upload_file_rounded),
                  label: Text(
                    _isPickingFile
                        ? 'Please wait...'
                        : _selectedFile == null
                        ? 'Choose File'
                        : 'Change File',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.teal,
                    side: const BorderSide(
                      color: AppColors.teal,
                    ),
                  ),
                ),
              ),
              if (_selectedFile != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Remove selected file',
                  onPressed: () {
                    setState(() => _selectedFile = null);
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.error,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

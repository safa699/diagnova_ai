
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:diagnova_ai/constants/app_colors.dart';
import 'package:diagnova_ai/data/medicine_catalog_data.dart';

class ScanPrescriptionScreen extends StatefulWidget {
  const ScanPrescriptionScreen({super.key});

  @override
  State<ScanPrescriptionScreen> createState() =>
      _ScanPrescriptionScreenState();
}

class _ScanPrescriptionScreenState
    extends State<ScanPrescriptionScreen> {
  final ImagePicker _picker = ImagePicker();

  final TextRecognizer _textRecognizer =
  TextRecognizer(script: TextRecognitionScript.latin);

  final TextEditingController _resultController =
  TextEditingController();

  File? _prescriptionImage;

  bool _isScanning = false;
  bool _hasScanned = false;
  bool _isSaving = false;

  String _statusMessage =
      'Upload your prescription to get started';

  List<MedicineItem> _matchedMedicines = [];

  @override
  void dispose() {
    _resultController.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  // ==========================================
  // NORMALIZE TEXT
  // ==========================================

  String _normalizeMedicineText(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // ==========================================
  // MEDICINE CATALOGUE MATCHING
  // ==========================================

  List<MedicineItem> _findCatalogMatches(
      String extractedText) {
    final normalizedText =
        ' ${_normalizeMedicineText(extractedText)} ';

    final matches = <MedicineItem>[];

    for (final medicine in medicineCatalog) {
      final possibleNames = [
        medicine.name,
        medicine.brand,
        medicine.generic,
      ];

      bool found = false;

      for (final name in possibleNames) {
        final normalizedName =
        _normalizeMedicineText(name);

        if (normalizedName.length < 3 ||
            normalizedName == 'generic' ||
            normalizedName.contains('to be verified')) {
          continue;
        }

        final searchPhrase = ' $normalizedName ';

        if (normalizedText.contains(searchPhrase)) {
          found = true;
          break;
        }
      }

      if (found &&
          !matches.any((item) => item.id == medicine.id)) {
        matches.add(medicine);
      }
    }

    return matches;
  }

  // ==========================================
  // SAVE PRESCRIPTION TO FIRESTORE
  // NO IMAGE UPLOAD
  // ==========================================

  Future<bool> _savePrescriptionToFirestore() async {
    if (_isSaving) return false;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      debugPrint(
          'PRESCRIPTION SAVE FAILED: Firebase user is NULL');

      _showMessage(
          'Please login to save your prescription.');

      return false;
    }

    final extractedText =
    _resultController.text.trim();

    if (extractedText.isEmpty) {
      _showMessage('Prescription text is empty.');
      return false;
    }

    setState(() {
      _isSaving = true;
      _statusMessage =
      'Saving prescription to Firestore...';
    });

    try {
      debugPrint(
          '========== PRESCRIPTION SAVE START ==========');

      debugPrint(
          'Firebase Project: ${FirebaseFirestore.instance.app.options.projectId}');

      debugPrint('User UID: ${user.uid}');
      debugPrint('User Email: ${user.email}');
      debugPrint(
          'Extracted Text Length: ${extractedText.length}');

      // Recalculate matches using the latest edited text.
      final matchedMedicines =
      _findCatalogMatches(extractedText);

      final lines = extractedText
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();

      // Prepare Firestore document.
      final prescriptionData = <String, dynamic>{
        'patientId': user.uid,
        'patientEmail': user.email ?? '',

        'extractedText': extractedText,
        'extractedLines': lines,

        'medicines': matchedMedicines.map((medicine) {
          return <String, dynamic>{
            'id': medicine.id,
            'name': medicine.name,
            'brand': medicine.brand,
            'generic': medicine.generic,
            'strength': medicine.strength,
            'form': medicine.form,
            'manufacturer': medicine.manufacturer,
            'price': medicine.price,
          };
        }).toList(),

        'medicineCount': matchedMedicines.length,
        'status': 'Pending Review',
        'source': 'Google ML Kit OCR',
        'createdAt': FieldValue.serverTimestamp(),
      };

      debugPrint(
          'Uploading prescription text to Firestore...');

      // Save document.
      final docRef = await FirebaseFirestore.instance
          .collection('prescriptions')
          .add(prescriptionData);

      debugPrint(
          'PRESCRIPTION SAVED SUCCESSFULLY!');

      debugPrint('Collection: prescriptions');
      debugPrint('Document ID: ${docRef.id}');

      debugPrint(
          '=============================================');

      if (!mounted) return true;

      setState(() {
        _statusMessage =
        'Prescription saved successfully.';
      });

      _showMessage(
          'Prescription saved successfully!');

      return true;
    } on FirebaseException catch (e, stackTrace) {
      debugPrint('FIREBASE ERROR CODE: ${e.code}');
      debugPrint('FIREBASE ERROR MESSAGE: ${e.message}');

      debugPrintStack(stackTrace: stackTrace);

      if (mounted) {
        setState(() {
          _statusMessage =
          'Firestore error: ${e.code}';
        });

        _showMessage(
          'Firestore Error: ${e.code} - '
              '${e.message ?? "Unknown error"}',
        );
      }

      return false;
    } catch (e, stackTrace) {
      debugPrint(
          'PRESCRIPTION SAVE ERROR: $e');

      debugPrintStack(stackTrace: stackTrace);

      if (mounted) {
        setState(() {
          _statusMessage =
          'Unable to save prescription.';
        });

        _showMessage('Save failed: $e');
      }

      return false;
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ==========================================
  // SELECT IMAGE
  // ==========================================

  Future<void> _selectImage(
      ImageSource source) async {
    try {
      final XFile? pickedFile =
      await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2000,
      );

      if (pickedFile == null || !mounted) return;

      setState(() {
        _prescriptionImage =
            File(pickedFile.path);

        _hasScanned = false;
        _isScanning = false;
        _isSaving = false;

        _matchedMedicines = [];
        _resultController.clear();

        _statusMessage =
        'Prescription selected successfully';
      });

      await _scanPrescription();
    } catch (e) {
      debugPrint('Image selection error: $e');

      if (!mounted) return;

      _showMessage(
          'Unable to select image. Please try again.');
    }
  }

  // ==========================================
  // CAMERA / GALLERY OPTIONS
  // ==========================================

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding:
          const EdgeInsets.fromLTRB(22, 20, 22, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Upload Prescription',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),

              const SizedBox(height: 7),

              const Text(
                'Choose how you want to upload your prescription.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 22),

              Row(
                children: [
                  Expanded(
                    child: _sourceOption(
                      icon: Icons.camera_alt_rounded,
                      title: 'Camera',
                      subtitle: 'Take a photo',
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _selectImage(ImageSource.camera);
                      },
                    ),
                  ),

                  const SizedBox(width: 13),

                  Expanded(
                    child: _sourceOption(
                      icon: Icons.photo_library_rounded,
                      title: 'Gallery',
                      subtitle: 'Choose an image',
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _selectImage(ImageSource.gallery);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sourceOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding:
        const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              height: 51,
              width: 51,
              decoration: const BoxDecoration(
                color: AppColors.aqua,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppColors.teal,
                size: 25,
              ),
            ),

            const SizedBox(height: 11),

            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // OCR PROCESSING
  // ==========================================

  Future<void> _scanPrescription() async {
    if (_prescriptionImage == null) return;

    setState(() {
      _isScanning = true;
      _hasScanned = false;
      _matchedMedicines = [];

      _statusMessage =
      'Analyzing your prescription...';
    });

    try {
      final inputImage = InputImage.fromFilePath(
        _prescriptionImage!.path,
      );

      final recognizedText =
      await _textRecognizer.processImage(inputImage);

      if (!mounted) return;

      final extractedText =
      recognizedText.text.trim();

      final matchedMedicines =
      _findCatalogMatches(extractedText);

      setState(() {
        _isScanning = false;
        _hasScanned = true;

        if (extractedText.isNotEmpty) {
          _resultController.text = extractedText;

          _matchedMedicines = matchedMedicines;

          _statusMessage =
          matchedMedicines.isNotEmpty
              ? '${matchedMedicines.length} catalogue medicine(s) matched'
              : 'Text extracted. No catalogue medicine matched.';
        } else {
          _resultController.clear();
          _matchedMedicines = [];

          _statusMessage =
          'No readable text found. Try a clearer image.';
        }
      });
    } catch (e) {
      debugPrint('OCR scanning error: $e');

      if (!mounted) return;

      setState(() {
        _isScanning = false;
        _hasScanned = true;
        _matchedMedicines = [];

        _statusMessage =
        'Unable to read this prescription.';
      });

      _showMessage(
          'Scanning failed. Please try another image.');
    }
  }

  // ==========================================
  // RESET IMAGE
  // ==========================================

  void _removeImage() {
    setState(() {
      _prescriptionImage = null;
      _resultController.clear();

      _matchedMedicines = [];

      _isScanning = false;
      _hasScanned = false;
      _isSaving = false;

      _statusMessage =
      'Upload your prescription to get started';
    });
  }

  // ==========================================
  // CONFIRM AND SAVE PRESCRIPTION
  // ==========================================

  void _confirmPrescription() {
    final extractedText =
    _resultController.text.trim();

    if (extractedText.isEmpty) {
      _showMessage(
          'Please scan a prescription first.');
      return;
    }

    final lines = extractedText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final reviewedMatches =
    _findCatalogMatches(extractedText);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight:
            MediaQuery.of(sheetContext).size.height *
                0.80,
          ),
          padding:
          const EdgeInsets.fromLTRB(20, 15, 20, 25),
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: Column(
            children: [
              Container(
                height: 5,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Review Prescription',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Check the extracted text and matched products carefully.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 17),

              Expanded(
                child: ListView(
                  children: [
                    _reviewHeading('Extracted Text'),

                    const SizedBox(height: 10),

                    ...lines.map(
                          (line) => Container(
                        margin:
                        const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                          BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.border),
                        ),
                        child: Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.text_snippet_rounded,
                              color: AppColors.teal,
                              size: 18,
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                line,
                                style: const TextStyle(
                                  color: AppColors.navy,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    _reviewHeading(
                        'Matched Catalogue Medicines'),

                    const SizedBox(height: 10),

                    if (reviewedMatches.isEmpty)
                      _buildNoMatchesMessage()
                    else
                      ...reviewedMatches.map(
                            (medicine) => Padding(
                          padding:
                          const EdgeInsets.only(bottom: 10),
                          child: _buildMedicineCard(medicine),
                        ),
                      ),

                    const SizedBox(height: 12),

                    const Text(
                      'Only catalogue matches are shown. '
                          'Please verify every medicine name and instruction '
                          'with your doctor or pharmacist.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton(
                  onPressed: _isSaving
                      ? null
                      : () async {
                    // Save first. Close only on success.
                    final saved =
                    await _savePrescriptionToFirestore();

                    if (saved &&
                        sheetContext.mounted) {
                      Navigator.pop(sheetContext);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                    AppColors.border,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSaving
                      ? const Row(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text('Saving Prescription...'),
                    ],
                  )
                      : const Text(
                    'Confirm Review & Save',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // REVIEW HEADING
  // ==========================================

  Widget _reviewHeading(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: AppColors.navy,
      ),
    );
  }

  // ==========================================
  // NO MATCH MESSAGE
  // ==========================================

  Widget _buildNoMatchesMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.search_off_rounded,
            color: AppColors.warning,
            size: 22,
          ),

          SizedBox(width: 10),

          Expanded(
            child: Text(
              'No medicine from your current catalogue was matched. '
                  'The medicine may not exist in the catalogue, '
                  'or OCR may have read its name incorrectly.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MEDICINE PRODUCT CARD
  // ==========================================

  Widget _buildMedicineCard(MedicineItem medicine) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 85,
            width: 78,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset(
              medicine.image,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) {
                return Icon(
                  medicine.icon,
                  size: 38,
                  color: AppColors.teal,
                );
              },
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medicine.name,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  medicine.generic,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${medicine.strength} • ${medicine.form}',
                  style: const TextStyle(
                    color: AppColors.bodyText,
                    fontSize: 10,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  'Manufacturer: ${medicine.manufacturer}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  'Rs. ${medicine.price}',
                  style: const TextStyle(
                    color: AppColors.teal,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.success,
            size: 19,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SNACKBAR MESSAGE
  // ==========================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
      ),
    );
  }

  // ==========================================
  // MAIN UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding:
                const EdgeInsets.fromLTRB(19, 15, 19, 25),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),

                    const SizedBox(height: 25),

                    _buildTitle(),

                    const SizedBox(height: 20),

                    _buildUploadCard(),

                    if (_prescriptionImage != null) ...[
                      const SizedBox(height: 20),
                      _buildImagePreview(),
                    ],

                    if (_isScanning) ...[
                      const SizedBox(height: 20),
                      _buildScanningStatus(),
                    ],

                    if (_hasScanned && !_isScanning) ...[
                      const SizedBox(height: 22),
                      _buildResultSection(),
                    ],

                    const SizedBox(height: 20),

                    _buildInstructions(),

                    const SizedBox(height: 18),

                    _buildDisclaimer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader() {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.navy,
              size: 18,
            ),
          ),
        ),

        const SizedBox(width: 14),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Scan Prescription',
                style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),

              SizedBox(height: 3),

              Text(
                'Prescription text recognition',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),

        Container(
          height: 42,
          width: 42,
          decoration: const BoxDecoration(
            color: AppColors.aqua,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.document_scanner_rounded,
            color: AppColors.teal,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TITLE
  // ==========================================

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Prescription,\nMade Easier',
          style: TextStyle(
            fontSize: 25,
            height: 1.25,
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
          ),
        ),

        const SizedBox(height: 9),

        const Text(
          'Upload your doctor\'s prescription. '
              'Diagnova AI will extract readable text and match '
              'recognized medicine names with your catalogue.',
          style: TextStyle(
            fontSize: 12,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // UPLOAD CARD
  // ==========================================

  Widget _buildUploadCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 65,
            width: 65,
            decoration: const BoxDecoration(
              color: AppColors.aqua,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_upload_rounded,
              color: AppColors.teal,
              size: 32,
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'Upload Your Prescription',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Take a clear picture or select an existing image.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isScanning || _isSaving
                  ? null
                  : _showImageOptions,
              icon: const Icon(
                Icons.add_a_photo_rounded,
                size: 19,
              ),
              label: Text(
                _prescriptionImage == null
                    ? 'Select Prescription'
                    : 'Change Prescription',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // IMAGE PREVIEW
  // ==========================================

  Widget _buildImagePreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Prescription Preview',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                    fontSize: 14,
                  ),
                ),
              ),

              IconButton(
                onPressed: _isScanning || _isSaving
                    ? null
                    : _removeImage,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                ),
              ),
            ],
          ),

          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Image.file(
              _prescriptionImage!,
              width: double.infinity,
              height: 240,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) {
                return const SizedBox(
                  height: 150,
                  child: Center(
                    child: Icon(
                      Icons.broken_image_rounded,
                      size: 45,
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SCANNING STATUS
  // ==========================================

  Widget _buildScanningStatus() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.navy,
            AppColors.teal,
          ],
        ),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          const SizedBox(
            height: 27,
            width: 27,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: Colors.white,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Scanning Prescription',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  _statusMessage,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // OCR RESULT + MATCHED MEDICINES
  // ==========================================

  Widget _buildResultSection() {
    final hasText =
        _resultController.text.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.text_snippet_rounded,
                color: AppColors.teal,
                size: 21,
              ),

              const SizedBox(width: 9),

              const Expanded(
                child: Text(
                  'Extracted Prescription Text',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ),

              Icon(
                hasText
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                color: hasText
                    ? AppColors.success
                    : AppColors.warning,
                size: 19,
              ),
            ],
          ),

          const SizedBox(height: 9),

          Text(
            _statusMessage,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 14),

          TextField(
            controller: _resultController,
            minLines: 5,
            maxLines: 10,
            keyboardType: TextInputType.multiline,
            onChanged: (value) {
              setState(() {
                _matchedMedicines =
                    _findCatalogMatches(value);

                _statusMessage = value.trim().isEmpty
                    ? 'Enter or correct the extracted text.'
                    : _matchedMedicines.isNotEmpty
                    ? '${_matchedMedicines.length} catalogue medicine(s) matched'
                    : 'Text updated. No catalogue medicine matched.';
              });
            },
            style: const TextStyle(
              fontSize: 12,
              height: 1.6,
              color: AppColors.navy,
            ),
            decoration: InputDecoration(
              hintText:
              'Recognized prescription text will appear here...',
              hintStyle: const TextStyle(
                fontSize: 11,
                color: AppColors.textHint,
              ),
              filled: true,
              fillColor: AppColors.background,
              contentPadding: const EdgeInsets.all(13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: AppColors.teal,
                  width: 1.4,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              const Icon(
                Icons.medication_rounded,
                color: AppColors.teal,
                size: 21,
              ),

              const SizedBox(width: 9),

              const Expanded(
                child: Text(
                  'Matched Catalogue Medicines',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.aqua,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_matchedMedicines.length} Found',
                  style: const TextStyle(
                    color: AppColors.teal,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (_matchedMedicines.isEmpty)
            _buildNoMatchesMessage()
          else
            ..._matchedMedicines.map(
                  (medicine) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildMedicineCard(medicine),
              ),
            ),

          const SizedBox(height: 8),

          SizedBox(
            height: 47,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: hasText && !_isSaving
                  ? _confirmPrescription
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                AppColors.border,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Text(
                'Review Extracted Text',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // INSTRUCTIONS
  // ==========================================

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.aqua,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                color: AppColors.teal,
                size: 20,
              ),

              SizedBox(width: 8),

              Text(
                'Scanning Tips',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                  fontSize: 13,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _tip('Keep the prescription flat and straight.'),
          _tip('Use sufficient light while taking a photo.'),
          _tip('Make sure the text is clearly visible.'),
          _tip('Review medicine names carefully.'),
        ],
      ),
    );
  }

  Widget _tip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.teal,
            size: 15,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.bodyText,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DISCLAIMER
  // =======================================

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6E8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.3),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.warning,
            size: 19,
          ),

          SizedBox(width: 9),

          Expanded(
            child: Text(
              'OCR may misread prescription text. '
                  'Catalogue matching does not confirm that a medicine '
                  'or dosage is correct. Always verify medicine names, '
                  'strengths and instructions with your doctor or pharmacist.',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

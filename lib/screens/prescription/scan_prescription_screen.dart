
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'package:diagnova_ai/constants/app_colors.dart';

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

  String _statusMessage = 'Upload your prescription to get started';

  @override
  void dispose() {
    _resultController.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  // ==========================================
  // SELECT IMAGE FROM CAMERA OR GALLERY
  // ==========================================

  Future<void> _selectImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2000,
      );

      if (pickedFile == null || !mounted) return;

      setState(() {
        _prescriptionImage = File(pickedFile.path);
        _hasScanned = false;
        _isScanning = false;
        _resultController.clear();
        _statusMessage = 'Prescription selected successfully';
      });

      await _scanPrescription();
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Unable to select image. Please try again.',
      );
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
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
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
        padding: const EdgeInsets.symmetric(vertical: 20),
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
      _statusMessage = 'Analyzing your prescription...';
    });

    try {
      final inputImage = InputImage.fromFilePath(
        _prescriptionImage!.path,
      );

      final recognizedText =
      await _textRecognizer.processImage(inputImage);

      if (!mounted) return;

      final extractedText = recognizedText.text.trim();

      setState(() {
        _isScanning = false;
        _hasScanned = true;

        if (extractedText.isNotEmpty) {
          _resultController.text = extractedText;
          _statusMessage = 'Text extracted successfully';
        } else {
          _resultController.clear();
          _statusMessage =
          'No readable text found. Try a clearer image.';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isScanning = false;
        _hasScanned = true;
        _statusMessage = 'Unable to read this prescription.';
      });

      _showMessage(
        'Scanning failed. Please try another image.',
      );
    }
  }

  // ==========================================
  // RESET IMAGE
  // ==========================================

  void _removeImage() {
    setState(() {
      _prescriptionImage = null;
      _resultController.clear();
      _isScanning = false;
      _hasScanned = false;
      _statusMessage = 'Upload your prescription to get started';
    });
  }

  // ==========================================
  // CONTINUE AFTER MANUAL REVIEW
  // ==========================================

  void _confirmPrescription() {
    final extractedText = _resultController.text.trim();

    if (extractedText.isEmpty) {
      _showMessage('Please scan a prescription first.');
      return;
    }

    final lines = extractedText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.75,
          ),
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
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
                'Review Extracted Text',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Check the prescription text carefully. '
                    'Correct any recognition mistakes before continuing.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 17),
              Expanded(
                child: ListView.separated(
                  itemCount: lines.length,
                  separatorBuilder: (_, __) =>
                  const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    return Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.text_snippet_rounded,
                            color: AppColors.teal,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              lines[index],
                              style: const TextStyle(
                                color: AppColors.navy,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _showMessage(
                      'Prescription text reviewed. '
                          'Medicine matching will be connected next.',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Confirm Text',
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
                padding: const EdgeInsets.fromLTRB(19, 15, 19, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
              'Diagnova AI will extract readable text for your review.',
          style: TextStyle(
            fontSize: 12,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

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
              onPressed: _isScanning ? null : _showImageOptions,
              icon: const Icon(Icons.add_a_photo_rounded, size: 19),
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
                onPressed: _isScanning ? null : _removeImage,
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

  Widget _buildResultSection() {
    final hasText = _resultController.text.trim().isNotEmpty;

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
                color: hasText ? AppColors.success : AppColors.warning,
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
            style: const TextStyle(
              fontSize: 12,
              height: 1.6,
              color: AppColors.navy,
            ),
            decoration: InputDecoration(
              hintText: 'Recognized prescription text will appear here...',
              hintStyle: const TextStyle(
                fontSize: 11,
                color: AppColors.textHint,
              ),
              filled: true,
              fillColor: AppColors.background,
              contentPadding: const EdgeInsets.all(13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: AppColors.border),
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
          const SizedBox(height: 14),
          SizedBox(
            height: 47,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: hasText ? _confirmPrescription : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.border,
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
          _tip('Review handwritten medicine names carefully.'),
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
              'OCR may misread handwritten prescriptions. '
                  'Always verify medicine names, strengths and instructions '
                  'with your doctor or pharmacist before use.',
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

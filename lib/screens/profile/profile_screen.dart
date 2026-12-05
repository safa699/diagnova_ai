
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'package:diagnova_ai/screens/auth/login_screen.dart';

// --------------------------------------------------
// DIAGNOVA AI THEME
// --------------------------------------------------

const Color profileNavy = Color(0xFF102A43);
const Color profileTeal = Color(0xFF087E8B);
const Color profileMint = Color(0xFF65BFA9);
const Color profileAqua = Color(0xFFDDF4F5);
const Color profileGreen = Color(0xFFE8F7F2);
const Color profileBackground = Color(0xFFF4FAF9);
const Color profileBorder = Color(0xFFDDEFEA);

// --------------------------------------------------
// PROFILE SCREEN
// --------------------------------------------------

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final ImagePicker picker = ImagePicker();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;
  bool isUploadingImage = false;
  bool isLoggingOut = false;

  // Local image path
  String photoPath = '';

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // LOCAL IMAGE FILE
  // --------------------------------------------------

  Future<File?> getLocalProfileImage() async {
    final user = auth.currentUser;

    if (user == null) return null;

    final appDirectory = await getApplicationDocumentsDirectory();

    final imageFile = File(
      '${appDirectory.path}/profile_images/${user.uid}_profile.jpg',
    );

    if (await imageFile.exists()) {
      return imageFile;
    }

    return null;
  }

  // --------------------------------------------------
  // LOAD PROFILE
  // --------------------------------------------------

  Future<void> loadProfile() async {
    try {
      final user = auth.currentUser;

      if (user == null) return;

      final snapshot = await firestore
          .collection('users')
          .doc(user.uid)
          .get();

      final data = snapshot.data() ?? {};

      nameController.text =
          data['name'] ?? user.displayName ?? '';

      emailController.text =
          data['email'] ?? user.email ?? '';

      phoneController.text =
          data['phone'] ?? '';

      // Load image from local phone storage.
      final localImage = await getLocalProfileImage();

      photoPath = localImage?.path ?? '';
    } catch (e) {
      showMessage('Unable to load profile: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // --------------------------------------------------
  // PROFILE IMAGE OPTIONS
  // --------------------------------------------------

  Future<void> showImageOptions() async {
    if (isUploadingImage) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 5,
                  width: 45,
                  decoration: BoxDecoration(
                    color: profileBorder,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Profile Picture',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: profileNavy,
                  ),
                ),

                const SizedBox(height: 20),

                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: profileAqua,
                    child: Icon(
                      Icons.photo_library_outlined,
                      color: profileTeal,
                    ),
                  ),
                  title: const Text('Choose from Gallery'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    pickImage(ImageSource.gallery);
                  },
                ),

                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: profileGreen,
                    child: Icon(
                      Icons.camera_alt_outlined,
                      color: profileTeal,
                    ),
                  ),
                  title: const Text('Take a Photo'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    pickImage(ImageSource.camera);
                  },
                ),

                if (photoPath.isNotEmpty)
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFEEEE),
                      child: Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                    ),
                    title: const Text('Remove Picture'),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      removeProfileImage();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // PICK IMAGE
  // --------------------------------------------------

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 800,
      );

      if (pickedFile == null) return;

      await saveProfileImage(File(pickedFile.path));
    } catch (e) {
      showMessage('Image selection failed: $e');
    }
  }

  // --------------------------------------------------
  // SAVE PROFILE IMAGE LOCALLY
  // --------------------------------------------------

  Future<void> saveProfileImage(File imageFile) async {
    final user = auth.currentUser;

    if (user == null) {
      showMessage('Please login first.');
      return;
    }

    setState(() => isUploadingImage = true);

    try {
      final appDirectory = await getApplicationDocumentsDirectory();

      final profileDirectory = Directory(
        '${appDirectory.path}/profile_images',
      );

      if (!await profileDirectory.exists()) {
        await profileDirectory.create(recursive: true);
      }

      final savedImage = File(
        '${profileDirectory.path}/${user.uid}_profile.jpg',
      );

      // Copy selected image to app's private folder.
      await imageFile.copy(savedImage.path);

      if (!mounted) return;

      setState(() {
        photoPath = savedImage.path;
      });

      showMessage('Profile picture saved successfully!');
    } catch (e) {
      showMessage('Could not save profile picture: $e');
    } finally {
      if (mounted) {
        setState(() => isUploadingImage = false);
      }
    }
  }

  // --------------------------------------------------
  // REMOVE LOCAL PROFILE IMAGE
  // --------------------------------------------------

  Future<void> removeProfileImage() async {
    final user = auth.currentUser;

    if (user == null) return;

    try {
      final imageFile = await getLocalProfileImage();

      if (imageFile != null && await imageFile.exists()) {
        await imageFile.delete();
      }

      if (!mounted) return;

      setState(() {
        photoPath = '';
      });

      showMessage('Profile picture removed.');
    } catch (e) {
      showMessage('Could not remove picture: $e');
    }
  }

  // --------------------------------------------------
  // EDIT PROFILE
  // --------------------------------------------------

  void editProfile() {
    final editName = TextEditingController(text: nameController.text);
    final editPhone = TextEditingController(text: phoneController.text);
    final editEmail = TextEditingController(text: emailController.text);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Edit Profile',
            style: TextStyle(
              color: profileNavy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                buildTextField(
                  controller: editName,
                  label: 'Full Name',
                  icon: Icons.person_outline,
                ),

                const SizedBox(height: 14),

                buildTextField(
                  controller: editEmail,
                  label: 'Email Address',
                  icon: Icons.email_outlined,
                  readOnly: true,
                ),

                const SizedBox(height: 14),

                buildTextField(
                  controller: editPhone,
                  label: 'Phone Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: profileTeal,
                foregroundColor: Colors.white,
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                final name = editName.text.trim();
                final phone = editPhone.text.trim();

                if (name.isEmpty) {
                  showMessage('Please enter your name.');
                  return;
                }

                Navigator.pop(dialogContext);

                await saveProfile(name, phone);
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    ).then((_) {
      editName.dispose();
      editPhone.dispose();
      editEmail.dispose();
    });
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool readOnly = false,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: profileTeal),
        filled: true,
        fillColor: profileBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: profileBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: profileBorder),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // SAVE PROFILE INFORMATION
  // --------------------------------------------------

  Future<void> saveProfile(String name, String phone) async {
    final user = auth.currentUser;

    if (user == null) return;

    setState(() => isSaving = true);

    try {
      await firestore
          .collection('users')
          .doc(user.uid)
          .set({
        'name': name,
        'email': user.email ?? emailController.text,
        'phone': phone,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await user.updateDisplayName(name);

      if (!mounted) return;

      setState(() {
        nameController.text = name;
        phoneController.text = phone;
      });

      showMessage('Profile updated successfully!');
    } catch (e) {
      showMessage('Profile update failed: $e');
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  // --------------------------------------------------
  // NOTIFICATIONS
  // --------------------------------------------------

  void openNotificationSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationSettingsScreen(),
      ),
    );
  }

  // --------------------------------------------------
  // PRIVACY AND SECURITY
  // --------------------------------------------------

  void openPrivacySettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PrivacySecurityScreen(),
      ),
    );
  }

  // --------------------------------------------------
  // HELP AND SUPPORT
  // --------------------------------------------------

  void openHelpSupport() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const HelpSupportScreen(),
      ),
    );
  }

  // --------------------------------------------------
  // ABOUT
  // --------------------------------------------------

  void showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Diagnova AI',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.health_and_safety,
        color: profileTeal,
        size: 40,
      ),
      children: const [
        Text(
          'Diagnova AI is a healthcare assistance application '
              'designed to help users explore health information, '
              'symptoms and appointment services.',
        ),
      ],
    );
  }

  // --------------------------------------------------
  // LOGOUT
  // --------------------------------------------------

  Future<void> confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Logout',
          style: TextStyle(
            color: profileNavy,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: profileTeal,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await logout();
    }
  }

  Future<void> logout() async {
    setState(() => isLoggingOut = true);

    try {
      await auth.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      showMessage('Logout failed: $e');
    } finally {
      if (mounted) {
        setState(() => isLoggingOut = false);
      }
    }
  }

  // --------------------------------------------------
  // SNACKBAR
  // --------------------------------------------------

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: profileNavy,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // --------------------------------------------------
  // PROFILE AVATAR
  // --------------------------------------------------

  Widget buildProfileAvatar() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(0.8),
              width: 2,
            ),
          ),
          child: CircleAvatar(
            radius: 47,
            backgroundColor: profileAqua,
            backgroundImage: photoPath.isNotEmpty
                ? FileImage(File(photoPath))
                : null,
            child: photoPath.isEmpty
                ? const Icon(
              Icons.person,
              size: 53,
              color: profileTeal,
            )
                : null,
          ),
        ),

        GestureDetector(
          onTap: isUploadingImage ? null : showImageOptions,
          child: Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: profileMint,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: isUploadingImage
                ? const Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : const Icon(
              Icons.camera_alt,
              size: 17,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // INFO TILE
  // --------------------------------------------------

  Widget infoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: profileBorder),
      ),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: profileAqua,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: profileTeal),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Not added' : value,
                  style: const TextStyle(
                    color: profileNavy,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SETTINGS TILE
  // --------------------------------------------------

  Widget settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = profileTeal,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: profileBorder),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 5,
        ),
        leading: Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: profileAqua,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: profileNavy,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 15,
          color: profileTeal,
        ),
        onTap: onTap,
      ),
    );
  }

  // --------------------------------------------------
  // MAIN UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: profileBackground,
        body: Center(
          child: CircularProgressIndicator(color: profileTeal),
        ),
      );
    }

    return Scaffold(
      backgroundColor: profileBackground,
      appBar: AppBar(
        backgroundColor: profileBackground,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: profileNavy,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    profileNavy,
                    profileTeal,
                    profileMint,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: profileTeal.withOpacity(0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Column(
                children: [
                  buildProfileAvatar(),
                  const SizedBox(height: 15),
                  Text(
                    nameController.text.isEmpty
                        ? 'Diagnova User'
                        : nameController.text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    emailController.text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 17),
                  OutlinedButton.icon(
                    onPressed: isSaving ? null : editProfile,
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 17,
                    ),
                    label: const Text('Edit Profile'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Personal Information',
              style: TextStyle(
                color: profileNavy,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 13),

            infoTile(
              icon: Icons.person_outline,
              title: 'Full Name',
              value: nameController.text,
            ),

            infoTile(
              icon: Icons.email_outlined,
              title: 'Email Address',
              value: emailController.text,
            ),

            infoTile(
              icon: Icons.phone_outlined,
              title: 'Phone Number',
              value: phoneController.text,
            ),

            const SizedBox(height: 17),

            const Text(
              'Account Settings',
              style: TextStyle(
                color: profileNavy,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 13),

            settingsTile(
              icon: Icons.notifications_none_rounded,
              title: 'Notifications',
              subtitle: 'Manage your notification preferences',
              onTap: openNotificationSettings,
            ),

            settingsTile(
              icon: Icons.lock_outline_rounded,
              title: 'Privacy & Security',
              subtitle: 'Password and account security',
              onTap: openPrivacySettings,
            ),

            settingsTile(
              icon: Icons.support_agent_rounded,
              title: 'Help & Support',
              subtitle: 'Contact our support team',
              onTap: openHelpSupport,
            ),

            settingsTile(
              icon: Icons.info_outline_rounded,
              title: 'About Diagnova AI',
              subtitle: 'App information and version',
              onTap: showAbout,
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 53,
              child: ElevatedButton.icon(
                onPressed: isLoggingOut ? null : confirmLogout,
                icon: isLoggingOut
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.logout_rounded),
                label: Text(
                  isLoggingOut ? 'Logging out...' : 'Logout',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: profileNavy,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================================================
// NOTIFICATION SETTINGS SCREEN
// ==================================================

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool appointmentNotifications = true;
  bool healthTips = true;
  bool appUpdates = false;

  bool loading = true;
  bool saving = false;

  final user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    try {
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .get();

        final data = doc.data() ?? {};
        final settings = data['notificationSettings'];

        if (settings is Map) {
          appointmentNotifications =
              settings['appointments'] ?? true;
          healthTips = settings['healthTips'] ?? true;
          appUpdates = settings['appUpdates'] ?? false;
        }
      }
    } catch (e) {
      showMessage('Could not load preferences: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> saveSettings() async {
    if (user == null) return;

    setState(() => saving = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .set({
        'notificationSettings': {
          'appointments': appointmentNotifications,
          'healthTips': healthTips,
          'appUpdates': appUpdates,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      showMessage('Notification preferences saved.');
    } catch (e) {
      showMessage('Could not save settings: $e');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: profileNavy,
      ),
    );
  }

  Widget settingSwitch({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: profileBorder),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary: Icon(icon, color: profileTeal, size: 26),
        title: Text(
          title,
          style: const TextStyle(
            color: profileNavy,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle),
        value: value,
        activeColor: profileTeal,
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: profileBackground,
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: profileNavy,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: profileBackground,
        iconTheme: const IconThemeData(color: profileNavy),
        elevation: 0,
      ),
      body: loading
          ? const Center(
        child: CircularProgressIndicator(color: profileTeal),
      )
          : ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Notification Preferences',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: profileNavy,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Choose which types of app notifications you want to receive.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),

          settingSwitch(
            title: 'Appointment Updates',
            subtitle: 'Booking and appointment reminders',
            icon: Icons.calendar_month_outlined,
            value: appointmentNotifications,
            onChanged: (value) {
              setState(() => appointmentNotifications = value);
            },
          ),

          settingSwitch(
            title: 'Health Tips',
            subtitle: 'Helpful health information',
            icon: Icons.health_and_safety_outlined,
            value: healthTips,
            onChanged: (value) {
              setState(() => healthTips = value);
            },
          ),

          settingSwitch(
            title: 'App Updates',
            subtitle: 'New features and app announcements',
            icon: Icons.system_update_alt,
            value: appUpdates,
            onChanged: (value) {
              setState(() => appUpdates = value);
            },
          ),

          const SizedBox(height: 15),

          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: saving ? null : saveSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: profileTeal,
                foregroundColor: Colors.white,
              ),
              child: saving
                  ? const CircularProgressIndicator(
                color: Colors.white,
              )
                  : const Text('Save Preferences'),
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'These settings save your preferences. Actual push notifications require Firebase Cloud Messaging to be configured.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================
// PRIVACY & SECURITY SCREEN
// ==================================================

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  Future<void> resetPassword(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;

    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No email address found for this account.'),
        ),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Password reset email sent to $email'),
          backgroundColor: profileTeal,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to send reset email: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email =
        FirebaseAuth.instance.currentUser?.email ?? 'Not available';

    return Scaffold(
      backgroundColor: profileBackground,
      appBar: AppBar(
        title: const Text(
          'Privacy & Security',
          style: TextStyle(
            color: profileNavy,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: profileBackground,
        iconTheme: const IconThemeData(color: profileNavy),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [profileNavy, profileTeal, profileMint],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shield_outlined,
                  color: Colors.white,
                  size: 35,
                ),
                SizedBox(height: 12),
                Text(
                  'Your Privacy Matters',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Manage your account security and keep your account information up to date.',
                  style: TextStyle(
                    color: Colors.white,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Account Information',
            style: TextStyle(
              color: profileNavy,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: profileBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.email_outlined, color: profileTeal),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Registered Email',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(
                          color: profileNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: profileBorder),
            ),
            child: ListTile(
              leading: const Icon(
                Icons.lock_reset_outlined,
                color: profileTeal,
                size: 27,
              ),
              title: const Text(
                'Reset Password',
                style: TextStyle(
                  color: profileNavy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text(
                'Receive a password reset link by email',
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 15,
                color: profileTeal,
              ),
              onTap: () => resetPassword(context),
            ),
          ),

          const SizedBox(height: 15),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: profileGreen,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: profileTeal),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your account information is stored using Firebase services. Do not share your password or verification links with anyone.',
                    style: TextStyle(
                      color: profileNavy,
                      height: 1.5,
                      fontSize: 12,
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
}

// ==================================================
// HELP & SUPPORT SCREEN
// ==================================================

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final TextEditingController subjectController =
  TextEditingController();

  final TextEditingController messageController =
  TextEditingController();

  bool isSubmitting = false;

  @override
  void dispose() {
    subjectController.dispose();
    messageController.dispose();
    super.dispose();
  }

  Future<void> submitSupportRequest() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showMessage('Please login first.');
      return;
    }

    final subject = subjectController.text.trim();
    final message = messageController.text.trim();

    if (subject.isEmpty || message.isEmpty) {
      showMessage('Please enter subject and message.');
      return;
    }

    setState(() => isSubmitting = true);

    try {
      await FirebaseFirestore.instance
          .collection('support_requests')
          .add({
        'uid': user.uid,
        'email': user.email ?? '',
        'subject': subject,
        'message': message,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      subjectController.clear();
      messageController.clear();

      showMessage('Your support request has been submitted.');
    } catch (e) {
      showMessage('Could not submit your request: $e');
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: profileNavy,
      ),
    );
  }

  InputDecoration inputDecoration(
      String label,
      IconData icon,
      ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: profileTeal),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: profileBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: profileBorder),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: profileBackground,
      appBar: AppBar(
        title: const Text(
          'Help & Support',
          style: TextStyle(
            color: profileNavy,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: profileBackground,
        iconTheme: const IconThemeData(color: profileNavy),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(21),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [profileNavy, profileTeal, profileMint],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.support_agent,
                    color: Colors.white,
                    size: 38,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'How can we help you?',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Send us your question or describe the issue you are facing.',
                    style: TextStyle(
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Submit a Support Request',
              style: TextStyle(
                color: profileNavy,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: subjectController,
              decoration: inputDecoration(
                'Subject',
                Icons.subject_outlined,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: messageController,
              maxLines: 6,
              decoration: inputDecoration(
                'Describe your issue',
                Icons.message_outlined,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed:
                isSubmitting ? null : submitSupportRequest,
                icon: isSubmitting
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  isSubmitting ? 'Submitting...' : 'Submit Request',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: profileTeal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            const Center(
              child: Text(
                'Your request will be saved securely for review.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

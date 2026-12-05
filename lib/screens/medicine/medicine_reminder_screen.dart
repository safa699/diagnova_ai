
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:diagnova_ai/constants/app_colors.dart';

class MedicineReminderScreen extends StatefulWidget {
  const MedicineReminderScreen({super.key});

  @override
  State<MedicineReminderScreen> createState() =>
      _MedicineReminderScreenState();
}

class _MedicineReminderScreenState
    extends State<MedicineReminderScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  bool _notificationsReady = false;
  Future<void>? _notificationInitialization;

  String? _lastReminderError;

  CollectionReference<Map<String, dynamic>> get _medicineCollection =>
      _firestore.collection('medicines');

  @override
  void initState() {
    super.initState();

    _initializeNotifications().catchError((error) {
      debugPrint('Initial notification setup failed: $error');
    });
  }

  // Initialize local notifications.
  Future<void> _initializeNotifications() async {
    if (_notificationInitialization != null) {
      return _notificationInitialization!;
    }

    final initialization = _initializeNotificationsInternal();
    _notificationInitialization = initialization;

    try {
      await initialization;
    } catch (e) {
      _notificationInitialization = null;
      _notificationsReady = false;
      rethrow;
    }
  }

  Future<void> _initializeNotificationsInternal() async {
    tz_data.initializeTimeZones();

    // Pakistan timezone.
    tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(
      settings: settings,
    );

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) {
      throw Exception('Android notification plugin is unavailable.');
    }

    // Android 13+ notification permission.
    final notificationPermission =
    await androidPlugin.requestNotificationsPermission();

    if (notificationPermission == false) {
      throw Exception(
        'Notification permission was not granted. '
            'Please enable notifications for Diagnova AI.',
      );
    }

    // Android 12+ exact alarm permission.
    final exactAlarmPermission =
    await androidPlugin.requestExactAlarmsPermission();

    if (exactAlarmPermission == false) {
      throw Exception(
        'Exact alarm permission is required. '
            'Please allow Alarms & reminders for Diagnova AI.',
      );
    }

    _notificationsReady = true;

    debugPrint('Notification initialization successful.');
    debugPrint('Pakistan timezone: ${tz.local.name}');
  }

  // Generate a stable notification ID from Firestore document ID.
  int _notificationIdFor(String id) {
    int hash = 0;

    for (final unit in id.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }

    return hash;
  }

  // Schedule a daily medicine reminder.
  Future<void> _scheduleReminder({
    required String id,
    required String medicineName,
    required String dosage,
    required TimeOfDay time,
  }) async {
    await _initializeNotifications();

    if (!_notificationsReady) {
      throw Exception('Notification setup is not ready.');
    }

    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    // If today's selected time has passed, schedule from tomorrow.
    if (!scheduledDate.isAfter(now)) {
      scheduledDate = scheduledDate.add(
        const Duration(days: 1),
      );
    }

    final notificationId = _notificationIdFor(id);

    // Cancel an older reminder with the same ID.
    await _notifications.cancel(
      id: notificationId,
    );

    await _notifications.zonedSchedule(
      id: notificationId,
      title: 'Time to Take Your Medicine!',
      body: '$medicineName - $dosage. Please take your medicine.',
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'medicine_reminders',
          'Medicine Reminders',
          channelDescription: 'Daily reminders for your medicines',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    // Verify that the reminder is registered.
    final pending = await _notifications.pendingNotificationRequests();

    final isScheduled = pending.any(
          (request) => request.id == notificationId,
    );

    debugPrint('Medicine: $medicineName');
    debugPrint('Scheduled date: $scheduledDate');
    debugPrint('Reminder registered: $isScheduled');
    debugPrint('Total pending reminders: ${pending.length}');

    if (!isScheduled) {
      throw Exception('Reminder could not be registered on this device.');
    }
  }

  // Cancel a medicine reminder.
  Future<void> _cancelReminder(String id) async {
    await _initializeNotifications();

    await _notifications.cancel(
      id: _notificationIdFor(id),
    );

    debugPrint('Reminder cancelled for medicine ID: $id');
  }

  // Add or edit medicine form.
  Future<void> _openMedicineForm({
    DocumentSnapshot<Map<String, dynamic>>? medicine,
  }) async {
    final oldData = medicine?.data();

    TimeOfDay initialTime = const TimeOfDay(
      hour: 9,
      minute: 0,
    );

    final existingTime = oldData?['time']?.toString();

    if (existingTime != null) {
      final parts = existingTime.split(':');

      if (parts.length == 2) {
        initialTime = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 9,
          minute: int.tryParse(parts[1]) ?? 0,
        );
      }
    }

    _lastReminderError = null;

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _MedicineFormSheet(
          initialName: oldData?['name']?.toString() ?? '',
          initialDosage: oldData?['dosage']?.toString() ?? '',
          initialTime: initialTime,
          initialFoodTiming:
          oldData?['foodTiming']?.toString() ?? 'After Food',
          isEditing: medicine != null,
          onSave: (
              name,
              dosage,
              selectedTime,
              foodTiming,
              ) async {
            final user = _auth.currentUser;

            if (user == null) {
              throw Exception('Please login first.');
            }

            final oldId = medicine?.id;

            final id = oldId ??
                DateTime.now().microsecondsSinceEpoch.toString();

            final timeString =
                '${selectedTime.hour.toString().padLeft(2, '0')}:'
                '${selectedTime.minute.toString().padLeft(2, '0')}';

            final Map<String, dynamic> data = {
              'userId': user.uid,
              'name': name,
              'dosage': dosage,
              'time': timeString,
              'foodTiming': foodTiming,
              'repeat': 'Daily',
              'updatedAt': FieldValue.serverTimestamp(),
            };

            if (oldId == null) {
              data['createdAt'] = FieldValue.serverTimestamp();
            }

            // Save medicine in Firestore first.
            debugPrint('Saving medicine: $name');

            await _medicineCollection
                .doc(id)
                .set(
              data,
              SetOptions(merge: true),
            )
                .timeout(const Duration(seconds: 30));

            debugPrint('Medicine saved successfully: $id');

            // Schedule the local notification separately.
            try {
              if (oldId != null) {
                await _cancelReminder(oldId);
              }

              await _scheduleReminder(
                id: id,
                medicineName: name,
                dosage: dosage,
                time: selectedTime,
              );

              _lastReminderError = null;
            } catch (notificationError) {
              _lastReminderError = notificationError.toString();

              debugPrint(
                'Medicine saved, but reminder scheduling failed: '
                    '$notificationError',
              );
            }
          },
        );
      },
    );

    if (!mounted) return;

    if (result == true) {
      final reminderError = _lastReminderError;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            reminderError == null
                ? medicine == null
                ? 'Medicine added and reminder scheduled successfully!'
                : 'Medicine updated and reminder rescheduled!'
                : 'Medicine saved, but reminder was not scheduled. '
                '$reminderError',
          ),
          backgroundColor:
          reminderError == null ? AppColors.teal : AppColors.warning,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 6),
        ),
      );
    }
  }

  // Mark medicine as taken.
  Future<void> _markTaken(
      DocumentSnapshot<Map<String, dynamic>> medicine,
      ) async {
    try {
      await medicine.reference.update({
        'lastAction': 'Taken',
        'lastActionAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Medicine marked as taken!'),
          backgroundColor: AppColors.teal,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      debugPrint('Taken update error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update medicine: $e'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // Delete medicine and cancel its reminder.
  Future<void> _deleteMedicine(
      DocumentSnapshot<Map<String, dynamic>> medicine,
      ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Delete Medicine?',
            style: TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Remove ${medicine.data()?['name'] ?? 'this medicine'} '
                'and cancel its reminder?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: AppColors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      try {
        await _cancelReminder(medicine.id);
      } catch (e) {
        debugPrint('Reminder cancellation error: $e');
      }

      await medicine.reference.delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Medicine deleted successfully.'),
          backgroundColor: AppColors.teal,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete medicine: $e'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text(
            'Please login to manage your medicines.',
            style: TextStyle(color: AppColors.navy),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Medicine Reminder',
          style: TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
        iconTheme: const IconThemeData(
          color: AppColors.navy,
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openMedicineForm(),
        backgroundColor: AppColors.teal,
        foregroundColor: AppColors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Medicine',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _medicineCollection
            .where('userId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Unable to load medicines:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.teal,
              ),
            );
          }

          final medicines =
          List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(
            snapshot.data?.docs ?? [],
          );

          medicines.sort((a, b) {
            final first = a.data()['time']?.toString() ?? '';
            final second = b.data()['time']?.toString() ?? '';

            return first.compareTo(second);
          });

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              100,
            ),
            children: [
              _buildHeader(medicines.length),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Today's Schedule",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    '${medicines.length} medicines',
                    style: const TextStyle(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (medicines.isEmpty)
                _buildEmptyState()
              else
                for (final medicine in medicines)
                  _buildMedicineCard(medicine),
              const SizedBox(height: 20),
              _buildInfoCard(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(int count) {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.teal,
            AppColors.tealLight,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Take care of yourself!',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  count == 0
                      ? 'Add your medicines to start your schedule.'
                      : 'You have $count medicines in your schedule.',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'Daily Health Routine',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 76,
            width: 76,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.17),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.medication_rounded,
              color: AppColors.white,
              size: 43,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicineCard(
      DocumentSnapshot<Map<String, dynamic>> medicine,
      ) {
    final data = medicine.data() ?? {};

    final name = data['name']?.toString() ?? 'Medicine';
    final dosage = data['dosage']?.toString() ?? '';
    final time = data['time']?.toString() ?? '';
    final food = data['foodTiming']?.toString() ?? 'Anytime';

    final lastActionAt = data['lastActionAt'];

    final takenToday = data['lastAction'] == 'Taken' &&
        lastActionAt is Timestamp &&
        DateUtils.isSameDay(
          lastActionAt.toDate(),
          DateTime.now(),
        );

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 49,
                width: 49,
                decoration: BoxDecoration(
                  color: AppColors.aqua,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.medication_outlined,
                  color: AppColors.teal,
                  size: 27,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dosage,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.textSecondary,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    _openMedicineForm(medicine: medicine);
                  } else if (value == 'delete') {
                    _deleteMedicine(medicine);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit Medicine'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete Medicine'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Divider(
            height: 1,
            color: AppColors.dividerSoft,
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.access_time,
                color: AppColors.teal,
                size: 18,
              ),
              const SizedBox(width: 7),
              Text(
                _formatTime(time),
                style: const TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.restaurant_outlined,
                color: AppColors.textSecondary,
                size: 17,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  food,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            height: 43,
            child: ElevatedButton.icon(
              onPressed: takenToday ? null : () => _markTaken(medicine),
              icon: Icon(
                takenToday ? Icons.check_circle : Icons.check,
                size: 18,
              ),
              label: Text(
                takenToday ? 'Taken Today' : 'Mark as Taken',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                takenToday ? AppColors.green : AppColors.teal,
                foregroundColor:
                takenToday ? AppColors.teal : AppColors.white,
                disabledBackgroundColor: AppColors.green,
                disabledForegroundColor: AppColors.teal,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 35,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: AppColors.aqua,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.medication_outlined,
              color: AppColors.teal,
              size: 38,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'No Medicines Added',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Add your medicine details to create your daily reminder schedule.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.notifications_active_outlined,
            color: AppColors.teal,
          ),
          SizedBox(width: 11),
          Expanded(
            child: Text(
              'Daily reminders are scheduled on this device when notification and exact alarm permissions are available. Keep notifications enabled so you do not miss a dose.',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(String value) {
    try {
      final parts = value.split(':');

      if (parts.length != 2) return value;

      final time = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );

      return time.format(context);
    } catch (_) {
      return value;
    }
  }
}

// Separate medicine form widget.
class _MedicineFormSheet extends StatefulWidget {
  final String initialName;
  final String initialDosage;
  final TimeOfDay initialTime;
  final String initialFoodTiming;
  final bool isEditing;

  final Future<void> Function(
      String name,
      String dosage,
      TimeOfDay time,
      String foodTiming,
      ) onSave;

  const _MedicineFormSheet({
    required this.initialName,
    required this.initialDosage,
    required this.initialTime,
    required this.initialFoodTiming,
    required this.isEditing,
    required this.onSave,
  });

  @override
  State<_MedicineFormSheet> createState() =>
      _MedicineFormSheetState();
}

class _MedicineFormSheetState extends State<_MedicineFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _dosageController;

  late TimeOfDay _selectedTime;
  late String _foodTiming;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.initialName,
    );

    _dosageController = TextEditingController(
      text: widget.initialDosage,
    );

    _selectedTime = widget.initialTime;
    _foodTiming = widget.initialFoodTiming;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(
      String hint,
      IconData icon,
      ) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: AppColors.teal,
        size: 21,
      ),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.teal,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.navy,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_saving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);

    try {
      await widget.onSave(
        _nameController.text.trim(),
        _dosageController.text.trim(),
        _selectedTime,
        _foodTiming,
      );

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (e, stackTrace) {
      debugPrint('Medicine save error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() => _saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save medicine: $e'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          22,
          24,
          22,
          24,
        ),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    height: 5,
                    width: 42,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  widget.isEditing ? 'Edit Medicine' : 'Add Medicine',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Set your medicine details and daily reminder.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),

                // Medicine name.
                _fieldLabel('Medicine Name'),
                TextFormField(
                  controller: _nameController,
                  enabled: !_saving,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(
                    'e.g. Biotin',
                    Icons.medication_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter medicine name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 17),

                // Dosage.
                _fieldLabel('Dosage / Amount'),
                TextFormField(
                  controller: _dosageController,
                  enabled: !_saving,
                  decoration: _inputDecoration(
                    'e.g. 1 tablet, 5 ml',
                    Icons.local_hospital_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter dosage';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 17),

                // Reminder time.
                _fieldLabel('Reminder Time'),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _saving
                      ? null
                      : () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: _selectedTime,
                    );

                    if (picked != null && mounted) {
                      setState(() {
                        _selectedTime = picked;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 17,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.mint.withValues(alpha: 0.7),
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _selectedTime.format(context),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.teal,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 17),

                // Food timing.
                _fieldLabel('Before / After Food'),
                DropdownButtonFormField<String>(
                  value: _foodTiming,
                  decoration: _inputDecoration(
                    'Select food timing',
                    Icons.restaurant_outlined,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Before Food',
                      child: Text('Before Food'),
                    ),
                    DropdownMenuItem(
                      value: 'After Food',
                      child: Text('After Food'),
                    ),
                    DropdownMenuItem(
                      value: 'With Food',
                      child: Text('With Food'),
                    ),
                    DropdownMenuItem(
                      value: 'Anytime',
                      child: Text('Anytime'),
                    ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) {
                    if (value != null) {
                      setState(() {
                        _foodTiming = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 25),

                // Submit button.
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      foregroundColor: AppColors.white,
                      disabledBackgroundColor:
                      AppColors.teal.withValues(alpha: 0.65),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                      height: 23,
                      width: 23,
                      child: CircularProgressIndicator(
                        color: AppColors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                        : Text(
                      widget.isEditing
                          ? 'Save Changes'
                          : 'Add Medicine',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

const Color medicineTeal = Color(0xFF087E8B);
const Color medicineNavy = Color(0xFF102A43);
const Color medicineMint = Color(0xFF65BFA9);
const Color medicineBackground = Color(0xFFF6F9FC);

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

  CollectionReference<Map<String, dynamic>> get _medicineCollection =>
      _firestore.collection('medicines');

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    try {
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

      const androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

      const settings = InitializationSettings(
        android: androidSettings,
      );

      await _notifications.initialize(settings: settings);

      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      await androidPlugin?.requestNotificationsPermission();

      if (mounted) {
        setState(() => _notificationsReady = true);
      }
    } catch (e) {
      debugPrint('Notification initialization error: $e');
    }
  }

  Future<void> _scheduleReminder({
    required String id,
    required String medicineName,
    required String dosage,
    required TimeOfDay time,
  }) async {
    if (!_notificationsReady) {
      await _initializeNotifications();
    }

    if (!_notificationsReady) {
      throw Exception('Notification permission/setup is not ready.');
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

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final notificationId =
    int.parse(id.substring(id.length - 9));

    await _notifications.zonedSchedule(
      id: notificationId,
      title: 'Time to Take Your Medicine!',
      body: '$medicineName - $dosage. Please take your medicine.',
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'medicine_reminders',
          'Medicine Reminders',
          channelDescription:
          'Daily reminders for your medicines',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode:
      AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _cancelReminder(String id) async {
    final notificationId = int.parse(id.substring(id.length - 9));
    await _notifications.cancel(id: notificationId);
  }

  Future<void> _openMedicineForm({
    DocumentSnapshot<Map<String, dynamic>>? medicine,
  }) async {
    final nameController = TextEditingController(
      text: medicine?.data()?['name'] ?? '',
    );

    final dosageController = TextEditingController(
      text: medicine?.data()?['dosage'] ?? '',
    );

    TimeOfDay selectedTime = const TimeOfDay(
      hour: 9,
      minute: 0,
    );

    final existingTime = medicine?.data()?['time'] as String?;

    if (existingTime != null) {
      final parts = existingTime.split(':');
      selectedTime = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }

    String foodTiming =
        medicine?.data()?['foodTiming'] ?? 'After Food';

    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        bool saving = false;

        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.only(
                left: 22,
                right: 22,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          height: 5,
                          width: 42,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        medicine == null
                            ? 'Add Medicine'
                            : 'Edit Medicine',
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: medicineNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Set your medicine details and daily reminder.',
                        style: TextStyle(color: Colors.blueGrey),
                      ),
                      const SizedBox(height: 22),

                      _fieldLabel('Medicine Name'),
                      TextFormField(
                        controller: nameController,
                        decoration: _inputDecoration(
                          'e.g. Biotin',
                          Icons.medication_outlined,
                        ),
                        validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Enter medicine name'
                            : null,
                      ),
                      const SizedBox(height: 17),

                      _fieldLabel('Dosage / Amount'),
                      TextFormField(
                        controller: dosageController,
                        decoration: _inputDecoration(
                          'e.g. 1 tablet, 5 ml',
                          Icons.local_hospital_outlined,
                        ),
                        validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Enter dosage'
                            : null,
                      ),
                      const SizedBox(height: 17),

                      _fieldLabel('Reminder Time'),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: selectedTime,
                          );

                          if (picked != null) {
                            setSheetState(() {
                              selectedTime = picked;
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
                              color: medicineMint.withValues(alpha: 0.7),
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                color: medicineTeal,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                selectedTime.format(context),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: medicineNavy,
                                ),
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                color: medicineTeal,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 17),

                      _fieldLabel('Before / After Food'),
                      DropdownButtonFormField<String>(
                        value: foodTiming,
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
                        onChanged: (value) {
                          if (value != null) {
                            setSheetState(() {
                              foodTiming = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: saving
                              ? null
                              : () async {
                            if (!formKey.currentState!.validate()) {
                              return;
                            }

                            setSheetState(() => saving = true);

                            try {
                              final user = _auth.currentUser;

                              if (user == null) {
                                throw Exception(
                                  'Please login first.',
                                );
                              }

                              final oldId = medicine?.id;

                              final id = oldId ??
                                  DateTime.now()
                                      .microsecondsSinceEpoch
                                      .toString();

                              final timeString =
                                  '${selectedTime.hour.toString().padLeft(2, '0')}:'
                                  '${selectedTime.minute.toString().padLeft(2, '0')}';

                              final data = {
                                'userId': user.uid,
                                'name': nameController.text.trim(),
                                'dosage': dosageController.text.trim(),
                                'time': timeString,
                                'foodTiming': foodTiming,
                                'repeat': 'Daily',
                                'updatedAt':
                                FieldValue.serverTimestamp(),
                              };

                              if (oldId == null) {
                                data['createdAt'] =
                                    FieldValue.serverTimestamp();
                              } else {
                                await _cancelReminder(oldId);
                              }

                              await _medicineCollection
                                  .doc(id)
                                  .set(data, SetOptions(merge: true));

                              await _scheduleReminder(
                                id: id,
                                medicineName:
                                nameController.text.trim(),
                                dosage: dosageController.text.trim(),
                                time: selectedTime,
                              );

                              if (sheetContext.mounted) {
                                Navigator.pop(sheetContext);
                              }

                              if (mounted) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      oldId == null
                                          ? 'Medicine added and daily reminder scheduled!'
                                          : 'Medicine updated successfully!',
                                    ),
                                    backgroundColor: medicineTeal,
                                  ),
                                );
                              }
                            } catch (e) {
                              setSheetState(() => saving = false);

                              if (mounted) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text('Error: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: medicineTeal,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: saving
                              ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                              : Text(
                            medicine == null
                                ? 'Add Medicine'
                                : 'Save Changes',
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
            );
          },
        );
      },
    );

    nameController.dispose();
    dosageController.dispose();
  }

  Future<void> _markTaken(
      DocumentSnapshot<Map<String, dynamic>> medicine,
      ) async {
    try {
      await medicine.reference.update({
        'lastAction': 'Taken',
        'lastActionAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medicine marked as taken!'),
            backgroundColor: medicineTeal,
          ),
        );
      }
    } catch (e) {
      debugPrint('Taken update error: $e');
    }
  }

  Future<void> _deleteMedicine(
      DocumentSnapshot<Map<String, dynamic>> medicine,
      ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Medicine?'),
        content: Text(
          'Remove ${medicine.data()?['name'] ?? 'this medicine'} '
              'and cancel its reminder?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _cancelReminder(medicine.id);
      await medicine.reference.delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medicine deleted successfully.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete medicine: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login to manage your medicines.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: medicineBackground,
      appBar: AppBar(
        backgroundColor: medicineBackground,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Medicine Reminder',
          style: TextStyle(
            color: medicineNavy,
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
        iconTheme: const IconThemeData(color: medicineNavy),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openMedicineForm(),
        backgroundColor: medicineTeal,
        foregroundColor: Colors.white,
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
            return const Center(
              child: Text('Unable to load medicines. Please try again.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: medicineTeal),
            );
          }

          final medicines = snapshot.data?.docs ?? [];

          medicines.sort((a, b) {
            final first = a.data()['time'] ?? '';
            final second = b.data()['time'] ?? '';
            return first.compareTo(second);
          });

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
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
                      color: medicineNavy,
                    ),
                  ),
                  Text(
                    '${medicines.length} medicines',
                    style: const TextStyle(
                      color: medicineTeal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (medicines.isEmpty)
                _buildEmptyState()
              else
                ...medicines.map(_buildMedicineCard),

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
          colors: [medicineTeal, Color(0xFF159D9A)],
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
                    color: Colors.white,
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
                    color: Colors.white,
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
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'Daily Health Routine',
                    style: TextStyle(
                      color: Colors.white,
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
              color: Colors.white.withValues(alpha: 0.17),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.medication_rounded,
              color: Colors.white,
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
    final data = medicine.data()!;
    final name = data['name'] ?? 'Medicine';
    final dosage = data['dosage'] ?? '';
    final time = data['time'] ?? '';
    final food = data['foodTiming'] ?? 'Anytime';
    final takenToday = data['lastAction'] == 'Taken' &&
        data['lastActionAt'] is Timestamp &&
        DateTime.now().difference(
          (data['lastActionAt'] as Timestamp).toDate(),
        ).inHours <
            24;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE6EFF1)),
        boxShadow: [
          BoxShadow(
            color: medicineNavy.withValues(alpha: 0.035),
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
                  color: const Color(0xFFDDF4F5),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.medication_outlined,
                  color: medicineTeal,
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
                        color: medicineNavy,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dosage,
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.blueGrey,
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
          const Divider(height: 1, color: Color(0xFFEAF0F2)),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.access_time,
                color: medicineTeal,
                size: 18,
              ),
              const SizedBox(width: 7),
              Text(
                _formatTime(time),
                style: const TextStyle(
                  color: medicineNavy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.restaurant_outlined,
                color: Colors.blueGrey.shade400,
                size: 17,
              ),
              const SizedBox(width: 5),
              Text(
                food,
                style: const TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            height: 43,
            child: ElevatedButton.icon(
              onPressed: takenToday
                  ? null
                  : () => _markTaken(medicine),
              icon: Icon(
                takenToday
                    ? Icons.check_circle
                    : Icons.check,
                size: 18,
              ),
              label: Text(
                takenToday ? 'Taken Today' : 'Mark as Taken',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: takenToday
                    ? const Color(0xFFE8F7F2)
                    : medicineTeal,
                foregroundColor:
                takenToday ? medicineTeal : Colors.white,
                disabledBackgroundColor: const Color(0xFFE8F7F2),
                disabledForegroundColor: medicineTeal,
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: Color(0xFFDDF4F5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.medication_outlined,
              color: medicineTeal,
              size: 38,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'No Medicines Added',
            style: TextStyle(
              color: medicineNavy,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Add your medicine details to create your daily reminder schedule.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.blueGrey,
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
        color: const Color(0xFFE8F7F2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.notifications_active_outlined,
            color: medicineTeal,
          ),
          SizedBox(width: 11),
          Expanded(
            child: Text(
              'Your reminders are scheduled on this device. '
                  'Keep notifications enabled so you do not miss a dose.',
              style: TextStyle(
                color: medicineNavy,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: medicineNavy,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
      String hint,
      IconData icon,
      ) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: medicineTeal, size: 21),
      filled: true,
      fillColor: const Color(0xFFFAFCFD),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCE9EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCE9EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: medicineTeal,
          width: 1.5,
        ),
      ),
    );
  }

  String _formatTime(String value) {
    try {
      final parts = value.split(':');
      final time = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );

      final now = DateTime.now();
      return time.format(context);
    } catch (_) {
      return value;
    }
  }
}

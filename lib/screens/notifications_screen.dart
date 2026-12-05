
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

const Color notificationNavy = Color(0xFF102A43);
const Color notificationTeal = Color(0xFF087E8B);
const Color notificationBackground = Color(0xFFF6F9FC);
const Color notificationMint = Color(0xFFEAF6F6);
const Color notificationText = Color(0xFF526E85);

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => FirebaseAuth.instance.currentUser;

  CollectionReference<Map<String, dynamic>> get notificationCollection =>
      _firestore.collection('notifications');

  String selectedFilter = 'All';

  int _unreadCount(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
      ) {
    return docs.where((doc) => doc.data()['read'] != true).length;
  }

  IconData _getNotificationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'appointment':
      case 'appointment reminder':
      case 'appointment confirmed':
      case 'appointment cancelled':
      case 'appointment approved':
        return Icons.calendar_month_rounded;

      case 'medical record':
      case 'medical record updated':
        return Icons.folder_open_rounded;

      case 'health tip':
        return Icons.favorite_rounded;

      case 'medicine':
      case 'medicine reminder':
        return Icons.medication_rounded;

      case 'welcome':
        return Icons.health_and_safety_rounded;

      default:
        return Icons.notifications_active_rounded;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type.toLowerCase()) {
      case 'appointment':
      case 'appointment reminder':
      case 'appointment confirmed':
      case 'appointment approved':
        return const Color(0xFFE5F2F8);

      case 'appointment cancelled':
        return const Color(0xFFFFEEEE);

      case 'medical record':
      case 'medical record updated':
        return const Color(0xFFEAF6F6);

      case 'health tip':
        return const Color(0xFFFFF1E9);

      case 'medicine':
      case 'medicine reminder':
        return const Color(0xFFEAF7EE);

      default:
        return const Color(0xFFEAF0F7);
    }
  }

  String _formatTime(dynamic timestamp) {
    if (timestamp == null) return 'Recently';

    DateTime? date;

    if (timestamp is Timestamp) {
      date = timestamp.toDate();
    } else if (timestamp is DateTime) {
      date = timestamp;
    }

    if (date == null) return 'Recently';

    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.isNegative) {
      return 'Just now';
    }

    if (difference.inMinutes < 1) return 'Just now';

    if (difference.inHours < 1) {
      return '${difference.inMinutes} min ago';
    }

    if (difference.inDays < 1) {
      return '${difference.inHours} hours ago';
    }

    if (difference.inDays == 1) return 'Yesterday';

    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> _markAsRead(
      String notificationId,
      bool isRead,
      ) async {
    if (isRead) return;

    try {
      await notificationCollection.doc(notificationId).update({
        'read': true,
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update notification.'),
        ),
      );
    }
  }

  Future<void> _markAllAsRead(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
      ) async {
    final unreadDocs = docs.where((doc) {
      return doc.data()['read'] != true;
    }).toList();

    if (unreadDocs.isEmpty) return;

    try {
      // Firestore batch supports a maximum of 500 operations.
      for (var i = 0; i < unreadDocs.length; i += 450) {
        final batch = _firestore.batch();
        final end = (i + 450 < unreadDocs.length)
            ? i + 450
            : unreadDocs.length;

        for (var j = i; j < end; j++) {
          batch.update(unreadDocs[j].reference, {'read': true});
        }

        await batch.commit();
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All notifications marked as read'),
          backgroundColor: notificationTeal,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not mark all notifications as read.'),
        ),
      );
    }
  }

  Future<void> _deleteNotification(
      String notificationId,
      Map<String, dynamic> item,
      ) async {
    final user = currentUser;
    if (user == null) return;

    final document = notificationCollection.doc(notificationId);

    try {
      await document.delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Notification deleted'),
          backgroundColor: notificationNavy,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'UNDO',
            textColor: Colors.white,
            onPressed: () async {
              try {
                // Restore the notification only for its original user.
                await document.set(item);
              } catch (e) {
                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not restore notification.'),
                  ),
                );
              }
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not delete notification.'),
        ),
      );
    }
  }

  void _showNotificationDetails(
      String notificationId,
      Map<String, dynamic> item,
      ) {
    final isRead = item['read'] == true;

    _markAsRead(notificationId, isRead);

    final title = item['title']?.toString() ?? 'Notification';
    final message = item['message']?.toString() ??
        'No notification details available.';
    final type = item['type']?.toString() ?? 'general';

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: _getNotificationColor(type),
                child: Icon(
                  _getNotificationIcon(type),
                  color: notificationTeal,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  color: notificationNavy,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: const TextStyle(
              color: notificationText,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Close',
                style: TextStyle(
                  color: notificationTeal,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(int total, int unread) {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            notificationTeal,
            Color(0xFF116B79),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: notificationTeal.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stay Updated!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$total total notifications',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                '$unread',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Unread',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(
      String label,
      int count,
      ) {
    final isSelected = selectedFilter == label;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = label;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? notificationTeal : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? notificationTeal
                  : const Color(0xFFE1EAF0),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : notificationNavy,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.2)
                      : notificationMint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: isSelected ? Colors.white : notificationTeal,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
      QueryDocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final item = document.data();

    final isRead = item['read'] == true;
    final title = item['title']?.toString() ?? 'Notification';
    final message = item['message']?.toString() ?? '';
    final type = item['type']?.toString() ?? '';
    final time = _formatTime(item['createdAt']);

    return Dismissible(
      key: ValueKey(document.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 27,
        ),
      ),
      onDismissed: (_) {
        _deleteNotification(document.id, item);
      },
      child: Card(
        elevation: isRead ? 0 : 1,
        shadowColor: notificationTeal.withValues(alpha: 0.08),
        color: isRead ? Colors.white : notificationMint,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isRead
                ? const Color(0xFFE8EEF3)
                : notificationTeal.withValues(alpha: 0.15),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            _showNotificationDetails(document.id, item);
          },
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _getNotificationColor(type),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    _getNotificationIcon(type),
                    color: notificationTeal,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: notificationNavy,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (!isRead) ...[
                            const SizedBox(width: 8),
                            Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: notificationTeal,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: notificationText,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 13,
                            color: notificationTeal,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            time,
                            style: const TextStyle(
                              color: notificationTeal,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          if (!isRead)
                            const Text(
                              'NEW',
                              style: TextStyle(
                                color: notificationTeal,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.6,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isUnreadFilter = selectedFilter == 'Unread';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 105,
              height: 105,
              decoration: const BoxDecoration(
                color: notificationMint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isUnreadFilter
                    ? Icons.mark_email_read_rounded
                    : Icons.notifications_off_outlined,
                size: 48,
                color: notificationTeal,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isUnreadFilter
                  ? 'All Caught Up!'
                  : 'No Notifications Yet',
              style: const TextStyle(
                color: notificationNavy,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isUnreadFilter
                  ? 'You have no unread notifications.'
                  : 'Your important updates will appear here.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: notificationText,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: notificationBackground,
        appBar: AppBar(
          backgroundColor: notificationBackground,
          elevation: 0,
          title: const Text(
            'Notifications',
            style: TextStyle(
              color: notificationNavy,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: const Center(
          child: Text('Please login to view notifications.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: notificationBackground,
      appBar: AppBar(
        backgroundColor: notificationBackground,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: notificationNavy,
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: notificationCollection
            .where('userId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 55,
                      color: notificationTeal,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Unable to Load Notifications',
                      style: TextStyle(
                        color: notificationNavy,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: notificationText,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton.icon(
                      onPressed: () => setState(() {}),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Try Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: notificationTeal,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: notificationTeal,
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];
          final unreadCount = _unreadCount(docs);

          final sortedDocs = [...docs];

          sortedDocs.sort((a, b) {
            final aTime = a.data()['createdAt'];
            final bTime = b.data()['createdAt'];

            final aDate = aTime is Timestamp
                ? aTime.toDate()
                : DateTime(2000);

            final bDate = bTime is Timestamp
                ? bTime.toDate()
                : DateTime(2000);

            return bDate.compareTo(aDate);
          });

          final filteredDocs = selectedFilter == 'Unread'
              ? sortedDocs.where((doc) {
            return doc.data()['read'] != true;
          }).toList()
              : sortedDocs;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(docs.length, unreadCount),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Your Updates',
                        style: TextStyle(
                          color: notificationNavy,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (unreadCount > 0)
                      TextButton.icon(
                        onPressed: () => _markAllAsRead(docs),
                        icon: const Icon(
                          Icons.done_all_rounded,
                          size: 17,
                        ),
                        label: const Text('Mark all read'),
                        style: TextButton.styleFrom(
                          foregroundColor: notificationTeal,
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 15),
                child: Row(
                  children: [
                    _buildFilterButton('All', docs.length),
                    const SizedBox(width: 10),
                    _buildFilterButton('Unread', unreadCount),
                  ],
                ),
              ),

              Expanded(
                child: filteredDocs.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    return _buildNotificationCard(
                      filteredDocs[index],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

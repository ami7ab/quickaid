import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_colors.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  late Future<List<Map<String, dynamic>>> notificationsFuture;

  @override
  void initState() {
    super.initState();
    notificationsFuture = fetchNotifications();
  }

  Future<List<Map<String, dynamic>>> fetchNotifications() async {
    final currentUserId = Supabase.instance.client.auth.currentUser?.id;

    final data = await Supabase.instance.client
        .from('notifications')
        .select('*, sos_alerts(*)')
        .neq('sender_id', currentUserId ?? '')
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> refreshNotifications() async {
    setState(() {
      notificationsFuture = fetchNotifications();
    });
  }

  Future<void> markRead(String id) async {
    await Supabase.instance.client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', id);

    await refreshNotifications();
  }

  Future<void> makeCall(String? phone) async {
    if (phone == null || phone.trim().isEmpty) {
      debugPrint('Phone number missing');
      return;
    }

    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');

    if (cleanPhone.isEmpty || cleanPhone.toLowerCase() == 'notfound') {
      debugPrint('Invalid phone number: $phone');
      return;
    }

    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: cleanPhone,
    );

    try {
      final launched = await launchUrl(
        phoneUri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        debugPrint('Could not open phone dialer: $phoneUri');
      }
    } catch (e) {
      debugPrint('Call error: $e');
    }
  }

  void showCallPopup({
    required String name,
    required String? phone,
  }) {
    final hasPhone = phone != null &&
        phone.trim().isNotEmpty &&
        phone.trim().toLowerCase() != 'not found';

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            'Call $name?',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.darkNavy,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Text(
            hasPhone
                ? 'Do you want to call this user now?\n\nPhone: $phone'
                : 'No phone number found for this user.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.mutedGray,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: hasPhone
                          ? () async {
                        Navigator.pop(context);
                        await makeCall(phone);
                      }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2A9D8F),
                        disabledBackgroundColor: Colors.grey.shade300,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Call',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Notifications',
                      style: TextStyle(
                        color: AppColors.darkNavy,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: notificationsFuture,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final notifications = snapshot.data!;

                    if (notifications.isEmpty) {
                      return const Center(
                        child: Text(
                          'No notifications yet.',
                          style: TextStyle(
                            color: AppColors.mutedGray,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: refreshNotifications,
                      child: ListView.builder(
                        itemCount: notifications.length,
                        itemBuilder: (context, index) {
                          final item = notifications[index];
                          final sosRaw = item['sos_alerts'];

                          final sos = sosRaw == null
                              ? <String, dynamic>{}
                              : Map<String, dynamic>.from(sosRaw);

                          return _NotificationCard(
                            notification: item,
                            sos: sos,
                            onMarkRead: () =>
                                markRead(item['id'].toString()),
                            onCall: () {
                              showCallPopup(
                                name: sos['user_name'] ?? 'QuickAid User',
                                phone: sos['user_phone'],
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatefulWidget {
  final Map<String, dynamic> notification;
  final Map<String, dynamic> sos;
  final VoidCallback onMarkRead;
  final VoidCallback onCall;

  const _NotificationCard({
    required this.notification,
    required this.sos,
    required this.onMarkRead,
    required this.onCall,
  });

  @override
  State<_NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<_NotificationCard> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final isRead = widget.notification['is_read'] == true;
    final sos = widget.sos;

    final name = sos['user_name'] ?? 'QuickAid User';
    final blood = sos['blood_group'] ?? 'Not found';
    final emergency = sos['emergency_title'] ?? 'Emergency Report';
    final phone = sos['user_phone'] ?? 'Not found';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isRead
                      ? const Color(0xFFE9EEF0)
                      : const Color(0xFFFFE5E7),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.notifications_active_outlined,
                  color: isRead
                      ? AppColors.mutedGray
                      : const Color(0xFFD92332),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.notification['title'] ?? 'SOS Alert',
                  style: TextStyle(
                    color: AppColors.darkNavy,
                    fontSize: 16,
                    fontWeight: isRead ? FontWeight.w700 : FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              widget.notification['body'] ?? 'Respond & View Details',
              style: const TextStyle(
                color: AppColors.mutedGray,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  expanded = !expanded;
                });

                if (!isRead) {
                  widget.onMarkRead();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sageGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                expanded ? 'Hide Details' : 'Respond & View Details',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F9F8),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFE2E8E6),
                ),
              ),
              child: Column(
                children: [
                  _DetailRow(label: 'NAME', value: name),
                  _DetailRow(label: 'BLOOD GROUP', value: blood),
                  _DetailRow(label: 'EMERGENCY', value: emergency),
                  _DetailRow(label: 'PHONE', value: phone),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: widget.onCall,
                      icon: const Icon(
                        Icons.phone_rounded,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Call Sender',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2A9D8F),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState:
            expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.mutedGray,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.darkNavy,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
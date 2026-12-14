import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_theme.dart';

class NotificationItem {
  final String title;
  final String description;
  final String time;
  final IconData icon;
  final bool isRead;

  NotificationItem({
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
    this.isRead = false,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<NotificationItem> _notifications = [
    NotificationItem(
      title: 'New Sourdough Tip from Aria!',
      description:
          'Aria Henderson updated her Bulk Fermentation step guide. Check it out!',
      time: '2 hrs ago',
      icon: Icons.chat_bubble_outline,
      isRead: false,
    ),
    NotificationItem(
      title: 'Avocado Bowl is trending!',
      description:
          'Your saved Avocado Power Bowl recipe has reached 500+ likes today.',
      time: '5 hrs ago',
      icon: Icons.trending_up,
      isRead: false,
    ),
    NotificationItem(
      title: 'Chef AI Premium Discount!',
      description:
          'Get 40% OFF the annual ScanDish Pro plan using code SCAN40.',
      time: '1 day ago',
      icon: Icons.workspace_premium,
      isRead: true,
    ),
    NotificationItem(
      title: 'Welcome to ScanDish!',
      description:
          'Ready to scan? Point your camera at any ingredients on your kitchen counter.',
      time: '3 days ago',
      icon: Icons.restaurant,
      isRead: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        leading: IconButton(
          tooltip: 'Go back',
          icon: Icon(Icons.arrow_back, color: context.appColors.primaryTeal),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                for (int i = 0; i < _notifications.length; i++) {
                  _notifications[i] = NotificationItem(
                    title: _notifications[i].title,
                    description: _notifications[i].description,
                    time: _notifications[i].time,
                    icon: _notifications[i].icon,
                    isRead: true,
                  );
                }
              });
            },
            child: Text(
              'Mark all read',
              style: TextStyle(
                color: context.appColors.primaryTeal,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 64,
                    color: context.appColors.outlineVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No notifications yet',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: context.appColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 12.0,
              ),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final item = _notifications[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12.0),
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: item.isRead
                        ? context.appColors.surfaceContainerLowest
                        : context.appColors.primaryTeal.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: item.isRead
                          ? Colors.transparent
                          : context.appColors.primaryTeal.withValues(
                              alpha: 0.1,
                            ),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: item.isRead
                              ? context.appColors.surfaceContainerLow
                              : context.appColors.primaryTeal.withValues(
                                  alpha: 0.1,
                                ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item.icon,
                          color: item.isRead
                              ? context.appColors.textSecondary
                              : context.appColors.primaryTeal,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: GoogleFonts.nunito(
                                      fontWeight: item.isRead
                                          ? FontWeight.w600
                                          : FontWeight.w800,
                                      fontSize: 14,
                                      color: context.appColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  item.time,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: context.appColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.description,
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                color: context.appColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

import 'package:customer/data/models/notification_model.dart';
import 'package:flutter/material.dart';

class NotificationDetailsScreen extends StatelessWidget {
  final AppNotification notification;

  const NotificationDetailsScreen({required this.notification});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          'تفاصيل الإشعار',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.black.withOpacity(0.9),
                Colors.grey[900]!.withOpacity(0.8),
              ],
            ),
          ),
        ),
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black,
              Colors.grey[900]!,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notification Header
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _getNotificationColor(notification.type).withOpacity(0.2),
                              boxShadow: [
                                BoxShadow(
                                  color: _getNotificationColor(notification.type).withOpacity(0.3),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Center(
                              child: _getNotificationIcon(notification.type),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  notification.title,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.access_time, size: 16, color: Colors.grey[400]),
                                    SizedBox(width: 4),
                                    Text(
                                      _formatDateTime(notification.createdAt),
                                      style: TextStyle(
                                        color: Colors.grey[400],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[800]!.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.05)),
                        ),
                        child: Text(
                          notification.body,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[300],
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24),

              // Notification Details
              if (_hasDetails(notification))
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: Colors.blue[300],
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'تفاصيل الإشعار',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        ..._buildDetailItems(notification),
                      ],
                    ),
                  ),
                ),

              // Action Buttons
              if (_hasActions(notification))
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 2,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.bolt_rounded,
                                  color: Colors.orange[300],
                                  size: 24,
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'الإجراءات السريعة',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            ..._buildActionButtons(context),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getNotificationIcon(String type) {
    IconData icon;
    Color color = _getNotificationColor(type);

    switch (type) {
      case 'order_new':
        icon = Icons.shopping_bag_outlined;
        break;
      case 'order_status':
        icon = Icons.autorenew_rounded;
        break;
      case 'order_assigned':
        icon = Icons.delivery_dining_rounded;
        break;
      case 'payment_pending':
        icon = Icons.payments_outlined;
        break;
      case 'payment_verified':
        icon = Icons.verified_rounded;
        break;
      case 'chat_message':
        icon = Icons.forum_outlined;
        break;
      case 'incoming_call':
        icon = Icons.phone_in_talk_rounded;
        break;
      case 'profile_approved':
        icon = Icons.verified_user_rounded;
        break;
      case 'profile_rejected':
        icon = Icons.warning_amber_rounded;
        break;
      case 'new_offer':
        icon = Icons.local_offer_outlined;
        break;
      case 'special_discount':
        icon = Icons.discount_rounded;
        break;
      case 'system':
        icon = Icons.notifications_active_rounded;
        break;
      default:
        icon = Icons.notifications_none_rounded;
    }

    return Icon(icon, color: color, size: 32);
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'order_new':
        return Colors.orange[300]!;
      case 'order_status':
        return Colors.blue[300]!;
      case 'order_assigned':
        return Colors.green[300]!;
      case 'payment_pending':
        return Colors.amber[300]!;
      case 'payment_verified':
        return Colors.green[400]!;
      case 'chat_message':
        return Colors.purple[300]!;
      case 'incoming_call':
        return Colors.teal[300]!;
      case 'profile_approved':
        return Colors.lightGreen[300]!;
      case 'profile_rejected':
        return Colors.red[300]!;
      case 'new_offer':
        return Colors.pink[300]!;
      case 'special_discount':
        return Colors.deepOrange[300]!;
      case 'system':
        return Colors.cyan[300]!;
      default:
        return Colors.grey[400]!;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final notificationDay = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (notificationDay == today) {
      return 'اليوم - ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (notificationDay == today.subtract(Duration(days: 1))) {
      return 'أمس - ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} - ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }

  bool _hasDetails(AppNotification notification) {
    return notification.data.amount! > 0 ||
        notification.data.orderId != null ||
        notification.data.driverId != null ||
        notification.data.customerId != null ||
        notification.data.chatId != null ||
        notification.data.callId != null;
  }

  List<Widget> _buildDetailItems(AppNotification notification) {
    final List<Widget> items = [];

    if (notification.data.orderId != null) {
      items.add(_buildDetailItem('📦', 'رقم الطلب', notification.data.orderId!));
    }
    if (notification.data.driverId != null) {
      items.add(_buildDetailItem('👤', 'معرف السائق', notification.data.driverId!));
    }
    if (notification.data.customerId != null) {
      items.add(_buildDetailItem('👥', 'معرف العميل', notification.data.customerId!));
    }
    if (notification.data.chatId != null) {
      items.add(_buildDetailItem('💬', 'معرف المحادثة', notification.data.chatId!));
    }
    if (notification.data.callId != null) {
      items.add(_buildDetailItem('📞', 'معرف المكالمة', notification.data.callId!));
    }
    if (notification.data.amount! > 0) {
      items.add(_buildDetailItem('💰', 'المبلغ', '${notification.data.amount} ر.س'));
    }
    if (notification.data.code != null) {
      items.add(_buildDetailItem('🔢', 'الكود', notification.data.code!));
    }

    return items;
  }

  Widget _buildDetailItem(String emoji, String label, String value) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[800]!.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.1),
            ),
            child: Center(
              child: Text(
                emoji,
                style: TextStyle(fontSize: 20),
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _hasActions(AppNotification notification) {
    return notification.routing.screen.isNotEmpty;
  }

  List<Widget> _buildActionButtons(BuildContext context) {
    final List<Widget> buttons = [];
    final params = notification.routing.params;

    switch (notification.routing.screen) {
      case 'OrderDetails':
        buttons.addAll([
          _buildActionButton(
            context: context,
            icon: Icons.remove_red_eye_outlined,
            label: 'عرض تفاصيل الطلب',
            color: Colors.blue[300]!,
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/order-details',
                arguments: {
                  'orderId': params['orderId'],
                  'orderType': params['orderType'] ?? 'normal',
                },
              );
            },
          ),
          SizedBox(height: 12),
          _buildActionButton(
            context: context,
            icon: Icons.share_outlined,
            label: 'مشاركة الطلب',
            color: Colors.green[300]!,
            isOutlined: true,
            onPressed: () {
              // Implement share functionality
            },
          ),
        ]);
        break;

      case 'TrackOrder':
        buttons.add(
          _buildActionButton(
            context: context,
            icon: Icons.my_location_outlined,
            label: 'تتبع الطلب',
            color: Colors.orange[300]!,
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/track-order',
                arguments: {
                  'orderId': params['orderId'],
                  'orderType': params['orderType'] ?? 'normal',
                },
              );
            },
          ),
        );
        break;

      case 'ChatScreen':
        buttons.addAll([
          _buildActionButton(
            context: context,
            icon: Icons.chat_bubble_outline_rounded,
            label: 'فتح المحادثة',
            color: Colors.purple[300]!,
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/chat',
                arguments: {
                  'orderId': params['orderId'],
                  'orderType': params['orderType'] ?? 'normal',
                },
              );
            },
          ),
          SizedBox(height: 12),
          _buildActionButton(
            context: context,
            icon: Icons.phone_outlined,
            label: 'الاتصال صوتياً',
            color: Colors.teal[300]!,
            isOutlined: true,
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/call',
                arguments: {
                  'chatId': params['chatId'],
                  'callType': 'audio',
                },
              );
            },
          ),
        ]);
        break;

      case 'PaymentReview':
        buttons.addAll([
          _buildActionButton(
            context: context,
            icon: Icons.receipt_long_outlined,
            label: 'مراجعة الدفع',
            color: Colors.amber[300]!,
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/payment-proof',
                arguments: {
                  'orderId': params['orderId'],
                  'orderType': params['orderType'] ?? 'normal',
                },
              );
            },
          ),
          SizedBox(height: 12),
          _buildActionButton(
            context: context,
            icon: Icons.download_outlined,
            label: 'تحميل الإيصال',
            color: Colors.cyan[300]!,
            isOutlined: true,
            onPressed: () {
              // Implement download functionality
            },
          ),
        ]);
        break;

      case 'CallScreen':
        buttons.add(
          _buildActionButton(
            context: context,
            icon: Icons.phone_in_talk_rounded,
            label: 'الاتصال الآن',
            color: Colors.green[400]!,
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/call',
                arguments: {
                  'callId': params['callId'],
                  'isIncoming': params['isIncoming'] ?? false,
                },
              );
            },
          ),
        );
        break;
    }

    return buttons;
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool isOutlined = false,
  }) {
    return isOutlined
        ? OutlinedButton.icon(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              minimumSize: Size(double.infinity, 56),
              backgroundColor: Colors.transparent,
              side: BorderSide(color: color),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
            icon: Icon(icon, color: color),
            label: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          )
        : ElevatedButton.icon(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 56),
              backgroundColor: color.withOpacity(0.9),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              elevation: 5,
              shadowColor: color.withOpacity(0.3),
            ),
            icon: Icon(icon),
            label: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
  }
}
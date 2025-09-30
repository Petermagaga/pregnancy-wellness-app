import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class NotificationsDropdown extends StatefulWidget {
  @override
  _NotificationsDropdownState createState() => _NotificationsDropdownState();
}

class _NotificationsDropdownState extends State<NotificationsDropdown> {
  List<dynamic> notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    try {
      final result = await AuthService().getNotifications();
      setState(() {
        notifications ;
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching notifications: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = notifications.where((n) => n["is_read"] == false).length;

    return PopupMenuButton<int>(
      icon: Stack(
        children: [
          Icon(Icons.notifications, size: 28),
          if (unreadCount > 0)
            Positioned(
              right: 0,
              child: CircleAvatar(
                radius: 8,
                backgroundColor: Colors.red,
                child: Text(
                  unreadCount.toString(),
                  style: TextStyle(fontSize: 10, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          child: isLoading
              ? Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...notifications.map((n) => ListTile(
                          title: Text(n["title"]),
                          subtitle: Text(n["message"]),
                          trailing: n["is_read"] == false
                              ? IconButton(
                                  icon: Icon(Icons.check, color: Colors.green),
                                  onPressed: () async {
                                    await AuthService().markAsRead(n["id"]);
                                    fetchNotifications();
                                  },
                                )
                              : null,
                        )),
                    Divider(),
                    TextButton(
                      onPressed: () async {
                        await AuthService().clearAllNotifications();
                        fetchNotifications();
                      },
                      child: Text("Clear All"),
                    )
                  ],
                ),
        ),
      ],
    );
  }
}

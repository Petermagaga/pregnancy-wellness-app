import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pregnancy_app/screens/community_screen.dart';
import '../services/auth_service.dart';
import 'notifications_dropdown.dart';
class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}
List<Map<String, dynamic>> notifications = [];
int unreadCount = 0;



void _showNotificationsModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      if (notifications.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: Text("No notifications yet 🎉",
                style: TextStyle(fontSize: 16, color: Colors.black54)),
          ),
        );
      }

      return ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final n = notifications[index];
          return ListTile(
            leading: Icon(
              n["is_read"] ? Icons.notifications_none : Icons.notifications,
              color: n["is_read"] ? Colors.grey : Colors.pink,
            ),
            title: Text(n["title"] ?? "Untitled"),
            subtitle: Text(n["message"] ?? ""),
            trailing: Text(
              n["timestamp"] != null
                  ? DateFormat("MMM d, HH:mm")
                      .format(DateTime.parse(n["timestamp"]))
                  : "",
              style: const TextStyle(fontSize: 12, color: Colors.black45),
            ),
          );
        },
      );
    },
  );
}


class _HomeDashboardState extends State<HomeDashboard> {
  final AuthService _authService = AuthService();

  String username = "";
  String? profilePictureUrl;
  int? weeksPregnant;
  String? dueDate;
  List<Map<String, dynamic>> journalEntries = [];

  bool loading = true;
  

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
    _loadNotifications();
  }

  List<Map<String, dynamic>> notifications = [];
  int unreadCount = 0;

  Future<void> _loadNotifications() async {
    final response = await _authService.getNotifications();
    if (response["success"]) {
      setState(() {
        notifications = List<Map<String, dynamic>>.from(response["data"]);
        unreadCount = notifications.where((n) => n["is_read"] == false).length;
      });
    }
  }

  Future<void> _loadDashboardData() async {
    setState(() => loading = true);
    final profile = await _authService.getProfile();
    final pregnancy = await _authService.getPregnancy();
    final journal = await _authService.getJournal();

    if (profile["success"]) {
      final userdata = profile["data"];

      setState(() {
        username = userdata["username"] ?? "";
        profilePictureUrl = userdata["profile_picture"];
        weeksPregnant = pregnancy["weeks"];
        dueDate = pregnancy["due_date"];
        journalEntries = List<Map<String, dynamic>>.from(journal ?? []);
        loading = false;
      });
    } else {
      setState(() => loading = false);
      print("Error loading profile: ${profile['error']}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade50,
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(), // 🌸 Hybrid gradient header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        _buildSearchBar(),
                        _buildHeroCard(),
                        const SizedBox(height: 20),
                        _buildBabyButtons(),
                        const SizedBox(height: 20),
                        _buildCategoryCards(),
                        const SizedBox(height: 20),
                        _buildJournalPreview(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

Widget _buildHeader() {
  return Container(
    padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFE91E63), Color(0xFFF48FB1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // --- Left: Avatar + Name ---
        Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white24,
              backgroundImage: (profilePictureUrl != null &&
                      profilePictureUrl!.isNotEmpty)
                  ? NetworkImage(profilePictureUrl!)
                  : null,
              child: (profilePictureUrl == null ||
                      profilePictureUrl!.isEmpty)
                  ? Text(
                      username.isNotEmpty ? username[0].toUpperCase() : "?",
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hello, ${username.isNotEmpty ? username : "Guest"} 👋",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if ((weeksPregnant ?? 0) > 0 &&
                    (dueDate != null && dueDate!.isNotEmpty))
                  Text(
                    "Week $weeksPregnant • Due $dueDate",
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
              ],
            ),
          ],
        ),

        // --- Right: Notification Bell with Badge ---
        Stack(
          children: [
            IconButton(
              onPressed: () => _showNotificationsModal(context),
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    "$unreadCount",
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

  

  // 🔍 Search Bar
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: TextField(
        decoration: InputDecoration(
          hintText: "Search...",
          filled: true,
          fillColor: Colors.white,
          prefixIcon: const Icon(Icons.search, color: Colors.pink),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // 🌟 Hero Card
  Widget _buildHeroCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "Keep Calm & Stay Healthy",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  "Ready for today’s pregnancy tip?",
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
          const Icon(Icons.favorite, color: Colors.pink, size: 48),
        ],
      ),
    );
  }

  // 🍼 Baby Buttons (horizontal scroll)
  Widget _buildBabyButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          BabyButton(
            label: "Journal",
            icon: Icons.book_rounded,
            gradientColors: [Colors.pinkAccent.shade100, Colors.pink.shade300],
            onTap: () => Navigator.pushNamed(context, "/journal"),
          ),
          const SizedBox(width: 14),
          BabyButton(
            label: "Pregnancy",
            icon: Icons.favorite_rounded,
            gradientColors: [Colors.blue.shade200, Colors.blue.shade400],
            onTap: () => Navigator.pushNamed(context, "/pregnancy"),
          ),
          const SizedBox(width: 14),
          BabyButton(
            label: "Health",
            icon: Icons.local_hospital_rounded,
            gradientColors: [Colors.green.shade200, Colors.green.shade400],
            onTap: () => Navigator.pushNamed(context, "/health"),
          ),
          const SizedBox(width: 14),
          BabyButton(
            label: "Community",
            icon: Icons.chat_bubble,
            gradientColors: [Colors.pinkAccent, Colors.deepPurpleAccent],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CommunityScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  // 📌 Category Cards
  Widget _buildCategoryCards() {
    final categories = [
      {"icon": Icons.medical_services, "label": "Appointments"},
      {"icon": Icons.local_dining, "label": "Nutrition"},
      {"icon": Icons.chat, "label": "Chat"},
      {"icon": Icons.book, "label": "FAQs"},
    ];

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          return Container(
            width: 100,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                // TODO: Add navigation
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.pink.shade100,
                    child: Icon(cat["icon"] as IconData, color: Colors.pink),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cat["label"] as String,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // 📔 Journal Preview
  Widget _buildJournalPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Recent Journal Entries",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, "/journal"),
              child: const Text("View All"),
            ),
          ],
        ),
        const SizedBox(height: 12),
        journalEntries.isEmpty
            ? const Text(
                "No journal entries yet. Start writing your journey ✨",
                style: TextStyle(color: Colors.black54),
              )
            : Column(
                children: journalEntries.take(3).map((entry) {
                  final dateString = entry["date"];
                  String date = "";
                  try {
                    if (dateString != null &&
                        dateString.toString().isNotEmpty) {
                      date = DateFormat(
                        "MMM d",
                      ).format(DateTime.parse(dateString));
                    }
                  } catch (_) {
                    date = "";
                  }

                  final mood = entry["mood"] ?? "No mood";
                  final notes = entry["notes"] ?? "No notes";

                  return JournalCard(mood: mood, notes: notes, date: date);
                }).toList(),
              ),
      ],
    );
  }
}

/// ================= BABY BUTTON =================
class BabyButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final List<Color> gradientColors;

  const BabyButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: gradientColors.last.withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ================= JOURNAL CARD =================
class JournalCard extends StatelessWidget {
  final String mood;
  final String notes;
  final String date;

  const JournalCard({
    super.key,
    required this.mood,
    required this.notes,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Colors.pinkAccent, Colors.deepPurpleAccent],
              ),
            ),
            child: const Icon(
              Icons.edit_note_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mood,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  notes,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ],
            ),
          ),
          if (date.isNotEmpty)
            Text(
              date,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black45,
              ),
            ),
        ],
      ),
    );
  }
}

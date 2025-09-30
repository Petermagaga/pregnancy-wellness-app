import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/forum_provider.dart';

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Fetch messages when screen loads
    Future.microtask(() =>
        Provider.of<ForumProvider>(context, listen: false).fetchMessages());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("👶 Baby Forum"),
        backgroundColor: Colors.pinkAccent.shade100,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => Provider.of<ForumProvider>(
              context,
              listen: false,
            ).fetchMessages(),
          ),
        ],
      ),
      body: Consumer<ForumProvider>(
        builder: (context, forumProvider, child) {
          if (forumProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (forumProvider.messages.isEmpty) {
            return const Center(
              child: Text(
                "No forum posts yet. Start the conversation! 🍼",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return Column(
            children: [
              // Forum messages
              Expanded(
                child: ListView.builder(
                  reverse: true, // newest at bottom
                  padding: const EdgeInsets.all(12),
                  itemCount: forumProvider.messages.length,
                  itemBuilder: (context, index) {
                    final msg = forumProvider.messages[index];
                    final username = msg["username"] ?? "Unknown";
                    final text = msg["text"] ?? "";

                    // TODO: replace with actual logged-in username check
                    final isMe = username == "You";

                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe
                              ? Colors.lightBlueAccent.shade100
                              : Colors.pinkAccent.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              username,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              text,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Message input
              SafeArea(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    border: const Border(
                      top: BorderSide(color: Colors.grey, width: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            hintText: "💬 Share your baby tip...",
                            border: InputBorder.none,
                          ),
                          onSubmitted: (_) => _sendMessage(context),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _sendMessage(context),
                        icon: const Text("🍼", style: TextStyle(fontSize: 24)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _sendMessage(BuildContext context) async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    await Provider.of<ForumProvider>(context, listen: false)
        .sendMessage(text);

    _controller.clear();
  }
}

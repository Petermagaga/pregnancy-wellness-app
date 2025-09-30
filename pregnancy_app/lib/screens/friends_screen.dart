import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/community_provider.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CommunityProvider>(context);

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(child: Text(provider.errorMessage!));
    }

    return RefreshIndicator(
      onRefresh: () async => provider.loadFriends(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==== Friends ====
            const Text("👶 My Friends", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...provider.friends.map((f) => ListTile(
                  leading: CircleAvatar(child: Text(f['username'][0].toUpperCase())),
                  title: Text(f['username']),
                )),

            const Divider(height: 30),

            // ==== Pending Requests ====
            const Text("🍼 Pending Requests", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...provider.requests.map((r) => Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(r['from_user']['username'][0].toUpperCase())),
                    title: Text(r['from_user']['username']),
                    subtitle: const Text("Wants to be your friend"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Text("✅", style: TextStyle(fontSize: 20)),
                          onPressed: () => provider.respondToRequest(r['id'], "accept"),
                        ),
                        IconButton(
                          icon: const Text("❌", style: TextStyle(fontSize: 20)),
                          onPressed: () => provider.respondToRequest(r['id'], "reject"),
                        ),
                      ],
                    ),
                  ),
                )),

            const Divider(height: 30),

            // ==== Suggestions ====
            const Text("🧸 Friend Suggestions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...provider.suggestions.map((s) => ListTile(
                  leading: CircleAvatar(child: Text(s['username'][0].toUpperCase())),
                  title: Text(s['username']),
                  trailing: ElevatedButton(
                    onPressed: () {
                      // TODO: provider.sendFriendRequest(s['id'])
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Send request to ${s['username']}")),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink[100],
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("👶 Add"),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

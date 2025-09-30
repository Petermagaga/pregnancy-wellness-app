import 'package:flutter/material.dart';
import '../services/friends_service.dart';
import '../services/chat_service.dart';
import '../services/forum_service.dart';

class CommunityProvider extends ChangeNotifier {
  final FriendsService _friendsService = FriendsService();
  final ChatsService _chatsService = ChatsService();
  final ForumService _forumService = ForumService();

  // ==== STATE ====
  List<dynamic> friends = [];
  List<dynamic> suggestions = [];
  List<dynamic> requests = [];
  List<dynamic> chats = [];
  List<dynamic> forumPosts = [];

  bool isLoading = false;
  String? errorMessage;

  // ==== HELPERS ====
  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    errorMessage = message;
    notifyListeners();
  }

  // ==== FRIENDS ====
  Future<void> loadFriends() async {
    _setLoading(true);
    try {
      friends = await _friendsService.getFriends();
      suggestions = await _friendsService.getSuggestions();
      requests = await _friendsService.getPendingRequests();
    } catch (e) {
      _setError("Failed to load friends: $e");
    } finally {
      _setLoading(false);
    }
  }

  Future<void> respondToRequest(int requestId, String action) async {
    try {
      await _friendsService.respondFriendRequest(requestId, action);
      await loadFriends(); // refresh after change
    } catch (e) {
      _setError("Action failed: $e");
    }
  }

  // ==== CHATS ====
  Future<void> loadChats() async {
    _setLoading(true);
    try {
      chats = await _chatsService.getChats();
    } catch (e) {
      _setError("Failed to load chats: $e");
    } finally {
      _setLoading(false);
    }
  }

  // ==== FORUM ====
 Future<void> loadForumMessages({String? hashtag}) async { // ✅ renamed
    _setLoading(true);
    try {
      forumPosts = await _forumService.getMessages(hashtag: hashtag);
    } catch (e) {
      _setError("Failed to load forum: $e");
    } finally {
      _setLoading(false);
    }
  }

  Future<void> sendForumMessage(String text) async { // ✅ renamed
    try {
      await _forumService.postMessage(text);
      await loadForumMessages();
    } catch (e) {
      _setError("Failed to post message: $e");
    }
  }
}

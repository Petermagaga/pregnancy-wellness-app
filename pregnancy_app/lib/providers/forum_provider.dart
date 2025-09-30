import 'package:flutter/material.dart';
import '../services/forum_service.dart';        // API service
import '../services/forum_service_dummy.dart'; // Dummy service

class ForumProvider with ChangeNotifier {
  final ForumService _apiService = ForumService();
  final ForumServiceDummy _dummyService = ForumServiceDummy();

  List<dynamic> _messages = [];
  bool _isLoading = false;
  bool _usingDummy = false; // track if fallback is being used

  List<dynamic> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get usingDummy => _usingDummy;

  // Load messages
  Future<void> fetchMessages({String? hashtag}) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Try API first
      _messages = await _apiService.getMessages(hashtag: hashtag);
      _usingDummy = false;
    } catch (e) {
      // If API fails, fallback to dummy
      debugPrint("⚠️ API failed, falling back to dummy service: $e");
      _messages = await _dummyService.getMessages(hashtag: hashtag);
      _usingDummy = true;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Send message
  Future<void> sendMessage(String text) async {
    try {
      final newMessage = _usingDummy
          ? await _dummyService.postMessage(text)
          : await _apiService.postMessage(text);

      _messages.insert(0, newMessage);
      notifyListeners();
    } catch (e) {
      debugPrint("⚠️ Send failed, forcing dummy mode: $e");
      final newMessage = await _dummyService.postMessage(text);
      _messages.insert(0, newMessage);
      _usingDummy = true;
      notifyListeners();
    }
  }
}

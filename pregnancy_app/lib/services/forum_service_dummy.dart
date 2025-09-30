import 'dart:async';

class ForumServiceDummy {
  final List<Map<String, String>> _mockMessages = [
    {"username": "Alice", "text": "Hi everyone 👋"},
    {"username": "Bob", "text": "Congrats on your baby! 🎉"},
    {"username": "You", "text": "Thanks a lot 💖"},
  ];

  Future<List<Map<String, String>>> getMessages({String? hashtag}) async {
    await Future.delayed(const Duration(seconds: 1));
    return List.from(_mockMessages);
  }

  Future<Map<String, String>> postMessage(String text) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newMessage = {"username": "You", "text": text};
    _mockMessages.insert(0, newMessage);
    return newMessage;
  }
}

import 'package:flutter/material.dart';
import '../services/faq_service.dart';

class FAQDetailScreen extends StatefulWidget {
  final int faqId;

  const FAQDetailScreen({super.key, required this.faqId});

  @override
  State<FAQDetailScreen> createState() => _FAQDetailScreenState();
}

class _FAQDetailScreenState extends State<FAQDetailScreen> {
  final FAQService _faqService = FAQService();
  Map<String, dynamic>? faq;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchFAQDetail();
  }

  Future<void> fetchFAQDetail() async {
    setState(() => isLoading = true);
    try {
      final data = await _faqService.getFAQById(widget.faqId);
      setState(() => faq = data);
    } catch (e) {
      print("Error fetching FAQ detail: $e");
    }
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade50,
      appBar: AppBar(
        backgroundColor: Colors.pink.shade200,
        title: const Text(
          "FAQ Detail",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(30),
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.pink),
            )
          : faq == null
              ? const Center(
                  child: Text(
                    "FAQ not found 😢",
                    style: TextStyle(fontSize: 18, color: Colors.black54),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 4,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Question
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.pink.shade200,
                                child: const Icon(Icons.child_friendly,
                                    color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  faq!["question"] ?? "No question provided",
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.pink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Answer
                          Text(
                            faq!["answer"] ?? "No answer provided",
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.5,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}

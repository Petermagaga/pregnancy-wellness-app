import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'appointments_screen.dart';
import 'faq_screen.dart';
import 'nutrition_screen.dart';
import '../widgets/chat_assistant.dart';

class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F9),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 60),

            // 🌸 Cute pregnancy welcome banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFE0E9), Color(0xFFD7E3FC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Welcome, Mom 💕",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.brown,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Track appointments, ask questions, and get personalized advice.",
                          style: TextStyle(fontSize: 14, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  _buildLottieWithLoader(
                    "https://assets10.lottiefiles.com/packages/lf20_5ngs2ksb.json",
                    width: 90,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 🍼 Health features grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildHealthCard(
                  context,
                  animation:
                      "https://assets2.lottiefiles.com/packages/lf20_jtbfg2nb.json",
                  title: "Appointments",
                  color: Colors.pinkAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AppointmentsScreen()),
                  ),
                ),
                _buildHealthCard(
                  context,
                  animation:
                      "https://assets2.lottiefiles.com/packages/lf20_jtbfg2nb.json",
                  title: "FAQs",
                  color: Colors.orangeAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FAQScreen()),
                  ),
                ),
                _buildHealthCard(
                  context,
                  animation:
                      "https://assets10.lottiefiles.com/packages/lf20_5ngs2ksb.json",
                  title: "Nutrition",
                  color: Colors.green,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NutritionAdviceScreen()),
                  ),
                ),
                _buildHealthCard(
                  context,
                  animation:
                      "https://assets2.lottiefiles.com/packages/lf20_jtbfg2nb.json",
                  title: "AI Assistant",
                  color: Colors.purpleAccent,
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (_) => const ChatAssistant(),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 🌟 Tip of the Day Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _buildLottieWithLoader(
                    "https://assets2.lottiefiles.com/packages/lf20_jtbfg2nb.json",
                    width: 80,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Tip of the Day 🌸",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.brown,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          "Stay hydrated and include more leafy greens in your meals today.",
                          style: TextStyle(fontSize: 14, color: Colors.black87),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthCard(
    BuildContext context, {
    required String animation,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLottieWithLoader(animation, width: 80, height: 80),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔄 Helper: show spinner while Lottie is loading
  static Widget _buildLottieWithLoader(
    String url, {
    double? width,
    double? height,
  }) {
    return SizedBox(
      width: width ?? 100,
      height: height ?? 100,
      child: Lottie.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.contain,
        frameBuilder: (context, child, composition) {
          if (composition == null) {
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          } else {
            return child;
          }
        },
      ),
    );
  }
}

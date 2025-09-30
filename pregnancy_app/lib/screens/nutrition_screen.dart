import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class NutritionAdviceScreen extends StatefulWidget {
  const NutritionAdviceScreen({super.key});

  @override
  State<NutritionAdviceScreen> createState() => _NutritionAdviceScreenState();
}

class _NutritionAdviceScreenState extends State<NutritionAdviceScreen> {
  final AuthService _authService = AuthService();
  String advice = "";
  int? trimester;
  int? weeks;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAdvice();
  }

  Future<void> fetchAdvice() async {
    final result = await _authService.getNutritionAdvice();
    if (result["success"]) {
      setState(() {
        advice = result["data"]["advice"];
        trimester = result["data"]["trimester"];
        weeks = result["data"]["weeks"];
        isLoading = false;
      });
    } else {
      setState(() {
        advice = "Error: ${result["error"]}";
        isLoading = false;
      });
    }
  }

  // Pick icon based on trimester
  String getTrimesterIcon(int? t) {
    switch (t) {
      case 1:
        return "🥦"; // Veggies & vitamins
      case 2:
        return "🥛"; // Calcium & dairy
      case 3:
        return "🐟"; // Protein & iron
      default:
        return "🤰"; // Default
    }
  }

  // Compute pregnancy progress (%)
  double getProgress(int? weeks) {
    if (weeks == null) return 0.0;
    const totalWeeks = 40;
    return weeks / totalWeeks;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nutrition Advice"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Trimester info with icon
                  Row(
                    children: [
                      Text(
                        getTrimesterIcon(trimester),
                        style: const TextStyle(fontSize: 40),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Trimester $trimester",
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          if (weeks != null)
                            Text(
                              "Weeks pregnant: $weeks",
                              style: const TextStyle(
                                  fontSize: 16, color: Colors.grey),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Progress bar
                  LinearProgressIndicator(
                    value: getProgress(weeks),
                    backgroundColor: Colors.pink.shade100,
                    color: Colors.pinkAccent,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 20),

                  // Advice card
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.pink.shade50,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          advice,
                          style: const TextStyle(fontSize: 18, height: 1.4),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Refresh button
                  ElevatedButton.icon(
                    onPressed: fetchAdvice,
                    icon: const Icon(Icons.refresh),
                    label: const Text("Refresh Advice"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pinkAccent,
                      minimumSize: const Size.fromHeight(50),
                    ),
                  )
                ],
              ),
            ),
    );
  }
}

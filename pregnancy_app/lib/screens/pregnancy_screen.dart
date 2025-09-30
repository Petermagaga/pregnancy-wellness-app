import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/pregnancy_service.dart';

class PregnancyScreen extends StatefulWidget {
  const PregnancyScreen({super.key});

  @override
  State<PregnancyScreen> createState() => _PregnancyScreenState();
}

class _PregnancyScreenState extends State<PregnancyScreen> {
  final PregnancyService _pregnancyService = PregnancyService();
  final _formKey = GlobalKey<FormState>();
  final _startDateController = TextEditingController();

  bool _loading = false;
  Map<String, dynamic>? _pregnancy;

  @override
  void initState() {
    super.initState();
    _fetchPregnancy();
  }

  Future<void> _fetchPregnancy() async {
    setState(() => _loading = true);
    final pregnancy = await _pregnancyService.getPregnancy();
    setState(() {
      _pregnancy = pregnancy;
      _loading = false;
    });
  }

  Future<void> _savePregnancy() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final result = await _pregnancyService.updatePregnancy(
      startDate: _startDateController.text,
    );
    setState(() {
      _pregnancy = result;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _startDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFFBA2AB)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Pregnancy Tracker",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 134, 103, 106),
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // --- Gradient Background with soft pinks ---
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFEA38E),
                  Color.fromARGB(255, 180, 147, 150),
                  Color.fromARGB(255, 97, 77, 50),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          _loading
              ? const Center(child: CircularProgressIndicator(color: Colors.pinkAccent))
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 100, 16, 16),
                  child: Column(
                    children: [
                      if (_pregnancy != null) ...[
                        _buildSoftCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Due Date: ${_pregnancy!["due_date"] ?? "-"}",
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Weeks Pregnant: ${_pregnancy!["weeks_pregnant"] ?? "-"}",
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Trimester: ${_pregnancy!["trimester"] ?? "-"}",
                                style: const TextStyle(
                                  color: Color(0xFFFBA2AB),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildSoftCard(
                          child: _buildTimelineBar(
                            weeks: _pregnancy!["weeks_pregnant"] ?? 0,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      _buildSoftCard(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _startDateController,
                                style: const TextStyle(color: Colors.black87),
                                decoration: _softInput("Start Date (YYYY-MM-DD)"),
                                validator: (val) =>
                                    val == null || val.isEmpty ? "Enter a start date" : null,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFBA2AB),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 20,
                                  ),
                                ),
                                onPressed: _savePregnancy,
                                child: const Text("Save Pregnancy"),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildSoftCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.pinkAccent.withOpacity(0.15),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _softInput(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.black54),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFF6E6D0)),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFFBA2AB)),
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
      fillColor: const Color(0xFFFFDFC3),
    );
  }

  Widget _buildTimelineBar({required int weeks}) {
    const int totalWeeks = 40;
    double progress = (weeks / totalWeeks).clamp(0.0, 1.0);

    const int t1 = 13;
    const int t2 = 27;
    const int t3 = 40;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Pregnancy Progress",
          style: TextStyle(
            color: Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 28,
          child: Stack(
            children: [
              Row(
                children: [
                  Expanded(
                    flex: t1,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFF6E6D0),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: t2 - t1,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFFFDFC3),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: t3 - t2,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFFBA2AB),
                      ),
                    ),
                  ),
                ],
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                height: 28,
                width: MediaQuery.of(context).size.width * progress,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.black.withOpacity(0.05),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Week $weeks of $totalWeeks",
          style: const TextStyle(color: Colors.black54, fontSize: 14),
        ),
      ],
    );
  }
}

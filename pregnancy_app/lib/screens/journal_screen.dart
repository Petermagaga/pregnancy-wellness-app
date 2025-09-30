import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/journal_service.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final JournalService _journalService = JournalService();
  final _formKey = GlobalKey<FormState>();

  String? _mood;
  final _symptomsController = TextEditingController();
  final _notesController = TextEditingController();

  List<Map<String, dynamic>> _entries = [];
  bool _loading = false;

  final List<Map<String, String>> _moods = [
    {"value": "happy", "label": "Happy 😊"},
    {"value": "tired", "label": "Tired 😴"},
    {"value": "anxious", "label": "Anxious 😟"},
    {"value": "excited", "label": "Excited 🎉"},
    {"value": "neutral", "label": "Neutral 😐"},
  ];

  @override
  void initState() {
    super.initState();
    _fetchEntries();
  }

  Future<void> _fetchEntries() async {
    setState(() => _loading = true);
    final entries = await _journalService.getJournalEntries();
    setState(() {
      _entries = entries;
      _loading = false;
    });
  }

  Future<void> _addEntry() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final newEntry = await _journalService.createEntry(
      mood: _mood ?? "neutral",
      symptoms: _symptomsController.text,
      notes: _notesController.text,
    );

    if (newEntry != null) {
      setState(() {
        _entries.insert(0, newEntry);
        _symptomsController.clear();
        _notesController.clear();
        _mood = null;
      });
    }

    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _symptomsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Pregnancy Journal"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // --- Gradient Background ---
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF9C27B0), Color(0xFF2196F3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // --- Glassmorphism Overlay ---
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
            child: Container(
              color: Colors.black.withOpacity(0.2),
            ),
          ),
          // --- Content ---
          _loading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : Column(
                  children: [
                    // --- Add Entry Card ---
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.purple.withOpacity(0.3),
                                blurRadius: 12,
                                spreadRadius: 2,
                              )
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                DropdownButtonFormField<String>(
                                  initialValue: _mood,
                                  dropdownColor: Colors.black87,
                                  decoration: const InputDecoration(
                                    labelText: "Select Mood",
                                    labelStyle: TextStyle(color: Colors.white),
                                    enabledBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(color: Colors.white),
                                    ),
                                  ),
                                  style: const TextStyle(color: Colors.white),
                                  items: _moods
                                      .map((m) => DropdownMenuItem(
                                            value: m["value"],
                                            child: Text(m["label"]!),
                                          ))
                                      .toList(),
                                  onChanged: (val) =>
                                      setState(() => _mood = val),
                                  validator: (val) =>
                                      val == null ? "Please select a mood" : null,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _symptomsController,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: _glassInput("Symptoms"),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _notesController,
                                  style: const TextStyle(color: Colors.white),
                                  maxLines: 3,
                                  decoration: _glassInput("Notes"),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.pinkAccent,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14, horizontal: 20),
                                  ),
                                  onPressed: _addEntry,
                                  child: const Text("➕ Add Entry",
                                      style: TextStyle(fontSize: 16)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // --- Entries List ---
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _entries.length,
                        itemBuilder: (context, index) {
                          final entry = _entries[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blueAccent.withOpacity(0.3),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: ListTile(
                              title: Text(
                                "${entry["mood"]} • ${entry["entry_date"]}",
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                "Symptoms: ${entry["symptoms"]}\nNotes: ${entry["notes"]}",
                                style: TextStyle(
                                    color: Colors.white.withOpacity(0.9)),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  InputDecoration _glassInput(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.pinkAccent),
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
      fillColor: Colors.white.withOpacity(0.05),
    );
  }
}

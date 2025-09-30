import 'package:flutter/material.dart';

class AppointmentForm extends StatefulWidget {
  final Map<String, dynamic>? existingData; // null = new, not null = edit
  final Function(Map<String, dynamic>) onSubmit;

  const AppointmentForm({
    super.key,
    this.existingData,
    required this.onSubmit,
  });

  @override
  State<AppointmentForm> createState() => _AppointmentFormState();
}

class _AppointmentFormState extends State<AppointmentForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _doctorController;
  late TextEditingController _hospitalController;
  late TextEditingController _babyController;

  String _selectedType = "Doctor"; // default
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existingData?["title"] ?? "");
    _descriptionController =
        TextEditingController(text: widget.existingData?["description"] ?? "");
    _doctorController =
        TextEditingController(text: widget.existingData?["doctor"] ?? "");
    _hospitalController =
        TextEditingController(text: widget.existingData?["hospital"] ?? "");
    _babyController =
        TextEditingController(text: widget.existingData?["baby"] ?? "");

    _selectedType = widget.existingData?["type"] ?? "Doctor";

    _selectedDate = widget.existingData?["date"] != null
        ? DateTime.tryParse(widget.existingData!["date"])
        : null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _doctorController.dispose();
    _hospitalController.dispose();
    _babyController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate() && _selectedDate != null) {
      widget.onSubmit({
        "title": _titleController.text,
        "description": _descriptionController.text,
        "type": _selectedType,
        "doctor": _doctorController.text,
        "hospital": _hospitalController.text,
        "baby": _babyController.text,
        "date": _selectedDate!.toIso8601String(),
      });
      Navigator.pop(context); // close modal after submit
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          _selectedDate = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // 🔹 Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Title"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Required" : null,
              ),

              // 🔹 Description
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: "Description"),
                maxLines: 2,
              ),

              const SizedBox(height: 12),

              // 🔹 Dropdown for type
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: const InputDecoration(labelText: "Appointment Type"),
                items: const [
                  DropdownMenuItem(value: "Doctor", child: Text("Doctor 👨‍⚕️")),
                  DropdownMenuItem(
                      value: "Hospital", child: Text("Hospital 🏥")),
                  DropdownMenuItem(value: "Baby", child: Text("Baby 👶")),
                ],
                onChanged: (val) {
                  setState(() => _selectedType = val!);
                },
              ),

              const SizedBox(height: 12),

              // 🔹 Conditional Fields
              if (_selectedType == "Doctor")
                TextFormField(
                  controller: _doctorController,
                  decoration: const InputDecoration(labelText: "Doctor Name"),
                ),

              if (_selectedType == "Hospital")
                TextFormField(
                  controller: _hospitalController,
                  decoration: const InputDecoration(labelText: "Hospital Name"),
                ),

              if (_selectedType == "Baby")
                TextFormField(
                  controller: _babyController,
                  decoration:
                      const InputDecoration(labelText: "Baby Details / Checkup"),
                ),

              const SizedBox(height: 12),

              // 🔹 Date Picker
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedDate != null
                          ? "Date: ${_selectedDate.toString().substring(0, 16)}"
                          : "No date selected",
                    ),
                  ),
                  TextButton(
                    onPressed: _pickDate,
                    child: const Text("Pick Date"),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 🔹 Submit Button
              ElevatedButton.icon(
                icon: const Icon(Icons.check),
                onPressed: _submitForm,
                label: Text(widget.existingData == null ? "Create" : "Update"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

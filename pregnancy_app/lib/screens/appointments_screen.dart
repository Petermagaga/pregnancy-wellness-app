import 'package:flutter/material.dart';
import '../services/appointment_service.dart';
import '../widgets/appointment_form.dart';
import '../services/notification_service.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  final AppointmentService _appointmentService = AppointmentService();
  List<dynamic> appointments = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    try {
      final data = await _appointmentService.getAppointments();
      setState(() {
        appointments = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      print("Error fetching appointments: $e");
    }
  }

  void _openForm({Map<String, dynamic>? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return AppointmentForm(
          existingData: existing,
          onSubmit: (formData) async {
            if (existing == null) {
              final newAppt = await _appointmentService.createAppointment(formData);
              final appointmentDate = DateTime.parse(newAppt["date"]);
              await NotificationService.scheduleNotification(
                id: newAppt["id"],
                title: "Upcoming Appointment",
                body: "${newAppt["title"]} with ${newAppt["doctor"] ?? "Doctor"}",
                scheduledTime: appointmentDate.subtract(const Duration(hours: 1)),
              );
            } else {
              final updated = await _appointmentService.updateAppointment(existing["id"], formData);
              final appointmentDate = DateTime.parse(updated["date"]);
              await NotificationService.cancelNotification(updated["id"]);
              await NotificationService.scheduleNotification(
                id: updated["id"],
                title: "Updated Appointment",
                body: "${updated["title"]} with ${updated["doctor"] ?? "Doctor"}",
                scheduledTime: appointmentDate.subtract(const Duration(hours: 1)),
              );
            }
            _fetchAppointments();
          },
        );
      },
    );
  }

  Future<void> _deleteAppointment(int id) async {
    await _appointmentService.deleteAppointment(id);
    await NotificationService.cancelNotification(id);
    _fetchAppointments();
  }

  IconData _getIconForAppointment(String? type) {
    switch (type?.toLowerCase()) {
      case "doctor":
        return Icons.medical_services;
      case "baby":
        return Icons.child_care;
      case "hospital":
        return Icons.local_hospital;
      default:
        return Icons.event_note;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Appointments 🗓️"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : appointments.isEmpty
              ? const Center(
                  child: Text(
                    "No appointments yet 💤",
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: appointments.length,
                  itemBuilder: (context, index) {
                    final appt = appointments[index];
                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 6,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.pink.shade100,
                          child: Icon(
                            _getIconForAppointment(appt["type"]),
                            size: 30,
                            color: Colors.pinkAccent,
                          ),
                        ),
                        title: Text(
                          appt["title"],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        subtitle: Text(
                          "${appt["date"]}\n${appt["doctor"] ?? "No doctor"}",
                          style: const TextStyle(fontSize: 14),
                        ),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == "edit") {
                              _openForm(existing: appt);
                            } else if (value == "delete") {
                              _deleteAppointment(appt["id"]);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: "edit",
                              child: Row(
                                children: [
                                  Icon(Icons.edit, color: Colors.blue),
                                  SizedBox(width: 6),
                                  Text("Edit"),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: "delete",
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: 6),
                                  Text("Delete"),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: Colors.pinkAccent,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}

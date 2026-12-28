
import 'package:flutter/material.dart';
import 'database_helper.dart';

class MyAppointmentsScreen extends StatefulWidget {
  final String patientName;

  const MyAppointmentsScreen({
    super.key,
    required this.patientName,
  });

  @override
  State<MyAppointmentsScreen> createState() =>
      _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState
    extends State<MyAppointmentsScreen> {
  late Future<List<Map<String, dynamic>>> appointmentsFuture;

  @override
  void initState() {
    super.initState();
    loadAppointments();
  }

  void loadAppointments() {
    appointmentsFuture = DatabaseHelper.instance.getAppointments(
      widget.patientName,
    );
  }

  Future<void> refreshAppointments() async {
    setState(() {
      loadAppointments();
    });
  }

  Future<void> cancelAppointment(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Appointment'),
        content: const Text(
          'Are you sure you want to cancel this appointment?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper.instance.cancelAppointment(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appointment cancelled successfully'),
        ),
      );

      refreshAppointments();
    }
  }

  Future<void> rescheduleAppointment(
      Map<String, dynamic> appointment,
      ) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null || !mounted) return;

    final dateText =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    await DatabaseHelper.instance.updateAppointment(
      appointment['id'] as int,
      {
        'appointmentDate': dateText,
        'appointmentTime': time.format(context),
      },
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Appointment rescheduled successfully'),
      ),
    );

    refreshAppointments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Appointments'),
        backgroundColor: const Color(0xFF087E8B),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: appointmentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load appointments'),
            );
          }

          final appointments = snapshot.data ?? [];

          if (appointments.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_month,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'No appointments found',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: refreshAppointments,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                final appointment = appointments[index];
                final status = appointment['status'].toString();

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 15),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appointment['doctorName'].toString(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          appointment['specialty'].toString(),
                          style: const TextStyle(
                            color: Color(0xFF087E8B),
                          ),
                        ),
                        const Divider(height: 22),
                        Text(
                          'Date: ${appointment['appointmentDate']}',
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Time: ${appointment['appointmentTime']}',
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Fee: LKR ${appointment['fee']}',
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Reason: ${appointment['reason']}',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text(
                              'Status: ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              status,
                              style: TextStyle(
                                color: status == 'Cancelled'
                                    ? Colors.red
                                    : Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        if (status != 'Cancelled') ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      rescheduleAppointment(appointment),
                                  icon: const Icon(Icons.edit_calendar),
                                  label: const Text('Reschedule'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => cancelAppointment(
                                    appointment['id'] as int,
                                  ),
                                  icon: const Icon(Icons.cancel),
                                  label: const Text('Cancel'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}


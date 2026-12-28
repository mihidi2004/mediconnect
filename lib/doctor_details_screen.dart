
import 'package:flutter/material.dart';
import 'booking_screen.dart';

class DoctorDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> doctor;
  final Map<String, dynamic> patient;

  const DoctorDetailsScreen({
    super.key,
    required this.doctor,
    required this.patient,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Details'),
        backgroundColor: const Color(0xFF087E8B),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 55,
              backgroundColor: const Color(0xFFE0F2F1),
              child: Icon(
                doctor['icon'] as IconData? ?? Icons.medical_services,
                size: 55,
                color: const Color(0xFF087E8B),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              doctor['name']?.toString() ?? 'Doctor',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              doctor['specialty']?.toString() ?? 'Specialist',
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF087E8B),
              ),
            ),
            const SizedBox(height: 25),

            Card(
              color: Colors.white,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.medical_services,
                      color: Color(0xFF087E8B),
                    ),
                    title: const Text('Specialty'),
                    subtitle: Text(
                      doctor['specialty']?.toString() ?? '',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.payments,
                      color: Color(0xFF087E8B),
                    ),
                    title: const Text('Consultation Fee'),
                    subtitle: Text(
                      'LKR ${doctor['fee'] ?? 0}',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.person,
                      color: Color(0xFF087E8B),
                    ),
                    title: const Text('Patient Name'),
                    subtitle: Text(
                      patient['name']?.toString() ?? '',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookingScreen(
                        doctor: doctor,
                        patient: patient,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.calendar_month),
                label: const Text(
                  'Book Appointment',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF087E8B),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


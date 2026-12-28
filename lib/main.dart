
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'login_screen.dart';
import 'doctor_details_screen.dart';
import 'booking_screen.dart';
import 'my_appointments_screen.dart';
import 'profile_screen.dart';
import 'notification_screen.dart';
import 'health_tips_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(const MediConnectApp());
}

class MediConnectApp extends StatelessWidget {
  const MediConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MediConnect',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087E8B),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F8FB),
      ),
      home: const LoginScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> patient;

  const HomeScreen({
    super.key,
    required this.patient,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, dynamic>> doctors = [
    {
      'name': 'Dr. Sarah Johnson',
      'specialty': 'Cardiologist',
      'fee': 2500.0,
      'icon': Icons.favorite,
    },
    {
      'name': 'Dr. Michael Brown',
      'specialty': 'Dermatologist',
      'fee': 2000.0,
      'icon': Icons.face,
    },
    {
      'name': 'Dr. Emily Wilson',
      'specialty': 'Pediatrician',
      'fee': 1800.0,
      'icon': Icons.child_care,
    },
    {
      'name': 'Dr. David Smith',
      'specialty': 'Neurologist',
      'fee': 3000.0,
      'icon': Icons.psychology,
    },
    {
      'name': 'Dr. James Taylor',
      'specialty': 'General Physician',
      'fee': 1500.0,
      'icon': Icons.medical_services,
    },
  ];

  String searchText = '';
  String selectedSpecialty = 'All';

  @override
  Widget build(BuildContext context) {
    final specialties = [
      'All',
      ...doctors.map((doctor) => doctor['specialty'] as String).toSet(),
    ];

    final filteredDoctors = doctors.where((doctor) {
      final matchesSearch = doctor['name']
          .toString()
          .toLowerCase()
          .contains(searchText.toLowerCase());

      final matchesSpecialty = selectedSpecialty == 'All' ||
          doctor['specialty'] == selectedSpecialty;

      return matchesSearch && matchesSpecialty;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF087E8B),
        foregroundColor: Colors.white,
        title: const Text('MediConnect'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NotificationScreen(
                    patientName: widget.patient['name'],
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(
                    patient: widget.patient,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, ${widget.patient['name']}!',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF087E8B),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Find the right doctor for your health.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            TextField(
              decoration: InputDecoration(
                hintText: 'Search doctors...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
            const SizedBox(height: 18),

            const Text(
              'Specialties',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              height: 45,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: specialties.length,
                itemBuilder: (context, index) {
                  final specialty = specialties[index];

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(specialty),
                      selected: selectedSpecialty == specialty,
                      onSelected: (_) {
                        setState(() {
                          selectedSpecialty = specialty;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Available Doctors',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            if (filteredDoctors.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(25),
                  child: Text('No doctors found'),
                ),
              ),

            ...filteredDoctors.map((doctor) {
              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFE0F2F1),
                    child: Icon(
                      doctor['icon'] as IconData,
                      color: const Color(0xFF087E8B),
                    ),
                  ),
                  title: Text(
                    doctor['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${doctor['specialty']}\nConsultation Fee: LKR ${doctor['fee']}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DoctorDetailsScreen(
                          doctor: doctor,
                          patient: widget.patient,
                        ),
                      ),
                    );
                  },
                ),
              );
            }),

            const SizedBox(height: 15),

            Card(
              color: const Color(0xFFE0F2F1),
              child: ListTile(
                leading: const Icon(
                  Icons.calendar_month,
                  color: Color(0xFF087E8B),
                ),
                title: const Text('My Appointments'),
                subtitle: const Text(
                  'View and manage your bookings',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MyAppointmentsScreen(
                        patientName: widget.patient['name'],
                      ),
                    ),
                  );
                },
              ),
            ),

            Card(
              color: const Color(0xFFE0F2F1),
              child: ListTile(
                leading: const Icon(
                  Icons.health_and_safety,
                  color: Color(0xFF087E8B),
                ),
                title: const Text('Health Tips'),
                subtitle: const Text(
                  'Read useful health information',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HealthTipsScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

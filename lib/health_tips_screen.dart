
import 'package:flutter/material.dart';

class HealthTipsScreen extends StatelessWidget {
  const HealthTipsScreen({super.key});

  final List<Map<String, dynamic>> healthTips = const [
    {
      'title': 'Drink Enough Water',
      'description':
      'Drink enough water throughout the day to keep your body hydrated and healthy.',
      'icon': Icons.water_drop,
    },
    {
      'title': 'Eat Healthy Food',
      'description':
      'Include fruits, vegetables, whole grains and healthy foods in your daily meals.',
      'icon': Icons.restaurant,
    },
    {
      'title': 'Exercise Regularly',
      'description':
      'Try to do regular physical activities such as walking, cycling or swimming.',
      'icon': Icons.fitness_center,
    },
    {
      'title': 'Get Enough Sleep',
      'description':
      'Maintain a regular sleep schedule and get enough rest every night.',
      'icon': Icons.bedtime,
    },
    {
      'title': 'Maintain Personal Hygiene',
      'description':
      'Wash your hands regularly and maintain good personal hygiene to prevent infections.',
      'icon': Icons.health_and_safety,
    },
    {
      'title': 'Regular Health Checkups',
      'description':
      'Visit healthcare professionals regularly to monitor your health.',
      'icon': Icons.medical_services,
    },
  ];

  final List<Map<String, String>> faqs = const [
    {
      'question': 'How much water should I drink daily?',
      'answer':
      'Water needs vary depending on your body, activity and climate. Drink regularly and follow your healthcare professional’s advice.',
    },
    {
      'question': 'Why is regular exercise important?',
      'answer':
      'Regular exercise supports heart health, strengthens muscles and improves overall wellbeing.',
    },
    {
      'question': 'Why should I have regular checkups?',
      'answer':
      'Regular checkups help healthcare professionals monitor your health and identify possible problems early.',
    },
    {
      'question': 'How can I improve my sleep?',
      'answer':
      'Keep a regular sleep schedule, reduce screen time before bed and maintain a comfortable sleeping environment.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Tips & FAQs'),
        backgroundColor: const Color(0xFF087E8B),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Healthy Living Tips',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF087E8B),
              ),
            ),
            const SizedBox(height: 15),

            ...healthTips.map((tip) {
              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFE0F2F1),
                    child: Icon(
                      tip['icon'] as IconData,
                      color: const Color(0xFF087E8B),
                    ),
                  ),
                  title: Text(
                    tip['title'].toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Text(tip['description'].toString()),
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),

            const Text(
              'Frequently Asked Questions',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF087E8B),
              ),
            ),
            const SizedBox(height: 12),

            ...faqs.map((faq) {
              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 10),
                child: ExpansionTile(
                  leading: const Icon(
                    Icons.help_outline,
                    color: Color(0xFF087E8B),
                  ),
                  title: Text(
                    faq['question']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Text(faq['answer']!),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}


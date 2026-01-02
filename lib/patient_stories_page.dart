import 'package:flutter/material.dart';

class PatientStoriesPage extends StatelessWidget {
  const PatientStoriesPage({super.key});

  // Dummy data for patient stories
  final List<Map<String, String>> _patientStories = const [
    {
      'title': 'John Doe\'s Journey to Recovery',
      'story':
      'After struggling with chronic back pain for years, John found relief through personalized physiotherapy. His story is one of perseverance and hope.',
      'date': 'Oct 2, 2023',
    },
    {
      'title': 'Maria\'s Victory Over Diabetes',
      'story':
      'Maria shares how a comprehensive diet plan and regular check-ups helped her manage Type 2 Diabetes and improve her quality of life significantly.',
      'date': 'Sep 15, 2023',
    },
    {
      'title': 'Little Sarah\'s Brave Fight',
      'story':
      'The touching story of Sarah, a 5-year-old, and her family as they navigated treatment for a rare condition, highlighting the strength of community support.',
      'date': 'Aug 20, 2023',
    },
    {
      'title': 'Anil Kumar: A New Lease on Life',
      'story':
      'Anil discusses his battle with heart disease and the lifestyle changes that led to his remarkable recovery, inspiring many along the way.',
      'date': 'Jul 10, 2023',
    },
    {
      'title': 'Priya Sharma\'s Mental Wellness Path',
      'story':
      'Priya opens up about her struggles with anxiety and how therapy and mindfulness practices transformed her mental health and daily living.',
      'date': 'Jun 5, 2023',
    },
    {
      'title': 'Robert\'s Rehabilitation Success',
      'story':
      'Robert shares his long and challenging journey through rehabilitation after a major accident, emphasizing the importance of dedicated care.',
      'date': 'May 1, 2023',
    },
    {
      'title': 'Evelyn\'s Healthy Pregnancy',
      'story':
      'Evelyn recounts her experience with a healthy and stress-free pregnancy, attributing her success to regular prenatal care and expert advice.',
      'date': 'Apr 18, 2023',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Patient Stories',
          style: TextStyle(color: Colors.black87), // AppBar title color
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87), // Back button color
          onPressed: () {
            Navigator.pop(context); // Go back to the previous page
          },
        ),
        backgroundColor: Colors.white, // AppBar background color
        elevation: 0, // No shadow under AppBar
      ),
      body: _patientStories.isEmpty
          ? const Center(
        child: Text(
          'No patient stories available yet.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _patientStories.length,
        itemBuilder: (context, index) {
          final story = _patientStories[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 16.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), // Rounded corners for cards
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Placeholder for a patient avatar/icon
                      CircleAvatar(
                        backgroundColor: Colors.teal.shade100,
                        child: Icon(Icons.person, color: Colors.teal.shade700),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          story['title']!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    story['story']!,
                    style: TextStyle(fontSize: 14, color: Colors.grey[800]),
                    maxLines: 4, // Limit story preview lines
                    overflow: TextOverflow.ellipsis, // Add ellipsis if overflow
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Text(
                      story['date']!,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ),
                  // You could add a "Read More" button here
                  TextButton(
                    onPressed: () {
                      // TODO: Navigate to a detailed story page
                      print('Reading more about ${story['title']}');
                    },
                    child: const Text(
                      'Read More',
                      style: TextStyle(color: Colors.teal),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome to Kekorbe, a site where you can get your small everyday tasks done or earn money through completing tasks which are posted. Launched with a vision to empower local communities, we provide a space where everyday tasks—ranging from regular errands to skilled work, which you can complete and earn on the side. Our mission is to simplify task management, ensure fair payments through our secure escrow system, and foster a supportive network where users can grow. Through income or by getting work done quicker',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.justify,
              ),
              const SizedBox(height: 16.0),
              Text(
                'Founded on the principles of reliability and accessibility, Kekorbe is designed for both individuals seeking quick help and freelancers eager to earn. With real-time updates and a user-friendly interface, we’re committed to making your experience rewarding. Join us today and be part of a thriving system that values your time and skills!',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.justify,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

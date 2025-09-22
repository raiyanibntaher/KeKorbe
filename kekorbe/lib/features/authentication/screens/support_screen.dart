import 'package:flutter/material.dart';
import 'package:kekorbe/utils/constants/sizes.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Support')),
      body: Padding(
        padding: const EdgeInsets.all(Tsizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contact Us',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: Tsizes.spaceBtwSections),
            Text(
              'Phone: 01XXXXXXXXX',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: Tsizes.sm),
            Text(
              'Email: supportkorbe@gmail.com',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

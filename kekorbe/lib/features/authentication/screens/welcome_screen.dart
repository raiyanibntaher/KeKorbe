import 'package:flutter/material.dart';
import 'package:kekorbe/utils/constants/sizes.dart';
import 'package:kekorbe/utils/helpers/helper_functions.dart';
import 'package:kekorbe/features/authentication/screens/post_job_screen.dart';
import 'package:kekorbe/features/authentication/screens/home_screen.dart';
import 'package:kekorbe/features/authentication/screens/login/login.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    THelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(Tsizes.defaultSpace),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Welcome to Kekorbe!',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Tsizes.spaceBtwSections),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PostJobScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: Tsizes.md,
                  horizontal: Tsizes.defaultSpace,
                ),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Post a Job'),
            ),
            const SizedBox(height: Tsizes.spaceBtwItems),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: Tsizes.md,
                  horizontal: Tsizes.defaultSpace,
                ),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Looking for work?'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:kekorbe/utils/constants/sizes.dart';
import 'package:kekorbe/utils/helpers/helper_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:kekorbe/services/security_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _areaController = TextEditingController();
  final _skillsController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneNumberController.dispose();
    _areaController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  void _register() async {
    if (_formKey.currentState!.validate()) {
      try {
        try {
          await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: _emailController.text,
            password: 'temp',
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Email already exists. Please use a different email or log in.',
              ),
            ),
          );
          return;
        } catch (e) {
          if (e is FirebaseAuthException && e.code != 'wrong-password') {
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Error checking email. Try again.')),
            );
            return;
          }
        }

        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: _emailController.text,
              password: _passwordController.text,
            );
        String uid = userCredential.user!.uid;

        Map<String, dynamic> userData = {
          'username': _usernameController.text,
          'email': _emailController.text,
          'phoneNumber': _phoneNumberController.text,
          'area': _areaController.text,
          'skills': _skillsController.text.isNotEmpty
              ? _skillsController.text
              : null,
          'createdAt': DateTime.now().toIso8601String(),
        };
        Map<String, dynamic> encryptedData = await SecurityService.encryptMap(
          userData,
        );
        await FirebaseDatabase.instance
            .ref('users')
            .child(uid)
            .set(encryptedData);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful!')),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Tsizes.defaultSpace),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Username', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: Tsizes.sm),
              TextFormField(
                controller: _usernameController,
                decoration: InputDecoration(
                  hintText: 'Enter username',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  filled: true,
                  fillColor: dark ? Colors.grey[800] : Colors.grey[200],
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Please enter a username' : null,
              ),
              const SizedBox(height: Tsizes.spaceBtwSections),
              Text('Email', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: Tsizes.sm),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  hintText: 'Enter email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  filled: true,
                  fillColor: dark ? Colors.grey[800] : Colors.grey[200],
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an email';
                  }
                  if (!RegExp(
                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                  ).hasMatch(value)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: Tsizes.spaceBtwSections),
              Text('Password', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: Tsizes.sm),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Enter password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  filled: true,
                  fillColor: dark ? Colors.grey[800] : Colors.grey[200],
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: Tsizes.spaceBtwSections),
              Text(
                'Phone Number',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: Tsizes.sm),
              TextFormField(
                controller: _phoneNumberController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: 'Enter phone number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  filled: true,
                  fillColor: dark ? Colors.grey[800] : Colors.grey[200],
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a phone number';
                  }
                  if (!RegExp(r'^\+?[\d\s-]{10,}$').hasMatch(value)) {
                    return 'Please enter a valid phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: Tsizes.spaceBtwSections),
              Text('Area', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: Tsizes.sm),
              TextFormField(
                controller: _areaController,
                decoration: InputDecoration(
                  hintText: 'Enter area',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  filled: true,
                  fillColor: dark ? Colors.grey[800] : Colors.grey[200],
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Please enter an area' : null,
              ),
              const SizedBox(height: Tsizes.spaceBtwSections),
              Text(
                'Skills (if any)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: Tsizes.sm),
              TextFormField(
                controller: _skillsController,
                decoration: InputDecoration(
                  hintText: 'Enter skills (optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  filled: true,
                  fillColor: dark ? Colors.grey[800] : Colors.grey[200],
                ),
              ),
              const SizedBox(height: Tsizes.spaceBtwSections),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _register,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: Tsizes.md),
                  ),
                  child: const Text('Register'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

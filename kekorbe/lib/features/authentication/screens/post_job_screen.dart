import 'package:flutter/material.dart';
import 'package:kekorbe/common/styles/spacing_styles.dart';
import 'package:kekorbe/utils/constants/sizes.dart';
import 'package:kekorbe/utils/constants/text_strings.dart';
import 'package:kekorbe/utils/helpers/helper_functions.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kekorbe/features/authentication/screens/login/login.dart';
import 'package:kekorbe/features/authentication/screens/support_screen.dart';

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _payController = TextEditingController();
  final _locationController = TextEditingController();
  String _selectedCategory = 'Errands';
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
  final User? _user = FirebaseAuth.instance.currentUser;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _customCategoryController = TextEditingController();

  final List<String> _categories = [
    'Errands',
    'Repairs',
    'Online Research',
    'Admin Tasks',
    'Cleaning',
    'Delivery',
    'Tutoring',
    'Graphic Design',
    'Other',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _payController.dispose();
    _locationController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  void _postJob() async {
    if (_formKey.currentState!.validate()) {
      if (_user != null) {
        try {
          print('Starting _postJob');
          final newJobRef = _dbRef.child('jobs').push();
          final jobKey = newJobRef.key;
          final pay = double.tryParse(_payController.text) ?? 0.0;
          String finalCategory = _selectedCategory;
          if (_selectedCategory == 'Other' &&
              _customCategoryController.text.isNotEmpty) {
            finalCategory = _customCategoryController.text;
          }
          print('Setting job data at /jobs/$jobKey');
          await newJobRef.set({
            'title': _titleController.text,
            'description': _descriptionController.text,
            'pay': pay,
            'location': _locationController.text,
            'userId': _user.uid,
            'category': finalCategory,
          });
          print('Setting escrow at /mock_escrow/$jobKey');
          await _dbRef.child('mock_escrow').child(jobKey!).set({
            'amount': pay,
            'status': 'held',
            'poster_uid': _user.uid,
            'worker_uid': null,
          });
          print('Job posted successfully');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Job posted successfully! Payment Held: BDT${pay.toStringAsFixed(2)}',
              ),
            ),
          );
          _titleController.clear();
          _descriptionController.clear();
          _payController.clear();
          _locationController.clear();
          _customCategoryController.clear();
          setState(() {
            _selectedCategory = 'Errands';
          });
        } catch (e) {
          print('Error in _postJob: $e');
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error posting job: $e')));
        }
      } else {
        print('User is null');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please log in to post a job')),
        );
      }
    }
  }

  void _showJobApplications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WillPopScope(
          onWillPop: () async {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const PostJobScreen()),
            );
            return false;
          },
          child: Scaffold(
            key: _scaffoldKey,
            appBar: AppBar(
              title: const Text('Job Applications'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PostJobScreen(),
                    ),
                  );
                },
              ),
            ),
            body: Builder(
              builder: (innerContext) => FutureBuilder(
                future: _dbRef
                    .child('jobs')
                    .orderByChild('userId')
                    .equalTo(_user!.uid)
                    .once(),
                builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Error loading applications'),
                    );
                  }
                  final jobsData =
                      snapshot.data?.snapshot.value as Map<dynamic, dynamic>?;
                  if (jobsData == null || jobsData.isEmpty) {
                    return const Center(child: Text('No applications yet'));
                  }
                  return ListView.builder(
                    itemCount: jobsData.length,
                    itemBuilder: (context, index) {
                      final jobEntry = jobsData.entries.elementAt(index);
                      final jobKey = jobEntry.key;
                      final job = jobEntry.value as Map<dynamic, dynamic>;
                      return ExpansionTile(
                        title: Text(job['title']),
                        subtitle: Text(
                          'Pay: BDT${job['pay']?.toStringAsFixed(2) ?? '0.00'} | Category: ${job['category']}',
                        ),
                        children: [
                          FutureBuilder(
                            future: _dbRef
                                .child('applications')
                                .child(jobKey)
                                .once(),
                            builder: (context, AsyncSnapshot<DatabaseEvent> appSnapshot) {
                              if (appSnapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }
                              if (appSnapshot.hasError) {
                                return const Center(
                                  child: Text('Error loading applicants'),
                                );
                              }
                              final appsData =
                                  appSnapshot.data?.snapshot.value
                                      as Map<dynamic, dynamic>?;
                              if (appsData == null || appsData.isEmpty) {
                                return const Center(
                                  child: Text('No applicants for this job'),
                                );
                              }
                              return ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: appsData.length,
                                itemBuilder: (context, appIndex) {
                                  final appEntry = appsData.entries.elementAt(
                                    appIndex,
                                  );
                                  final applicantUid = appEntry.key;
                                  final applicant =
                                      appEntry.value as Map<dynamic, dynamic>;
                                  return ListTile(
                                    title: Text(
                                      'Applicant: ${applicant['username']}',
                                    ),
                                    subtitle: Text(
                                      'Email: ${applicant['email']}\nPhone: ${applicant['phoneNumber']}\nArea: ${applicant['area']}\nSkills: ${applicant['skills']}',
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ElevatedButton(
                                          onPressed: () async {
                                            await _completeTask(
                                              jobKey,
                                              applicantUid,
                                              job['pay'] ?? 0.0,
                                              innerContext,
                                            );
                                            ScaffoldMessenger.of(
                                              innerContext,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Task Completed! Payment Released: BDT${(job['pay'] ?? 0.0).toStringAsFixed(2)}',
                                                ),
                                              ),
                                            );
                                            setState(() {});
                                          },
                                          child: const Text('Task Completed'),
                                        ),
                                        const SizedBox(width: Tsizes.sm),
                                        ElevatedButton(
                                          onPressed: () async {
                                            await _dbRef
                                                .child('applications')
                                                .child(jobKey)
                                                .child(applicantUid)
                                                .remove();
                                            await _dbRef
                                                .child('applied_jobs')
                                                .child(applicantUid)
                                                .child(jobKey)
                                                .remove();
                                            await _dbRef
                                                .child('mock_escrow')
                                                .child(jobKey)
                                                .update({'status': 'refunded'});
                                            ScaffoldMessenger.of(
                                              innerContext,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Rejected! Payment Refunded',
                                                ),
                                              ),
                                            );
                                            setState(() {});
                                          },
                                          child: const Text('Reject'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _completeTask(
    String jobKey,
    String applicantUid,
    double pay,
    BuildContext context,
  ) async {
    print(
      'Starting _completeTask for jobKey: $jobKey, applicantUid: $applicantUid, pay: $pay',
    );
    try {
      print('Removing job from /jobs/$jobKey');
      await _dbRef.child('jobs').child(jobKey).remove();
      print('Removing job from /applied_jobs/$applicantUid/$jobKey');
      await _dbRef
          .child('applied_jobs')
          .child(applicantUid)
          .child(jobKey)
          .remove();
      print('Removing job from /saved_jobs/$applicantUid/$jobKey');
      await _dbRef
          .child('saved_jobs')
          .child(applicantUid)
          .child(jobKey)
          .remove();
      print('Removing job from /applications/$jobKey/$applicantUid');
      await _dbRef
          .child('applications')
          .child(jobKey)
          .child(applicantUid)
          .remove();
      print('Updating /mock_escrow/$jobKey status to released');
      await _dbRef.child('mock_escrow').child(jobKey).update({
        'status': 'released',
      });
      print('Recording payment in /mock_payments/$jobKey');
      await _dbRef.child('mock_payments').child(jobKey).set({
        'amount': pay,
        'from': _user!.uid,
        'to': applicantUid,
        'status': 'completed',
      });
      print('Updating lifetime income for /income/$applicantUid/lifetime');
      DatabaseReference incomeRef = _dbRef
          .child('income')
          .child(applicantUid)
          .child('lifetime');
      final snapshot = await incomeRef.once();
      double currentIncome = snapshot.snapshot.value as double? ?? 0.0;
      print('Current income: $currentIncome, Adding: $pay');
      await incomeRef.set(currentIncome + pay);
      print('Recording completed job in /completed_jobs/$applicantUid/$jobKey');
      DataSnapshot? jobSnapshot = await _dbRef
          .child('jobs')
          .child(jobKey)
          .get()
          .catchError((e) {
            print('Error fetching job data: $e');
            return null;
          });
      String title =
          jobSnapshot.child('title').value as String? ?? 'Unknown Title';
      String category =
          jobSnapshot.child('category').value as String? ?? 'Uncategorized';
      await _dbRef
          .child('completed_jobs')
          .child(applicantUid)
          .child(jobKey)
          .set({'title': title, 'pay': pay, 'category': category});
      print(
        'Initializing review for /review_workers/${_user.uid}/$applicantUid',
      );
      await _dbRef
          .child('review_workers')
          .child(_user.uid)
          .child(applicantUid)
          .set({'jobKey': jobKey, 'rating': 0});
      print('Task completed successfully');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Task Completed! Payment Released: BDT${pay.toStringAsFixed(2)}',
          ),
        ),
      );
    } catch (e) {
      print('Error in _completeTask: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error completing task: $e')));
    }
  }

  void _showReviewWorkers() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Review Workers')),
          body: FutureBuilder(
            future: _dbRef.child('review_workers').child(_user!.uid).once(),
            builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(
                  child: Text('Error loading review workers'),
                );
              }
              final data =
                  snapshot.data?.snapshot.value as Map<dynamic, dynamic>?;
              if (data == null || data.isEmpty) {
                return const Center(child: Text('No workers to review'));
              }
              return ListView(
                children: data.entries.map((entry) {
                  final workerUid = entry.key;
                  final worker = entry.value as Map<dynamic, dynamic>;
                  final rating = worker['rating'] ?? 0;
                  return ListTile(
                    title: FutureBuilder<String>(
                      future: _fetchUsername(workerUid),
                      builder: (context, snapshot) {
                        return Text(snapshot.data ?? 'Unknown');
                      },
                    ),
                    subtitle: Text('Completed Job: ${worker['jobKey']}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < rating ? Icons.star : Icons.star_border,
                            color: index < rating ? Colors.yellow : Colors.grey,
                          ),
                          onPressed: () async {
                            int newRating = index + 1;
                            await _dbRef
                                .child('review_workers')
                                .child(_user.uid)
                                .child(workerUid)
                                .update({'rating': newRating});
                            if (newRating == 5) {
                              await _dbRef
                                  .child('favourite_workers')
                                  .child(_user.uid)
                                  .child(workerUid)
                                  .set(true);
                            }
                            setState(() {}); // Refresh
                          },
                        );
                      }),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showFavouriteWorkers() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Favourite Workers')),
          body: FutureBuilder(
            future: _dbRef.child('favourite_workers').child(_user!.uid).once(),
            builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(
                  child: Text('Error loading favourite workers'),
                );
              }
              final data =
                  snapshot.data?.snapshot.value as Map<dynamic, dynamic>?;
              if (data == null || data.isEmpty) {
                return const Center(child: Text('No favourite workers'));
              }
              return ListView(
                children: data.entries.map((entry) {
                  final workerUid = entry.key;
                  return ListTile(
                    title: FutureBuilder<String>(
                      future: _fetchUsername(workerUid),
                      builder: (context, snapshot) {
                        return Text(snapshot.data ?? 'Unknown');
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showJobsCreated() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Jobs Created')),
          body: FutureBuilder(
            future: _dbRef
                .child('jobs')
                .orderByChild('userId')
                .equalTo(_user!.uid)
                .once(),
            builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(child: Text('Error loading jobs'));
              }
              final data =
                  snapshot.data?.snapshot.value as Map<dynamic, dynamic>?;
              if (data == null || data.isEmpty) {
                return const Center(child: Text('No jobs created'));
              }
              return ListView(
                children: data.entries.map((entry) {
                  final job = entry.value as Map<dynamic, dynamic>;
                  return ListTile(
                    title: Text(job['title']),
                    subtitle: Text(
                      'Pay: BDT${job['pay']?.toStringAsFixed(2) ?? '0.00'} | Category: ${job['category']}',
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<String> _fetchUsername(String userId) async {
    final snapshot = await _dbRef
        .child('users')
        .child(userId)
        .child('username')
        .once();
    return snapshot.snapshot.value as String? ?? 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    THelperFunctions.isDarkMode(context);

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(TTexts.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => _scaffoldKey.currentState!.openEndDrawer(),
          ),
        ],
      ),
      endDrawer: Drawer(
        child: Padding(
          padding: const EdgeInsets.all(Tsizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'User Reviews (TBD)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Divider(thickness: 1.0),
              ListTile(
                leading: const Icon(Icons.list_alt),
                title: const Text('Job Applications'),
                onTap: () {
                  Navigator.pop(context);
                  _showJobApplications();
                },
              ),
              ListTile(
                leading: const Icon(Icons.work),
                title: const Text('Jobs Created'),
                onTap: () {
                  Navigator.pop(context);
                  _showJobsCreated();
                },
              ),
              ListTile(
                leading: const Icon(Icons.rate_review),
                title: const Text('Review Workers'),
                onTap: () {
                  Navigator.pop(context);
                  _showReviewWorkers();
                },
              ),
              ListTile(
                leading: const Icon(Icons.favorite),
                title: const Text('Favourite Workers'),
                onTap: () {
                  Navigator.pop(context);
                  _showFavouriteWorkers();
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Log Out'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.support),
                title: const Text('Support'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SupportScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: TSpacingStyle.paddingWithAppBarHeight,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(labelText: 'Job Title'),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter job title' : null,
                ),
                const SizedBox(height: Tsizes.spaceBtwInputFields),
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(labelText: 'Description'),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter description' : null,
                ),
                const SizedBox(height: Tsizes.spaceBtwInputFields),
                TextFormField(
                  controller: _payController,
                  decoration: InputDecoration(labelText: 'Pay (BDT)'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value!.isEmpty ? 'Enter pay' : null,
                ),
                const SizedBox(height: Tsizes.spaceBtwInputFields),
                TextFormField(
                  controller: _locationController,
                  decoration: InputDecoration(labelText: 'Location'),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter location' : null,
                ),
                const SizedBox(height: Tsizes.spaceBtwInputFields),
                DropdownButton<String>(
                  value: _selectedCategory,
                  items: _categories.map((String category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedCategory = newValue!;
                      if (newValue == 'Other') {
                        _showCustomCategoryDialog();
                      }
                    });
                  },
                ),
                if (_selectedCategory == 'Other')
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Tsizes.sm),
                    child: TextFormField(
                      controller: _customCategoryController,
                      decoration: InputDecoration(
                        labelText: 'Enter Custom Category',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value!.isEmpty
                          ? 'Please enter a custom category'
                          : null,
                    ),
                  ),
                const SizedBox(height: Tsizes.spaceBtwSections),
                ElevatedButton(
                  onPressed: _postJob,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40.0,
                      vertical: Tsizes.md,
                    ),
                  ),
                  child: const Text('Post Job'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCustomCategoryDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Enter Custom Category'),
          content: TextField(
            controller: _customCategoryController,
            decoration: const InputDecoration(
              hintText: 'e.g., Photography, Gardening',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (_customCategoryController.text.isNotEmpty) {
                  setState(() {
                    _selectedCategory = _customCategoryController.text;
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}

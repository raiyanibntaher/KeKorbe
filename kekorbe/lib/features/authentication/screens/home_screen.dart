import 'package:flutter/material.dart';
import 'package:kekorbe/common/styles/spacing_styles.dart';
import 'package:kekorbe/utils/constants/sizes.dart';
import 'package:kekorbe/utils/constants/text_strings.dart';
import 'package:kekorbe/utils/helpers/helper_functions.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kekorbe/features/authentication/screens/login/login.dart';
import 'package:kekorbe/features/authentication/screens/support_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  double _minPayFilter = 0.0;
  String _selectedCategory = 'All';
  List<Map<String, dynamic>> _jobs = [];
  List<Map<String, dynamic>> _filteredJobs = [];
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
  final User? _user = FirebaseAuth.instance.currentUser;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<String> _categories = [
    'All',
    'Errands',
    'Repairs',
    'Online Research',
    'Admin Tasks',
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterJobs);
    _fetchJobs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchJobs() {
    _dbRef.child('jobs').onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        _jobs = data.entries.map((entry) {
          return {
            'key': entry.key,
            'title': entry.value['title'],
            'pay': entry.value['pay'],
            'description': entry.value['description'],
            'location': entry.value['location'],
            'userId': entry.value['userId'],
            'category': entry.value['category'] ?? 'Uncategorized',
          };
        }).toList();
        _filterJobs();
      }
    });
  }

  void _filterJobs() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredJobs = _jobs.where((job) {
        bool matchesTitle = job['title'].toLowerCase().contains(query);
        bool matchesPay = job['pay'] >= _minPayFilter;
        bool matchesCategory =
            _selectedCategory == 'All' || job['category'] == _selectedCategory;
        return matchesTitle && matchesPay && matchesCategory;
      }).toList();
    });
  }

  void _showJobDetails(Map<String, dynamic> job) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        content: Container(
          constraints: const BoxConstraints(maxHeight: 300.0),
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Title: ${job['title']}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: Tsizes.sm),
                      Text(
                        'Description: ${job['description']}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: Tsizes.sm),
                      Text(
                        'Pay: BDT${job['pay']?.toStringAsFixed(2) ?? '0.00'}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: Tsizes.sm),
                      Text(
                        'Location: ${job['location']}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: Tsizes.sm),
                      Text(
                        'Category: ${job['category']}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: Tsizes.sm),
                      FutureBuilder<String>(
                        future: _fetchUsername(job['userId']),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Text(
                              'Posted by: Loading...',
                              style: Theme.of(context).textTheme.bodyMedium,
                            );
                          }
                          return Text(
                            'Posted by: ${snapshot.data ?? 'Unknown'}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          );
                        },
                      ),
                      const SizedBox(height: Tsizes.spaceBtwSections),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () async {
                              if (_user != null) {
                                await _dbRef
                                    .child('applied_jobs')
                                    .child(_user.uid)
                                    .child(job['key'])
                                    .set(job);
                                Map<String, dynamic> applicantDetails =
                                    await _fetchApplicantDetails(_user.uid);
                                await _dbRef
                                    .child('applications')
                                    .child(job['key'])
                                    .child(_user.uid)
                                    .set(applicantDetails);
                                await _dbRef
                                    .child('mock_escrow')
                                    .child(job['key'])
                                    .set({
                                      'amount': job['pay'],
                                      'status': 'held',
                                      'poster_uid': job['userId'],
                                      'worker_uid': _user.uid,
                                    });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Applied!')),
                                );
                              }
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                                vertical: Tsizes.md,
                              ),
                            ),
                            child: const Text('Apply Now'),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              if (_user != null) {
                                await _dbRef
                                    .child('saved_jobs')
                                    .child(_user.uid)
                                    .child(job['key'])
                                    .set(job);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Job Saved!')),
                                );
                              }
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                                vertical: Tsizes.md,
                              ),
                            ),
                            child: const Text('Save Job'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 16.0,
                right: 16.0,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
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

  Future<Map<String, dynamic>> _fetchApplicantDetails(String uid) async {
    final snapshot = await _dbRef.child('users').child(uid).once();
    final data = snapshot.snapshot.value as Map<dynamic, dynamic>? ?? {};
    return {
      'username': data['username'] ?? 'Unknown',
      'email': data['email'] ?? 'Unknown',
      'phoneNumber': data['phoneNumber'] ?? 'Unknown',
      'area': data['area'] ?? 'Unknown',
      'skills': data['skills'] ?? 'Unknown',
    };
  }

  void _showAppliedJobs() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Applied Jobs')),
          body: FutureBuilder(
            future: _dbRef.child('applied_jobs').child(_user!.uid).once(),
            builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(child: Text('Error loading applied jobs'));
              }
              final data =
                  snapshot.data?.snapshot.value as Map<dynamic, dynamic>?;
              if (data == null || data.isEmpty) {
                return const Center(child: Text('No applied jobs'));
              }
              return ListView(
                children: data.entries.map((entry) {
                  final job = entry.value as Map<dynamic, dynamic>;
                  final jobKey = entry.key;
                  return ListTile(
                    title: Text(job['title']),
                    subtitle: Text(
                      'Pay: BDT${job['pay']?.toStringAsFixed(2) ?? '0.00'} | Category: ${job['category']}',
                    ),
                    trailing: ElevatedButton(
                      onPressed: () async {
                        await _dbRef
                            .child('applied_jobs')
                            .child(_user.uid)
                            .child(jobKey)
                            .remove();
                        await _dbRef
                            .child('applications')
                            .child(jobKey)
                            .child(_user.uid)
                            .remove();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Unapplied!')),
                        );
                        setState(() {});
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: Tsizes.sm,
                        ),
                      ),
                      child: const Text('Unapply'),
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

  void _showSavedJobs() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Saved Jobs')),
          body: FutureBuilder(
            future: _dbRef.child('saved_jobs').child(_user!.uid).once(),
            builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(child: Text('Error loading saved jobs'));
              }
              final data =
                  snapshot.data?.snapshot.value as Map<dynamic, dynamic>?;
              if (data == null || data.isEmpty) {
                return const Center(child: Text('No saved jobs'));
              }
              return ListView(
                children: data.entries.map((entry) {
                  final job = entry.value as Map<dynamic, dynamic>;
                  final jobKey = entry.key;
                  return ListTile(
                    title: Text(job['title']),
                    subtitle: Text(
                      'Pay: BDT${job['pay']?.toStringAsFixed(2) ?? '0.00'} | Category: ${job['category']}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            await _dbRef
                                .child('applied_jobs')
                                .child(_user.uid)
                                .child(jobKey)
                                .set(job);
                            Map<String, dynamic> applicantDetails =
                                await _fetchApplicantDetails(_user.uid);
                            await _dbRef
                                .child('applications')
                                .child(jobKey)
                                .child(_user.uid)
                                .set(applicantDetails);
                            await _dbRef
                                .child('mock_escrow')
                                .child(job['key'])
                                .set({
                                  'amount': job['pay'],
                                  'status': 'held',
                                  'poster_uid': job['userId'],
                                  'worker_uid': _user.uid,
                                });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Applied! Payment Held: BDT${job['pay']?.toStringAsFixed(2) ?? '0.00'}',
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: Tsizes.sm,
                            ),
                          ),
                          child: const Text('Apply'),
                        ),
                        const SizedBox(width: Tsizes.sm),
                        ElevatedButton(
                          onPressed: () async {
                            await _dbRef
                                .child('saved_jobs')
                                .child(_user.uid)
                                .child(jobKey)
                                .remove();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Unsaved!')),
                            );
                            setState(() {});
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: Tsizes.sm,
                            ),
                          ),
                          child: const Text('Unsave'),
                        ),
                      ],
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

  void _showCompletedJobs() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Completed Jobs')),
          body: FutureBuilder(
            future: _dbRef.child('completed_jobs').child(_user!.uid).once(),
            builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(
                  child: Text('Error loading completed jobs'),
                );
              }
              final data =
                  snapshot.data?.snapshot.value as Map<dynamic, dynamic>?;
              if (data == null || data.isEmpty) {
                return const Center(child: Text('No completed jobs'));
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

  void _showTotalIncome() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Total Income')),
          body: Padding(
            padding: const EdgeInsets.all(Tsizes.defaultSpace),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FutureBuilder<double>(
                  future: _fetchLifetimeIncome(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Text(
                        'Lifetime Earnings: Loading...',
                        style: TextStyle(fontSize: 18),
                      );
                    }
                    return Text(
                      'Lifetime Earnings: BDT${snapshot.data?.toStringAsFixed(2) ?? '0.00'}',
                      style: Theme.of(context).textTheme.titleMedium,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<double> _fetchLifetimeIncome() async {
    if (_user != null) {
      final snapshot = await _dbRef
          .child('income')
          .child(_user.uid)
          .child('lifetime')
          .once();
      return snapshot.snapshot.value as double? ?? 0.0;
    }
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);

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
                leading: const Icon(Icons.work),
                title: const Text('Applied Jobs'),
                onTap: () {
                  Navigator.pop(context);
                  _showAppliedJobs();
                },
              ),
              ListTile(
                leading: const Icon(Icons.bookmark),
                title: const Text('Saved Jobs'),
                onTap: () {
                  Navigator.pop(context);
                  _showSavedJobs();
                },
              ),
              ListTile(
                leading: const Icon(Icons.check_circle),
                title: const Text('Completed Jobs'),
                onTap: () {
                  Navigator.pop(context);
                  _showCompletedJobs();
                },
              ),
              ListTile(
                leading: const Icon(Icons.attach_money),
                title: const Text('Total Income'),
                onTap: () {
                  Navigator.pop(context);
                  _showTotalIncome();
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
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search jobs...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          Tsizes.cardRadiusLg,
                        ),
                      ),
                      filled: true,
                      fillColor: dark ? Colors.grey[800] : Colors.grey[200],
                    ),
                  ),
                ),
                const SizedBox(width: Tsizes.sm),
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
                      _filterJobs();
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () async {
                    double currentMinPay = _minPayFilter;
                    double? newMinPay = await showDialog<double>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Filter by Minimum Pay'),
                        content: TextField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: 'Enter minimum pay (BDT)',
                          ),
                          onChanged: (value) =>
                              _minPayFilter = double.tryParse(value) ?? 0.0,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context, _minPayFilter);
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                                vertical: Tsizes.md,
                              ),
                            ),
                            child: const Text('Apply'),
                          ),
                          TextButton(
                            onPressed: () {
                              _minPayFilter = 0.0;
                              Navigator.pop(context, _minPayFilter);
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                                vertical: Tsizes.md,
                              ),
                            ),
                            child: const Text('Reset Filter'),
                          ),
                        ],
                      ),
                    );
                    if (newMinPay != null) {
                      setState(() => _minPayFilter = newMinPay);
                      _filterJobs();
                    } else {
                      setState(() => _minPayFilter = currentMinPay);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: Tsizes.spaceBtwSections),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredJobs.length,
                itemBuilder: (context, index) {
                  final job = _filteredJobs[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: Tsizes.spaceBtwItems),
                    child: ListTile(
                      title: Text(job['title']),
                      subtitle: Text(
                        'Pay: BDT${job['pay']?.toStringAsFixed(2) ?? '0.00'} | Category: ${job['category']}',
                      ),
                      onTap: () => _showJobDetails(job),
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

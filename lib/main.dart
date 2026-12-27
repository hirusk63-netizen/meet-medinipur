import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MeetMedinipurApp());
}

class MeetMedinipurApp extends StatelessWidget {
  const MeetMedinipurApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meet Medinipur',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE91E63),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F7FA),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasData) {
            return const MainNavigationScreen();
          }
          return const WelcomeScreen();
        },
      ),
    );
  }
}

class GirlLogoWidget extends StatelessWidget {
  final double size;
  const GirlLogoWidget({super.key, this.size = 84});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF1E7A), Color(0xFF9C27B0), Color(0xFF4A148C)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE91E63).withOpacity(0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.face_3, size: size * 0.65, color: Colors.white),
          Positioned(
            right: size * 0.14,
            bottom: size * 0.14,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(Icons.favorite, size: size * 0.18, color: const Color(0xFFE91E63)),
            ),
          ),
        ],
      ),
    );
  }
}

bool checkUserPremium(Map<String, dynamic> userData) {
  final expiry = userData['premiumUntil'];
  if (expiry is Timestamp) {
    return expiry.toDate().isAfter(DateTime.now());
  }
  return userData['isPremium'] == true;
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              const GirlLogoWidget(size: 96),
              const SizedBox(height: 16),
              const Text(
                'Meet Medinipur',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF1A1A2E)),
              ),
              const SizedBox(height: 8),
              const Text(
                'Meet locals nearby • Chat & Date safely',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.black54),
              ),
              const Spacer(flex: 2),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OnboardingSignupScreen())),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE91E63),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text('Sign up', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Do you already have an account?', style: TextStyle(color: Colors.black54, fontSize: 14)),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1A1A2E),
                  side: const BorderSide(color: Color(0xFFE91E63), width: 1.5),
                  padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('Log in', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const Spacer(),
              const Text(
                'By signing up, you confirm you are 18+ and accept our Terms & Privacy Policy.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.black45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool loading = false;

  Future<void> _login() async {
    setState(() => loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Welcome back!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('আপনার ইমেইল ও পাসওয়ার্ড দিয়ে লগইন করুন।', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 28),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'Email address',
                filled: true,
                fillColor: const Color(0xFFF5F3F7),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'Password',
                filled: true,
                fillColor: const Color(0xFFF5F3F7),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: loading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Log in', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingSignupScreen extends StatefulWidget {
  const OnboardingSignupScreen({super.key});

  @override
  State<OnboardingSignupScreen> createState() => _OnboardingSignupScreenState();
}

class _OnboardingSignupScreenState extends State<OnboardingSignupScreen> {
  int step = 0;
  final int totalSteps = 7;

  final _nameCtrl = TextEditingController();
  final _ddCtrl = TextEditingController();
  final _mmCtrl = TextEditingController();
  final _yyyyCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  String gender = 'Male';
  String maritalStatus = 'Unmarried';
  String intent = 'Dating';
  String lookingFor = 'Women';
  String area = 'Medinipur Town';
  String? photoBase64;
  bool loading = false;

  final areas = ['Medinipur Town', 'Kharagpur', 'Haldia', 'Digha', 'Tamluk', 'Ghatal'];

  int _calculateAge() {
    final d = int.tryParse(_ddCtrl.text.trim()) ?? 1;
    final m = int.tryParse(_mmCtrl.text.trim()) ?? 1;
    final y = int.tryParse(_yyyyCtrl.text.trim()) ?? 2000;
    final dob = DateTime(y, m, d);
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 300, maxHeight: 300, imageQuality: 60);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() => photoBase64 = base64Encode(bytes));
    }
  }

  void _nextStep() {
    if (step == 0 && _nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('অনুগ্রহ করে আপনার নাম লিখুন')));
      return;
    }
    if (step == 4) {
      final y = int.tryParse(_yyyyCtrl.text.trim()) ?? 0;
      if (y < 1940 || y > DateTime.now().year - 18) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('বয়স কমপক্ষে ১৮ বছর হতে হবে')));
        return;
      }
    }
    if (step < totalSteps - 1) {
      setState(() => step++);
    } else {
      _finishSignup();
    }
  }

  Future<void> _finishSignup() async {
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.trim().length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('সঠিক ইমেইল এবং কমপক্ষে ৬ অক্ষরের পাসওয়ার্ড দিন')));
      return;
    }
    setState(() => loading = true);
    try {
      final age = _calculateAge();
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
      await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'name': _nameCtrl.text.trim(),
        'age': age < 18 ? 18 : age,
        'gender': gender,
        'maritalStatus': maritalStatus,
        'intent': intent,
        'lookingFor': lookingFor,
        'area': area,
        'bio': _bioCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'photoBase64': photoBase64 ?? '',
        'extraPhotos': <String>[],
        'profession': '',
        'education': '',
        'religion': '',
        'height': '',
        'language': 'Bengali, English',
        'smoker': 'No',
        'drinking': 'No',
        'incognito': false,
        'isVerified': false,
        'isOnline': true,
        'isPremium': false,
        'isDemo': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget _radioOptionCard({
    required String title,
    String? subtitle,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFCE4EC) : const Color(0xFFF5F3F7),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? const Color(0xFFE91E63) : Colors.transparent, width: 1.5),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: iconColor ?? const Color(0xFFE91E63), size: 26),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  if (subtitle != null) Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.black54)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? const Color(0xFFE91E63) : Colors.black38,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = (step + 1) / totalSteps;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: progress, backgroundColor: const Color(0xFFF3E5F5), color: const Color(0xFFE91E63), minHeight: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                onPressed: () => step > 0 ? setState(() => step--) : Navigator.pop(context),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: _buildStepContent(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.centerRight,
                child: FloatingActionButton(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  onPressed: loading ? null : _nextStep,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Icon(step == totalSteps - 1 ? Icons.check : Icons.arrow_forward_ios),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("What's your name?", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('This name will be shown to other members.', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 48),
            TextField(
              controller: _nameCtrl,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: 'Username',
                filled: true,
                fillColor: const Color(0xFFF5F3F7),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('What gender & status are you?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            _radioOptionCard(title: 'Men (Male)', selected: gender == 'Male', onTap: () => setState(() => gender = 'Male')),
            _radioOptionCard(title: 'Women (Female)', selected: gender == 'Female', onTap: () => setState(() => gender = 'Female')),
            const Divider(height: 28),
            const Text('Marital Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _radioOptionCard(title: 'Unmarried', selected: maritalStatus == 'Unmarried', onTap: () => setState(() => maritalStatus = 'Unmarried')),
            _radioOptionCard(title: 'Married', selected: maritalStatus == 'Married', onTap: () => setState(() => maritalStatus = 'Married')),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('What are you here for?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            _radioOptionCard(title: 'Friendship', subtitle: 'Make new friends', icon: Icons.chat_bubble, iconColor: Colors.indigo, selected: intent == 'Friendship', onTap: () => setState(() => intent = 'Friendship')),
            _radioOptionCard(title: 'Dating', subtitle: 'Find a partner', icon: Icons.favorite, iconColor: const Color(0xFFE91E63), selected: intent == 'Dating', onTap: () => setState(() => intent = 'Dating')),
            _radioOptionCard(title: 'Open to Anything', subtitle: 'Not sure yet', icon: Icons.local_cafe, iconColor: Colors.amber[800], selected: intent == 'Open to Anything', onTap: () => setState(() => intent = 'Open to Anything')),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Who are you looking for?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 36),
            _radioOptionCard(title: 'Men', selected: lookingFor == 'Men', onTap: () => setState(() => lookingFor = 'Men')),
            _radioOptionCard(title: 'Women', selected: lookingFor == 'Women', onTap: () => setState(() => lookingFor = 'Women')),
            _radioOptionCard(title: 'All genders', selected: lookingFor == 'All genders', onTap: () => setState(() => lookingFor = 'All genders')),
          ],
        );
      case 4:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('How old are you?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 48),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: const Color(0xFFF5F3F7), borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Expanded(child: TextField(controller: _ddCtrl, keyboardType: TextInputType.number, maxLength: 2, textAlign: TextAlign.center, decoration: const InputDecoration(hintText: 'DD', counterText: '', border: InputBorder.none))),
                  const Text('/', style: TextStyle(fontSize: 20, color: Colors.black38)),
                  Expanded(child: TextField(controller: _mmCtrl, keyboardType: TextInputType.number, maxLength: 2, textAlign: TextAlign.center, decoration: const InputDecoration(hintText: 'MM', counterText: '', border: InputBorder.none))),
                  const Text('/', style: TextStyle(fontSize: 20, color: Colors.black38)),
                  Expanded(flex: 2, child: TextField(controller: _yyyyCtrl, keyboardType: TextInputType.number, maxLength: 4, textAlign: TextAlign.center, decoration: const InputDecoration(hintText: 'YYYY', counterText: '', border: InputBorder.none))),
                ],
              ),
            ),
          ],
        );
      case 5:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('See people nearby!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: CircleAvatar(
                  radius: 52,
                  backgroundColor: const Color(0xFFFCE4EC),
                  backgroundImage: (photoBase64 != null && photoBase64!.isNotEmpty) ? MemoryImage(base64Decode(photoBase64!)) : null,
                  child: (photoBase64 == null || photoBase64!.isEmpty)
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, size: 30, color: Color(0xFFE91E63)),
                            SizedBox(height: 4),
                            Text('Add Photo', style: TextStyle(fontSize: 11, color: Color(0xFFE91E63))),
                          ],
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              value: area,
              decoration: InputDecoration(
                labelText: 'I live in',
                filled: true,
                fillColor: const Color(0xFFF5F3F7),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
              items: areas.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
              onChanged: (v) => setState(() => area = v!),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _bioCtrl,
              decoration: InputDecoration(
                hintText: 'My bio (নিজের সম্পর্কে লিখুন)',
                filled: true,
                fillColor: const Color(0xFFF5F3F7),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Create your account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'Email address',
                filled: true,
                fillColor: const Color(0xFFF5F3F7),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'Create Password (min 6 chars)',
                filled: true,
                fillColor: const Color(0xFFF5F3F7),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ],
        );
    }
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setOnlineStatus(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _setOnlineStatus(false);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _setOnlineStatus(true);
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      _setOnlineStatus(false);
    }
  }

  Future<void> _setOnlineStatus(bool status) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({'isOnline': status}, SetOptions(merge: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const DiscoverTab(),
      const CommunitiesTab(),
      MatchesTab(onGoPremium: () => setState(() => _index = 3)),
      const PremiumTab(),
      ProfileDashboardTab(onGoPremium: () => setState(() => _index = 3)),
    ];

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFFD81B60), Color(0xFF7B1FA2)]),
          ),
        ),
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            GirlLogoWidget(size: 34),
            SizedBox(width: 10),
            Text('Meet Medinipur', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _setOnlineStatus(false);
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.style), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.groups), label: 'Communities'),
          NavigationDestination(icon: Icon(Icons.chat_bubble), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.workspace_premium, color: Colors.amber), label: 'VIP'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class DiscoverTab extends StatefulWidget {
  const DiscoverTab({super.key});

  @override
  State<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<DiscoverTab> {
  String filterArea = 'All';
  String filterGender = 'All';
  String filterMarital = 'All';
  bool onlyOnline = false;

  final areas = ['All', 'Medinipur Town', 'Kharagpur', 'Haldia', 'Digha', 'Tamluk', 'Ghatal'];
  final genders = ['All', 'Male', 'Female'];
  final maritalOptions = ['All', 'Unmarried', 'Married'];

  Future<void> _likeUser(Map<String, dynamic> targetUser) async {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    final targetUid = targetUser['uid'];
    await FirebaseFirestore.instance.collection('likes').doc('${myUid}_$targetUid').set({
      'from': myUid,
      'to': targetUid,
      'timestamp': FieldValue.serverTimestamp(),
    });

    final reverseLike = await FirebaseFirestore.instance.collection('likes').doc('${targetUid}_$myUid').get();
    final isDemo = targetUser['isDemo'] == true;

    if (reverseLike.exists || isDemo) {
      final ids = [myUid, targetUid]..sort();
      final matchId = '${ids[0]}_${ids[1]}';
      await FirebaseFirestore.instance.collection('matches').doc(matchId).set({
        'users': ids,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('🎉 ${targetUser['name']}-এর সাথে Match হয়েছে! Chat ট্যাবে গিয়ে কথা বলুন।')),
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❤️ ${targetUser['name']}-কে Like পাঠানো হয়েছে')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: filterArea,
                  decoration: const InputDecoration(labelText: 'এলাকা', filled: true, fillColor: Colors.white, border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
                  items: areas.map((a) => DropdownMenuItem(value: a, child: Text(a, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) => setState(() => filterArea = v!),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: filterGender,
                  decoration: const InputDecoration(labelText: 'Gender', filled: true, fillColor: Colors.white, border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
                  items: genders.map((g) => DropdownMenuItem(value: g, child: Text(g, style: const TextStyle(fontSize: 12)))).toList(),
                  onChanged: (v) => setState(() => filterGender = v!),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: filterMarital,
                  decoration: const InputDecoration(labelText: 'Status', filled: true, fillColor: Colors.white, border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
                  items: maritalOptions.map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) => setState(() => filterMarital = v!),
                ),
              ),
            ],
          ),
        ),
        SwitchListTile(
          title: const Text('শুধু যারা এখন Online আছে তাদের দেখান', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          value: onlyOnline,
          dense: true,
          onChanged: (v) => setState(() => onlyOnline = v),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final docs = snapshot.data!.docs.where((d) {
                if (d.id == myUid) return false;
                final data = d.data() as Map<String, dynamic>;
                if (data['incognito'] == true) return false;
                if (filterArea != 'All' && data['area'] != filterArea) return false;
                if (filterGender != 'All' && (data['gender'] ?? 'Male') != filterGender) return false;
                if (filterMarital != 'All' && (data['maritalStatus'] ?? 'Unmarried') != filterMarital) return false;
                if (onlyOnline && data['isOnline'] != true) return false;
                return true;
              }).toList();

              if (docs.isEmpty) {
                return const Center(child: Text('এই ফিল্টারে কোনো ইউজার পাওয়া যায়নি।'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final isOnline = data['isOnline'] == true;
                  final gender = data['gender'] ?? 'Male';
                  final marital = data['maritalStatus'] ?? 'Unmarried';
                  final b64 = data['photoBase64'] as String? ?? '';
                  Uint8List? bytes;
                  if (b64.isNotEmpty) {
                    try {
                      bytes = base64Decode(b64);
                    } catch (_) {}
                  }
                  return Card(
                    color: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    margin: const EdgeInsets.only(bottom: 14),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 32,
                                    backgroundColor: gender == 'Female' ? const Color(0xFFE91E63) : const Color(0xFF6A1B9A),
                                    backgroundImage: bytes != null ? MemoryImage(bytes) : null,
                                    child: bytes == null
                                        ? Text((data['name'] ?? 'U')[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 22))
                                        : null,
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 15,
                                      height: 15,
                                      decoration: BoxDecoration(color: isOnline ? Colors.green : Colors.grey, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(child: Text('${data['name']}, ${data['age']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                                        if (data['isVerified'] == true)
                                          const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.verified, color: Colors.blue, size: 18)),
                                      ],
                                    ),
                                    Text('📍 ${data['area']} • ${isOnline ? "🟢 Online now" : "⚪ Offline"}', style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      spacing: 6,
                                      children: [
                                        Chip(label: Text(gender, style: const TextStyle(fontSize: 11)), visualDensity: VisualDensity.compact),
                                        Chip(label: Text(marital, style: const TextStyle(fontSize: 11)), visualDensity: VisualDensity.compact),
                                        if ((data['profession'] ?? '').toString().isNotEmpty)
                                          Chip(label: Text(data['profession'], style: const TextStyle(fontSize: 11)), visualDensity: VisualDensity.compact),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (val) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(val == 'block' ? 'ইউজার ব্লক করা হয়েছে।' : 'রিপোর্ট জমা হয়েছে।'))),
                                itemBuilder: (_) => const [
                                  PopupMenuItem(value: 'report', child: Text('Report User')),
                                  PopupMenuItem(value: 'block', child: Text('Block User')),
                                ],
                              ),
                            ],
                          ),
                          if ((data['bio'] ?? '').toString().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(data['bio']),
                          ],
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton.icon(
                              onPressed: () => _likeUser(data),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E63), foregroundColor: Colors.white),
                              icon: const Icon(Icons.favorite, size: 18),
                              label: const Text('Like & Match'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class CommunitiesTab extends StatelessWidget {
  const CommunitiesTab({super.key});

  static final List<Map<String, dynamic>> _groups = [
    {'id': 'medinipur_friends', 'title': 'Medinipur Town & Kharagpur Adda', 'desc': 'স্থানীয় বন্ধুদের সাথে আড্ডা ও পরিচিত হওয়ার কমিউনিটি।', 'members': '2.4K', 'icon': Icons.location_city},
    {'id': 'digha_travel', 'title': 'Digha & Mandarmani Travel Lovers', 'desc': 'ভ্রমণ ও ফটোগ্রাফি ভালোবাসেন এমন মানুষদের গ্রুপ।', 'members': '1.8K', 'icon': Icons.beach_access},
    {'id': 'music_movies', 'title': 'Bengali Music, Movies & Books', 'desc': 'গান, সিনেমা ও বই নিয়ে আলোচনা করার জায়গা।', 'members': '3.1K', 'icon': Icons.music_note},
    {'id': 'serious_dating', 'title': 'Serious Relationship & Marriage', 'desc': 'যারা জীবনসঙ্গী বা দীর্ঘমেয়াদী সম্পর্ক খুঁজছেন।', 'members': '1.2K', 'icon': Icons.favorite},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _groups.length,
      itemBuilder: (context, index) {
        final g = _groups[index];
        return Card(
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: const Color(0xFFFCE4EC),
                      child: Icon(g['icon'] as IconData, color: const Color(0xFFE91E63), size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g['title'], style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                          Text('${g['members']} Members', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(g['desc'], style: const TextStyle(color: Colors.black87)),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CommunityChatScreen(groupId: g['id'], groupTitle: g['title'])),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE91E63),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    child: const Text('Join Community', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CommunityChatScreen extends StatefulWidget {
  final String groupId;
  final String groupTitle;
  const CommunityChatScreen({super.key, required this.groupId, required this.groupTitle});

  @override
  State<CommunityChatScreen> createState() => _CommunityChatScreenState();
}

class _CommunityChatScreenState extends State<CommunityChatScreen> {
  final _ctrl = TextEditingController();

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final name = userDoc.data()?['name'] ?? 'Member';
    await FirebaseFirestore.instance.collection('communities').doc(widget.groupId).collection('posts').add({
      'sender': uid,
      'senderName': name,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.groupTitle, style: const TextStyle(fontSize: 16))),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('communities').doc(widget.groupId).collection('posts').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) return const Center(child: Text('এই কমিউনিটিতে প্রথম মেসেজ দিন!'));
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final m = docs[index].data() as Map<String, dynamic>;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(m['senderName'] ?? 'Member', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFE91E63))),
                        subtitle: Text(m['text'] ?? '', style: const TextStyle(fontSize: 15, color: Colors.black87)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(child: TextField(controller: _ctrl, decoration: const InputDecoration(hintText: 'কমিউনিটিতে লিখুন...', filled: true, fillColor: Colors.white, border: OutlineInputBorder()))),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MatchesTab extends StatelessWidget {
  final VoidCallback onGoPremium;
  const MatchesTab({super.key, required this.onGoPremium});

  void _showPaywallDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('👑 VIP মেম্বারশিপ প্রয়োজন'),
        content: const Text('আনলিমিটেড চ্যাট, অডিও কল এবং ভিডিও কল চালু করতে মাত্র ₹১৯ (সাপ্তাহিক), ₹৪৯ (মাসিক) বা ₹৯৯ (৩ মাসিক) প্যাক নিন।'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('পরে নেব')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              onGoPremium();
            },
            child: const Text('প্ল্যান দেখুন'),
          ),
        ],
      ),
    );
  }

  Future<void> _startCall(BuildContext context, String matchId, bool isVideo) async {
    final roomName = 'MeetMedinipur_${matchId.replaceAll('_', '')}';
    final modeParam = isVideo ? '' : '#config.startWithVideoMuted=true';
    final url = Uri.parse('https://jit.si');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('কল শুরু করা যায়নি।')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(myUid).snapshots(),
      builder: (context, mySnap) {
        final myData = mySnap.data?.data() as Map<String, dynamic>? ?? {};
        final isPremium = checkUserPremium(myData);

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('matches').where('users', arrayContains: myUid).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final matches = snapshot.data!.docs;
            if (matches.isEmpty) {
              return const Center(child: Text('এখনো কোনো Match হয়নি। Discover থেকে Like দিলে চ্যাট ও কল চালু হবে!'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: matches.length,
              itemBuilder: (context, index) {
                final matchDoc = matches[index];
                final users = List<String>.from(matchDoc['users']);
                final otherUid = users.firstWhere((id) => id != myUid);
                return FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance.collection('users').doc(otherUid).get(),
                  builder: (context, userSnap) {
                    if (!userSnap.hasData) return const ListTile(title: Text('Loading...'));
                    final u = userSnap.data!.data() as Map<String, dynamic>? ?? {};
                    final isOnline = u['isOnline'] == true;
                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: isOnline ? Colors.green : Colors.grey, child: const Icon(Icons.person, color: Colors.white)),
                        title: Text('${u['name'] ?? 'User'} (${u['maritalStatus'] ?? ''})', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${u['area'] ?? ''} • ${isOnline ? "🟢 Online" : "⚪ Offline"}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: Icon(Icons.call, color: isPremium ? Colors.green : Colors.grey), onPressed: () => isPremium ? _startCall(context, matchDoc.id, false) : _showPaywallDialog(context)),
                            IconButton(icon: Icon(Icons.videocam, color: isPremium ? const Color(0xFFE91E63) : Colors.grey), onPressed: () => isPremium ? _startCall(context, matchDoc.id, true) : _showPaywallDialog(context)),
                            IconButton(
                              icon: Icon(Icons.chat, color: isPremium ? const Color(0xFF7B1FA2) : Colors.grey),
                              onPressed: () {
                                if (!isPremium) {
                                  _showPaywallDialog(context);
                                  return;
                                }
                                Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(matchId: matchDoc.id, partnerName: u['name'] ?? 'Chat')));
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String matchId;
  final String partnerName;
  const ChatScreen({super.key, required this.matchId, required this.partnerName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();
    await FirebaseFirestore.instance.collection('matches').doc(widget.matchId).collection('messages').add({
      'sender': FirebaseAuth.instance.currentUser!.uid,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _startCall(bool isVideo) async {
    final roomName = 'MeetMedinipur_${widget.matchId.replaceAll('_', '')}';
    final modeParam = isVideo ? '' : '#config.startWithVideoMuted=true';
    final url = Uri.parse('https://jit.si');
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.partnerName),
        actions: [
          IconButton(icon: const Icon(Icons.call, color: Colors.green), onPressed: () => _startCall(false)),
          IconButton(icon: const Icon(Icons.videocam, color: Color(0xFFE91E63)), onPressed: () => _startCall(true)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('matches').doc(widget.matchId).collection('messages').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final msgs = snapshot.data!.docs;
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: msgs.length,
                  itemBuilder: (context, index) {
                    final m = msgs[index].data() as Map<String, dynamic>;
                    final isMe = m['sender'] == myUid;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isMe ? const Color(0xFFE91E63) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(m['text'] ?? '', style: TextStyle(color: isMe ? Colors.white : Colors.black87)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(child: TextField(controller: _msgCtrl, decoration: const InputDecoration(hintText: 'মেসেজ লিখুন...', filled: true, fillColor: Colors.white, border: OutlineInputBorder()))),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PremiumTab extends StatefulWidget {
  const PremiumTab({super.key});

  @override
  State<PremiumTab> createState() => _PremiumTabState();
}

class _PremiumTabState extends State<PremiumTab> {
  final InAppPurchase _iap = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _sub;
  List<ProductDetails> _products = [];
  bool _storeAvailable = false;

  static const Map<String, int> _planDays = {'weekly_19': 7, 'monthly_49': 30, 'quarterly_99': 90};

  @override
  void initState() {
    super.initState();
    _sub = _iap.purchaseStream.listen(_onPurchaseUpdate);
    _initStore();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  Future<void> _initStore() async {
    final available = await _iap.isAvailable();
    if (!available) return;
    final response = await _iap.queryProductDetails(_planDays.keys.toSet());
    if (mounted) {
      setState(() {
        _storeAvailable = available;
        _products = response.productDetails;
      });
    }
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.status == PurchaseStatus.purchased || p.status == PurchaseStatus.restored) {
        final days = _planDays[p.productID] ?? 7;
        await _activatePremiumDays(days, p.productID);
        if (p.pendingCompletePurchase) await _iap.completePurchase(p);
      }
    }
  }

  Future<void> _activatePremiumDays(int days, String planId) async {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    final expiry = DateTime.now().add(Duration(days: days));
    await FirebaseFirestore.instance.collection('users').doc(myUid).set({
      'isPremium': true,
      'planId': planId,
      'premiumUntil': Timestamp.fromDate(expiry),
    }, SetOptions(merge: true));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('🎉 $days দিনের জন্য VIP মেম্বারশিপ চালু হয়েছে!')));
    }
  }

  Future<void> _buyPlan(String productId) async {
    final match = _products.where((p) => p.id == productId).toList();
    if (_storeAvailable && match.isNotEmpty) {
      await _iap.buyConsumable(purchaseParam: PurchaseParam(productDetails: match.first));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Google Play Store-এ প্রোডাক্ট লাইভ হলে এখান থেকে সরাসরি পেমেন্ট কাজ করবে।')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(myUid).snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        final isPremium = checkUserPremium(data);
        final expiry = data['premiumUntil'] is Timestamp ? (data['premiumUntil'] as Timestamp).toDate() : null;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF4A148C), Color(0xFFE91E63)]),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.workspace_premium, size: 52, color: Colors.amber),
                    const SizedBox(height: 8),
                    Text(
                      isPremium ? '✅ VIP মেম্বারশিপ চালু আছে' : 'Unlock Premium — Special Offer!',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isPremium && expiry != null
                          ? 'মেয়াদ শেষ হবে: ${expiry.day}/${expiry.month}/${expiry.year}'
                          : 'আনলিমিটেড চ্যাট, অডিও কল, ভিডিও কল ও Incognito Mode আনলক করুন',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _planCard('সাপ্তাহিক প্যাক (Weekly)', '₹১৯', '৭ দিনের জন্য সব ফিচার আনলক', 'ট্রায়াল প্যাক', () => _buyPlan('weekly_19')),
              _planCard('মাসিক প্যাক (Monthly)', '₹৪৯', '৩০ দিনের জন্য আনলিমিটেড চ্যাট ও কল', 'জনপ্রিয়', () => _buyPlan('monthly_49')),
              _planCard('৩ মাসিক প্যাক (Quarterly)', '₹৯৯', '৯০ দিনের জন্য আনলিমিটেড চ্যাট ও কল', 'সেরা সাশ্রয়', () => _buyPlan('quarterly_99')),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _activatePremiumDays(7, 'test_free'),
                icon: const Icon(Icons.science),
                label: const Text('ডেভেলপার টেস্ট: ৭ দিনের ফ্রি VIP চালু করে দেখুন'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _planCard(String title, String price, String duration, String badge, VoidCallback onTap) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: Colors.amber[100], borderRadius: BorderRadius.circular(8)),
                    child: Text(badge, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
                  ),
                  const SizedBox(height: 6),
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(duration, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E63), foregroundColor: Colors.white),
              child: Text(price, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileDashboardTab extends StatefulWidget {
  final VoidCallback onGoPremium;
  const ProfileDashboardTab({super.key, required this.onGoPremium});

  @override
  State<ProfileDashboardTab> createState() => _ProfileDashboardTabState();
}

class _ProfileDashboardTabState extends State<ProfileDashboardTab> {
  int _calculateScore(Map<String, dynamic> d) {
    int score = 20;
    if ((d['photoBase64'] ?? '').toString().isNotEmpty) score += 25;
    if ((d['bio'] ?? '').toString().isNotEmpty) score += 15;
    if ((d['profession'] ?? '').toString().isNotEmpty) score += 10;
    if ((d['education'] ?? '').toString().isNotEmpty) score += 10;
    if ((d['religion'] ?? '').toString().isNotEmpty) score += 10;
    if ((d['height'] ?? '').toString().isNotEmpty) score += 10;
    return score > 100 ? 100 : score;
  }

  Future<void> _addDemoProfiles() async {
    final samples = [
      {'uid': 'demo_1', 'name': 'Riya Sen (Sample)', 'age': 23, 'gender': 'Female', 'maritalStatus': 'Unmarried', 'intent': 'Dating', 'area': 'Medinipur Town', 'profession': 'Student', 'bio': 'গান শুনতে আর ঘুরতে ভালোবাসি।', 'isOnline': true, 'isVerified': true, 'isDemo': true},
      {'uid': 'demo_2', 'name': 'Ananya Das (Sample)', 'age': 26, 'gender': 'Female', 'maritalStatus': 'Married', 'intent': 'Friendship', 'area': 'Kharagpur', 'profession': 'Teacher', 'bio': 'Coffee lover & book reader.', 'isOnline': true, 'isVerified': true, 'isDemo': true},
      {'uid': 'demo_3', 'name': 'Priya Mondal (Sample)', 'age': 22, 'gender': 'Female', 'maritalStatus': 'Unmarried', 'intent': 'Dating', 'area': 'Haldia', 'profession': 'Designer', 'bio': 'নতুন বন্ধু খুঁজছি।', 'isOnline': false, 'isVerified': false, 'isDemo': true},
      {'uid': 'demo_4', 'name': 'Suman Roy (Sample)', 'age': 28, 'gender': 'Male', 'maritalStatus': 'Married', 'intent': 'Open to Anything', 'area': 'Digha', 'profession': 'Business', 'bio': 'সমুদ্র আর ফটোগ্রাফি খুব প্রিয়।', 'isOnline': true, 'isVerified': true, 'isDemo': true},
      {'uid': 'demo_5',

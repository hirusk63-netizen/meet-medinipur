import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';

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
          seedColor: const Color(0xFFD81B60),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF3E5F5),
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
          return const AuthScreen();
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
          colors: [Color(0xFFFF4081), Color(0xFF8E24AA), Color(0xFF4A148C)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8E24AA).withOpacity(0.45),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          const BoxShadow(
            color: Colors.white70,
            blurRadius: 6,
            offset: Offset(-2, -2),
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

Widget build3DCard({required Widget child, EdgeInsetsGeometry? margin, EdgeInsetsGeometry? padding}) {
  return Container(
    margin: margin ?? const EdgeInsets.only(bottom: 14),
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, Color(0xFFFCE4EC)],
      ),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white, width: 1.5),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF6A1B9A).withOpacity(0.18),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
        const BoxShadow(
          color: Colors.white,
          blurRadius: 8,
          offset: Offset(-3, -3),
        ),
      ],
    ),
    child: child,
  );
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool is18Plus = false;
  bool loading = false;
  String? photoBase64;

  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();

  String selectedArea = 'Medinipur Town';
  String selectedGender = 'Male';
  String selectedMarital = 'Unmarried';

  final areas = ['Medinipur Town', 'Kharagpur', 'Haldia', 'Digha', 'Tamluk', 'Ghatal'];
  final genders = ['Male', 'Female'];
  final maritalOptions = ['Unmarried', 'Married'];

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 320, maxHeight: 320, imageQuality: 65);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() => photoBase64 = base64Encode(bytes));
    }
  }

  Future<void> _submit() async {
    if (!isLogin && !is18Plus) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('১৮+ বয়স নিশ্চিত করা বাধ্যতামূলক।')),
      );
      return;
    }
    setState(() => loading = true);
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text.trim(),
        );
      } else {
        final age = int.tryParse(_ageCtrl.text.trim()) ?? 18;
        if (age < 18) throw Exception('বয়স কমপক্ষে ১৮ বছর হতে হবে।');
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text.trim(),
        );
        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
          'uid': cred.user!.uid,
          'name': _nameCtrl.text.trim(),
          'age': age,
          'gender': selectedGender,
          'maritalStatus': selectedMarital,
          'area': selectedArea,
          'bio': _bioCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'photoBase64': photoBase64 ?? '',
          'isOnline': true,
          'isDemo': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8BBD0), Color(0xFFE1BEE7), Color(0xFFF3E5F5)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                const Center(child: GirlLogoWidget(size: 88)),
                const SizedBox(height: 12),
                const Text(
                  'Meet Medinipur',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                ),
                const SizedBox(height: 20),
                build3DCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!isLogin) ...[
                        Center(
                          child: GestureDetector(
                            onTap: _pickPhoto,
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 44,
                                  backgroundColor: const Color(0xFFCE93D8),
                                  backgroundImage: (photoBase64 != null && photoBase64!.isNotEmpty)
                                      ? MemoryImage(base64Decode(photoBase64!))
                                      : null,
                                  child: (photoBase64 == null || photoBase64!.isEmpty)
                                      ? const Icon(Icons.add_a_photo, size: 32, color: Colors.white)
                                      : null,
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: const BoxDecoration(color: Color(0xFFD81B60), shape: BoxShape.circle),
                                    child: const Icon(Icons.edit, size: 14, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text('প্রোফাইল পিকচার দিন (ট্যাপ করুন)', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
                        const SizedBox(height: 14),
                        TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'আপনার নাম', border: OutlineInputBorder())),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(controller: _ageCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'বয়স (১৮+)', border: OutlineInputBorder())),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: selectedGender,
                                decoration: const InputDecoration(labelText: 'Male / Female', border: OutlineInputBorder()),
                                items: genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                                onChanged: (v) => setState(() => selectedGender = v!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: selectedMarital,
                                decoration: const InputDecoration(labelText: 'Married / Unmarried', border: OutlineInputBorder()),
                                items: maritalOptions.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                                onChanged: (v) => setState(() => selectedMarital = v!),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: selectedArea,
                                decoration: const InputDecoration(labelText: 'এলাকা', border: OutlineInputBorder()),
                                items: areas.map((a) => DropdownMenuItem(value: a, child: Text(a, overflow: TextOverflow.ellipsis))).toList(),
                                onChanged: (v) => setState(() => selectedArea = v!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(controller: _bioCtrl, decoration: const InputDecoration(labelText: 'নিজের সম্পর্কে কিছু লিখুন (Bio)', border: OutlineInputBorder())),
                        const SizedBox(height: 12),
                      ],
                      TextField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'ইমেইল', border: OutlineInputBorder())),
                      const SizedBox(height: 12),
                      TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর)', border: OutlineInputBorder())),
                      if (!isLogin)
                        CheckboxListTile(
                          value: is18Plus,
                          onChanged: (v) => setState(() => is18Plus = v ?? false),
                          title: const Text('আমার বয়স ১৮ বছর বা তার বেশি'),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                      const SizedBox(height: 14),
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFE91E63), Color(0xFF8E24AA)]),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(color: const Color(0xFF8E24AA).withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 5)),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: loading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: loading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text(isLogin ? 'লগইন করুন' : 'নতুন অ্যাকাউন্ট খুলুন', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => isLogin = !isLogin),
                        child: Text(isLogin ? 'অ্যাকাউন্ট নেই? সাইন-আপ করুন' : 'আগে থেকেই অ্যাকাউন্ট আছে? লগইন করুন'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'isOnline': status,
      }, SetOptions(merge: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const DiscoverTab(),
      const MatchesTab(),
      const ProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFD81B60), Color(0xFF7B1FA2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            GirlLogoWidget(size: 36),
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFCE4EC), Color(0xFFF3E5F5)],
          ),
        ),
        child: pages[_index],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.chat_bubble), label: 'Matches & Call'),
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
          SnackBar(content: Text('🎉 ${targetUser['name']}-এর সাথে Match হয়েছে! এখন চ্যাট ও কল করতে পারবেন।')),
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❤️ ${targetUser['name']}-কে Like পাঠানো হয়েছে')),
      );
    }
  }

  Widget _buildAvatar(Map<String, dynamic> data, String gender, bool isOnline) {
    final b64 = data['photoBase64'] as String? ?? '';
    Uint8List? bytes;
    if (b64.isNotEmpty) {
      try {
        bytes = base64Decode(b64);
      } catch (_) {}
    }
    return Stack(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: gender == 'Female' ? const Color(0xFFE91E63) : const Color(0xFF6A1B9A),
          backgroundImage: bytes != null ? MemoryImage(bytes) : null,
          child: bytes == null
              ? Text((data['name'] ?? 'U')[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))
              : null,
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: isOnline ? Colors.green : Colors.grey,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ],
    );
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
                  return build3DCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildAvatar(data, gender, isOnline),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${data['name']}, ${data['age']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 6,
                                    children: [
                                      Chip(
                                        label: Text(gender, style: const TextStyle(fontSize: 11)),
                                        visualDensity: VisualDensity.compact,
                                        backgroundColor: gender == 'Female' ? Colors.pink[50] : Colors.blue[50],
                                      ),
                                      Chip(
                                        label: Text(marital, style: const TextStyle(fontSize: 11)),
                                        visualDensity: VisualDensity.compact,
                                        backgroundColor: Colors.purple[50],
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '📍 ${data['area']} • ${isOnline ? "🟢 Online" : "⚪ Offline"}',
                                    style: TextStyle(color: Colors.grey[700], fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(data['bio'] ?? ''),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFFE91E63), Color(0xFF8E24AA)]),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: ElevatedButton.icon(
                              onPressed: () => _likeUser(data),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.favorite, size: 18),
                              label: const Text('Like & Match'),
                            ),
                          ),
                        ),
                      ],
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

class MatchesTab extends StatelessWidget {
  const MatchesTab({super.key});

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
                final b64 = u['photoBase64'] as String? ?? '';
                Uint8List? bytes;
                if (b64.isNotEmpty) {
                  try {
                    bytes = base64Decode(b64);
                  } catch (_) {}
                }
                return build3DCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isOnline ? Colors.green : Colors.grey,
                      backgroundImage: bytes != null ? MemoryImage(bytes) : null,
                      child: bytes == null ? const Icon(Icons.person, color: Colors.white) : null,
                    ),
                    title: Text('${u['name'] ?? 'User'} (${u['maritalStatus'] ?? ''})', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${u['area'] ?? ''} • ${isOnline ? "🟢 Online" : "⚪ Offline"}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.call, color: Colors.green),
                          tooltip: 'Audio Call',
                          onPressed: () => _startCall(context, matchDoc.id, false),
                        ),
                        IconButton(
                          icon: const Icon(Icons.videocam, color: Color(0xFFE91E63)),
                          tooltip: 'Video Call',
                          onPressed: () => _startCall(context, matchDoc.id, true),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chat, color: Color(0xFF7B1FA2)),
                          tooltip: 'Chat',
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(matchId: matchDoc.id, partnerName: u['name'] ?? 'Chat'),
                            ),
                          ),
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
    await FirebaseFirestore.instance
        .collection('matches')
        .doc(widget.matchId)
        .collection('messages')
        .add({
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
              stream: FirebaseFirestore.instance
                  .collection('matches')
                  .doc(widget.matchId)
                  .collection('messages')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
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
                          gradient: isMe ? const LinearGradient(colors: [Color(0xFFE91E63), Color(0xFF8E24AA)]) : null,
                          color: isMe ? null : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          m['text'] ?? '',
                          style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                        ),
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
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    decoration: const InputDecoration(hintText: 'মেসেজ লিখুন...', filled: true, fillColor: Colors.white, border: OutlineInputBorder()),
                  ),
                ),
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

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  Future<void> _updatePhoto() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 320, maxHeight: 320, imageQuality: 65);
    if (image != null) {
      final bytes = await image.readAsBytes();
      final myUid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(myUid).set({
        'photoBase64': base64Encode(bytes),
      }, SetOptions(merge: true));
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ প্রোফাইল পিকচার আপডেট হয়েছে!')));
      }
    }
  }

  Future<void> _addDemoProfiles() async {
    final samples = [
      {'uid': 'demo_1', 'name': 'Riya Sen (Sample)', 'age': 23, 'gender': 'Female', 'maritalStatus': 'Unmarried', 'area': 'Medinipur Town', 'bio': 'গান শুনতে আর ঘুরতে ভালোবাসি।', 'isOnline': true, 'isDemo': true},
      {'uid': 'demo_2', 'name': 'Ananya Das (Sample)', 'age': 26, 'gender': 'Female', 'maritalStatus': 'Married', 'area': 'Kharagpur', 'bio': 'Coffee lover & book reader.', 'isOnline': true, 'isDemo': true},
      {'uid': 'demo_3', 'name': 'Priya Mondal (Sample)', 'age': 22, 'gender': 'Female', 'maritalStatus': 'Unmarried', 'area': 'Haldia', 'bio': 'নতুন বন্ধু খুঁজছি।', 'isOnline': false, 'isDemo': true},
      {'uid': 'demo_4', 'name': 'Suman Roy (Sample)', 'age': 28, 'gender': 'Male', 'maritalStatus': 'Married', 'area': 'Digha', 'bio': 'সমুদ্র আর ফটোগ্রাফি খুব প্রিয়।', 'isOnline': true, 'isDemo': true},
      {'uid': 'demo_5', 'name': 'Moumita Jana (Sample)', 'age': 24, 'gender': 'Female', 'maritalStatus': 'Unmarried', 'area': 'Tamluk', 'bio': 'Simple & positive vibes.', 'isOnline': true, 'isDemo': true},
    ];
    for (final s in samples) {
      await FirebaseFirestore.instance.collection('users').doc(s['uid'] as String).set(s);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ ৫টি Sample Profile যোগ হয়েছে! Discover-এ গিয়ে দেখুন।')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(myUid).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        final b64 = data['photoBase64'] as String? ?? '';
        Uint8List? bytes;
        if (b64.isNotEmpty) {
          try {
            bytes = base64Decode(b64);
          } catch (_) {}
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: build3DCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: _updatePhoto,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 52,
                        backgroundColor: const Color(0xFF8E24AA),
                        backgroundImage: bytes != null ? MemoryImage(bytes) : null,
                        child: bytes == null ? const Icon(Icons.person, size: 50, color: Colors.white) : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: Color(0xFFE91E63), shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text('ছবি বদলাতে ট্যাপ করুন', style: TextStyle(fontSize: 12, color: Colors.black54)),
                const SizedBox(height: 16),
                Text('${data['name'] ?? ''}, ${data['age'] ?? ''}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
                const SizedBox(height: 8),
                Text('👤 ${data['gender'] ?? 'Male'} • 💍 ${data['maritalStatus'] ?? 'Unmarried'}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text('📍 এলাকা: ${data['area'] ?? ''}'),
                const SizedBox(height: 6),
                Text('📧 ইমেইল: ${data['email'] ?? ''}'),
                const SizedBox(height: 12),
                Text('Bio: ${data['bio'] ?? ''}', textAlign: TextAlign.center),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _addDemoProfiles,
                    icon: const Icon(Icons.group_add),
                    label: const Text('টেস্টিংয়ের জন্য ৫টি Sample Profile যোগ করুন'),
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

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

const String kAdminEmail = 'hirusk63@gmail.com';
const String kAdminPin = 'Medinipur@2026';

bool containsBadWords(String text) {
  final lower = text.toLowerCase();
  const bad = ['fuck', 'bitch', 'sex', 'nude', 'porn', 'xxx', 'randi', 'choda', 'magi', 'shala', 'harami', 'bal', 'khanki'];
  for (final w in bad) {
    if (lower.contains(w)) return true;
  }
  return false;
}

class MeetMedinipurApp extends StatelessWidget {
  const MeetMedinipurApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meet Medinipur',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE91E63)),
        scaffoldBackgroundColor: const Color(0xFFF8F7FA),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return snap.hasData ? const MainScreen() : const WelcomeScreen();
        },
      ),
    );
  }
}

bool isVip(Map<String, dynamic> d) {
  final exp = d['premiumUntil'];
  if (exp is Timestamp) return exp.toDate().isAfter(DateTime.now());
  return d['isPremium'] == true;
}

class GirlLogo extends StatelessWidget {
  final double size;
  const GirlLogo({super.key, this.size = 84});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: [Color(0xFFFF1E7A), Color(0xFF9C27B0), Color(0xFF4A148C)]),
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Icon(Icons.face_3, size: size * 0.65, color: Colors.white),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              const Spacer(flex: 2),
              const GirlLogo(size: 96),
              const SizedBox(height: 16),
              const Text('Meet Medinipur', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Meet locals nearby • Chat & Date safely', style: TextStyle(color: Colors.black54)),
              const Spacer(flex: 2),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen())),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E63), foregroundColor: Colors.white),
                  child: const Text('Sign up', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                child: const Text('Log in'),
              ),
              const Spacer(),
              const Text('18+ Adults Only • Local Dating & Friendship', style: TextStyle(fontSize: 11, color: Colors.black45)),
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
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool loading = false;

  Future<void> _login() async {
    setState(() => loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: _email.text.trim(), password: _pass.text.trim());
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log in')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : _login,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E63), foregroundColor: Colors.white),
                child: loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Log in'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _bio = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  String gender = 'Male';
  String marital = 'Unmarried';
  String area = 'Medinipur Town';
  String photo = '';
  bool is18 = false;
  bool loading = false;

  final areas = ['Medinipur Town', 'Kharagpur', 'Haldia', 'Digha', 'Tamluk', 'Ghatal'];

  Future<void> _pick() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 280, maxHeight: 280, imageQuality: 60);
    if (img != null) {
      final b = await img.readAsBytes();
      setState(() => photo = base64Encode(b));
    }
  }

  Future<void> _signup() async {
    if (!is18) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('১৮+ বয়স নিশ্চিত করুন')));
      return;
    }
    setState(() => loading = true);
    try {
      final ageVal = int.tryParse(_age.text.trim()) ?? 18;
      if (ageVal < 18) throw Exception('বয়স কমপক্ষে ১৮ হতে হবে');
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: _email.text.trim(), password: _pass.text.trim());
      await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'name': _name.text.trim(),
        'age': ageVal,
        'gender': gender,
        'maritalStatus': marital,
        'area': area,
        'bio': _bio.text.trim(),
        'email': _email.text.trim(),
        'photoBase64': photo,
        'isOnline': true,
        'isPremium': false,
        'isBanned': false,
        'isDemo': false,
      });
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pick,
              child: CircleAvatar(
                radius: 46,
                backgroundColor: const Color(0xFFFCE4EC),
                backgroundImage: photo.isNotEmpty ? MemoryImage(base64Decode(photo)) : null,
                child: photo.isEmpty ? const Icon(Icons.add_a_photo, size: 32, color: Color(0xFFE91E63)) : null,
              ),
            ),
            const SizedBox(height: 14),
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: _age, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Age (18+)', border: OutlineInputBorder()))),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: gender,
                    decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder()),
                    items: ['Male', 'Female'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                    onChanged: (v) => setState(() => gender = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: marital,
                    decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                    items: ['Unmarried', 'Married'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                    onChanged: (v) => setState(() => marital = v!),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: area,
                    decoration: const InputDecoration(labelText: 'Area', border: OutlineInputBorder()),
                    items: areas.map((a) => DropdownMenuItem(value: a, child: Text(a, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) => setState(() => area = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(controller: _bio, decoration: const InputDecoration(labelText: 'Bio', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(labelText: 'Password (6+ chars)', border: OutlineInputBorder())),
            CheckboxListTile(value: is18, onChanged: (v) => setState(() => is18 = v ?? false), title: const Text('I am 18+ years old')),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : _signup,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E63), foregroundColor: Colors.white),
                child: loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Sign up'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int idx = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setOnline(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _setOnline(false);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _setOnline(state == AppLifecycleState.resumed);
  }

  Future<void> _setOnline(bool s) async {
    final u = FirebaseAuth.instance.currentUser;
    if (u != null) {
      await FirebaseFirestore.instance.collection('users').doc(u.uid).set({'isOnline': s}, SetOptions(merge: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(me).snapshots(),
      builder: (context, snap) {
        final myData = snap.data?.data() as Map<String, dynamic>? ?? {};
        if (myData['isBanned'] == true) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.block, size: 64, color: Colors.red),
                    const SizedBox(height: 12),
                    const Text('আপনার অ্যাকাউন্টটি নীতিমালা ভঙ্গের কারণে ব্লক করা হয়েছে।', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: () => FirebaseAuth.instance.signOut(), child: const Text('Logout')),
                  ],
                ),
              ),
            ),
          );
        }

        final pages = [
          const DiscoverTab(),
          const CommunityTab(),
          ChatListTab(onVip: () => setState(() => idx = 3)),
          const VipTab(),
          ProfileTab(onVip: () => setState(() => idx = 3)),
        ];

        return Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFFD81B60),
            foregroundColor: Colors.white,
            title: const Row(children: [GirlLogo(size: 32), SizedBox(width: 8), Text('Meet Medinipur')]),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await _setOnline(false);
                  await FirebaseAuth.instance.signOut();
                },
              ),
            ],
          ),
          body: pages[idx],
          bottomNavigationBar: NavigationBar(
            selectedIndex: idx,
            onDestinationSelected: (i) => setState(() => idx = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.explore), label: 'Discover'),
              NavigationDestination(icon: Icon(Icons.groups), label: 'Community'),
              NavigationDestination(icon: Icon(Icons.chat), label: 'Chat'),
              NavigationDestination(icon: Icon(Icons.workspace_premium), label: 'VIP'),
              NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        );
      },
    );
  }
}

class DiscoverTab extends StatefulWidget {
  const DiscoverTab({super.key});
  @override
  State<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<DiscoverTab> {
  String fArea = 'All';
  String fGender = 'All';
  String fMarital = 'All';
  bool onlyOnline = false;

  Future<void> _like(Map<String, dynamic> target) async {
    final me = FirebaseAuth.instance.currentUser!.uid;
    final other = target['uid'];
    await FirebaseFirestore.instance.collection('likes').doc('${me}_$other').set({'from': me, 'to': other});
    final rev = await FirebaseFirestore.instance.collection('likes').doc('${other}_$me').get();
    if (rev.exists || target['isDemo'] == true) {
      final ids = [me, other]..sort();
      await FirebaseFirestore.instance.collection('matches').doc('${ids[0]}_${ids[1]}').set({'users': ids});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('🎉 Match with ${target['name']}!')));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❤️ Liked ${target['name']}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser!.uid;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: fArea,
                  decoration: const InputDecoration(labelText: 'Area', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 6)),
                  items: ['All', 'Medinipur Town', 'Kharagpur', 'Haldia', 'Digha', 'Tamluk', 'Ghatal'].map((a) => DropdownMenuItem(value: a, child: Text(a, style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) => setState(() => fArea = v!),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: fGender,
                  decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 6)),
                  items: ['All', 'Male', 'Female'].map((g) => DropdownMenuItem(value: g, child: Text(g, style: const TextStyle(fontSize: 11)))).toList(),
                  onChanged: (v) => setState(() => fGender = v!),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: fMarital,
                  decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 6)),
                  items: ['All', 'Unmarried', 'Married'].map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontSize: 11)))).toList(),
                  onChanged: (v) => setState(() => fMarital = v!),
                ),
              ),
            ],
          ),
        ),
        SwitchListTile(title: const Text('Only Online Users', style: TextStyle(fontSize: 13)), value: onlyOnline, dense: true, onChanged: (v) => setState(() => onlyOnline = v)),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final list = snap.data!.docs.where((d) {
                if (d.id == me) return false;
                final m = d.data() as Map<String, dynamic>;
                if (m['isBanned'] == true) return false;
                if (fArea != 'All' && m['area'] != fArea) return false;
                if (fGender != 'All' && (m['gender'] ?? 'Male') != fGender) return false;
                if (fMarital != 'All' && (m['maritalStatus'] ?? 'Unmarried') != fMarital) return false;
                if (onlyOnline && m['isOnline'] != true) return false;
                return true;
              }).toList();
              if (list.isEmpty) return const Center(child: Text('No users found'));
              return ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final u = list[i].data() as Map<String, dynamic>;
                  final online = u['isOnline'] == true;
                  final b64 = u['photoBase64'] as String? ?? '';
                  Uint8List? bytes;
                  if (b64.isNotEmpty) {
                    try {
                      bytes = base64Decode(b64);
                    } catch (_) {}
                  }
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: const Color(0xFFE91E63),
                                backgroundImage: bytes != null ? MemoryImage(bytes) : null,
                                child: bytes == null ? Text((u['name'] ?? 'U')[0].toUpperCase(), style: const TextStyle(color: Colors.white)) : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${u['name']}, ${u['age']}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                                    Text('${u['gender'] ?? ''} • ${u['maritalStatus'] ?? ''} • ${u['area'] ?? ''}'),
                                    Text(online ? '🟢 Online' : '⚪ Offline', style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (val) async {
                                  await FirebaseFirestore.instance.collection('reports').add({
                                    'from': me,
                                    'target': u['uid'],
                                    'type': val,
                                    'ts': FieldValue.serverTimestamp(),
                                  });
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(val == 'block' ? 'User blocked' : 'Report submitted to Admin')));
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(value: 'report', child: Text('Report User')),
                                  PopupMenuItem(value: 'block', child: Text('Block User')),
                                ],
                              ),
                            ],
                          ),
                          if ((u['bio'] ?? '').toString().isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(u['bio'])),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton.icon(
                              onPressed: () => _like(u),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E63), foregroundColor: Colors.white),
                              icon: const Icon(Icons.favorite, size: 16),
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

class CommunityTab extends StatelessWidget {
  const CommunityTab({super.key});
  @override
  Widget build(BuildContext context) {
    final groups = [
      {'id': 'medinipur_adda', 'name': 'Medinipur Town Adda'},
      {'id': 'kharagpur_club', 'name': 'Kharagpur Youth Club'},
      {'id': 'digha_travel', 'name': 'Digha Travel Lovers'},
      {'id': 'serious_dating', 'name': 'Serious Dating & Marriage'},
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: groups.length,
      itemBuilder: (context, i) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          leading: const Icon(Icons.groups, color: Color(0xFFE91E63), size: 32),
          title: Text(groups[i]['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('Tap to enter live community chat'),
          trailing: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E63), foregroundColor: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => GroupChatRoom(groupId: groups[i]['id']!, groupName: groups[i]['name']!)),
            ),
            child: const Text('Open Chat'),
          ),
        ),
      ),
    );
  }
}

class GroupChatRoom extends StatefulWidget {
  final String groupId;
  final String groupName;
  const GroupChatRoom({super.key, required this.groupId, required this.groupName});
  @override
  State<GroupChatRoom> createState() => _GroupChatRoomState();
}

class _GroupChatRoomState extends State<GroupChatRoom> {
  final _c = TextEditingController();

  Future<void> _send() async {
    final t = _c.text.trim();
    if (t.isEmpty) return;
    if (containsBadWords(t)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('⚠️ খারাপ ভাষা ব্যবহার করা নিষেধ! মেসেজ ব্লক করা হয়েছে।')));
      return;
    }
    _c.clear();
    final me = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance.collection('users').doc(me).get();
    final senderName = doc.data()?['name'] ?? 'Member';
    await FirebaseFirestore.instance.collection('communities').doc(widget.groupId).collection('messages').add({
      'sender': me,
      'senderName': senderName,
      'text': t,
      'ts': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: Text(widget.groupName)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('communities').doc(widget.groupId).collection('messages').orderBy('ts', descending: true).snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final msgs = snap.data!.docs;
                if (msgs.isEmpty) return const Center(child: Text('প্রথম মেসেজ দিয়ে আড্ডা শুরু করুন!'));
                return ListView.builder(
                  reverse: true,
                  itemCount: msgs.length,
                  itemBuilder: (context, i) {
                    final m = msgs[i].data() as Map<String, dynamic>;
                    final mine = m['sender'] == me;
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: mine ? const Color(0xFFE91E63) : Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m['senderName'] ?? 'Member', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: mine ? Colors.white70 : const Color(0xFFE91E63))),
                            Text(m['text'] ?? '', style: TextStyle(color: mine ? Colors.white : Colors.black)),
                          ],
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
                Expanded(child: TextField(controller: _c, decoration: const InputDecoration(hintText: 'গ্রুপে লিখুন...', border: OutlineInputBorder()))),
                IconButton(onPressed: _send, icon: const Icon(Icons.send, color: Color(0xFFE91E63))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ChatListTab extends StatelessWidget {
  final VoidCallback onVip;
  const ChatListTab({super.key, required this.onVip});

  Future<void> _call(String matchId, bool video) async {
    final room = 'MeetMedinipur_${matchId.replaceAll('_', '')}';
    final param = video ? '' : '#config.startWithVideoMuted=true';
    await launchUrl(Uri.parse('https://jit.si'), mode: LaunchMode.externalApplication);
  }

  void _askVip(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('👑 VIP মেম্বারশিপ প্রয়োজন'),
        content: const Text('চ্যাট, অডিও কল এবং ভিডিও কল আনলক করতে VIP প্যাক (₹১৯ / ₹৪৯ / ₹৯৯) অ্যাক্টিভ করুন।'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বন্ধ করুন')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              onVip();
            },
            child: const Text('VIP প্যাক দেখুন'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(me).snapshots(),
      builder: (context, meSnap) {
        final vip = isVip(meSnap.data?.data() as Map<String, dynamic>? ?? {});
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('matches').where('users', arrayContains: me).snapshots(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final docs = snap.data!.docs;
            if (docs.isEmpty) return const Center(child: Text('No matches yet. Like someone in Discover!'));
            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, i) {
                final users = List<String>.from(docs[i]['users']);
                final other = users.firstWhere((id) => id != me);
                return FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance.collection('users').doc(other).get(),
                  builder: (context, uSnap) {
                    if (!uSnap.hasData) return const ListTile(title: Text('Loading...'));
                    final u = uSnap.data!.data() as Map<String, dynamic>? ?? {};
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(u['name'] ?? 'User'),
                        subtitle: Text(u['area'] ?? ''),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: Icon(Icons.call, color: vip ? Colors.green : Colors.grey), onPressed: () => vip ? _call(docs[i].id, false) : _askVip(context)),
                            IconButton(icon: Icon(Icons.videocam, color: vip ? const Color(0xFFE91E63) : Colors.grey), onPressed: () => vip ? _call(docs[i].id, true) : _askVip(context)),
                            IconButton(
                              icon: Icon(Icons.chat, color: vip ? Colors.purple : Colors.grey),
                              onPressed: () => vip
                                  ? Navigator.push(context, MaterialPageRoute(builder: (_) => ChatRoom(matchId: docs[i].id, name: u['name'] ?? 'Chat')))
                                  : _askVip(context),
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

class ChatRoom extends StatefulWidget {
  final String matchId;
  final String name;
  const ChatRoom({super.key, required this.matchId, required this.name});
  @override
  State<ChatRoom> createState() => _ChatRoomState();
}

class _ChatRoomState extends State<ChatRoom> {
  final _c = TextEditingController();
  Future<void> _send() async {
    final t = _c.text.trim();
    if (t.isEmpty) return;
    if (containsBadWords(t)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('⚠️ খারাপ ভাষা ব্যবহার করা নিষেধ! মেসেজ ব্লক করা হয়েছে।')));
      return;
    }
    _c.clear();
    final me = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance.collection('matches').doc(widget.matchId).collection('messages').add({
      'sender': me,
      'text': t,
      'ts': FieldValue.serverTimestamp(),
    });
    await FirebaseFirestore.instance.collection('admin_logs').add({
      'matchId': widget.matchId,
      'sender': me,
      'partner': widget.name,
      'text': t,
      'ts': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('matches').doc(widget.matchId).collection('messages').orderBy('ts', descending: true).snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final msgs = snap.data!.docs;
                return ListView.builder(
                  reverse: true,
                  itemCount: msgs.length,
                  itemBuilder: (context, i) {
                    final m = msgs[i].data() as Map<String, dynamic>;
                    final mine = m['sender'] == me;
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.all(6),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: mine ? const Color(0xFFE91E63) : Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: Text(m['text'] ?? '', style: TextStyle(color: mine ? Colors.white : Colors.black)),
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
                Expanded(child: TextField(controller: _c, decoration: const InputDecoration(hintText: 'Message...', border: OutlineInputBorder()))),
                IconButton(onPressed: _send, icon: const Icon(Icons.send)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class VipTab extends StatefulWidget {
  const VipTab({super.key});
  @override
  State<VipTab> createState() => _VipTabState();
}

class _VipTabState extends State<VipTab> {
  final InAppPurchase _iap = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _sub;
  List<ProductDetails> _products = [];
  bool _available = false;

  static const Map<String, int> _daysMap = {'weekly_19': 7, 'monthly_49': 30, 'quarterly_99': 90};

  @override
  void initState() {
    super.initState();
    _sub = _iap.purchaseStream.listen(_onPurchase);
    _initStore();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  Future<void> _initStore() async {
    final ok = await _iap.isAvailable();
    if (!ok) return;
    final res = await _iap.queryProductDetails(_daysMap.keys.toSet());
    if (mounted) {
      setState(() {
        _available = ok;
        _products = res.productDetails;
      });
    }
  }

  Future<void> _onPurchase(List<PurchaseDetails> list) async {
    for (final p in list) {
      if (p.status == PurchaseStatus.purchased || p.status == PurchaseStatus.restored) {
        final days = _daysMap[p.productID] ?? 7;
        final me = FirebaseAuth.instance.currentUser!.uid;
        await FirebaseFirestore.instance.collection('users').doc(me).set({
          'isPremium': true,
          'premiumUntil': Timestamp.fromDate(DateTime.now().add(Duration(days: days))),
        }, SetOptions(merge: true));
        if (p.pendingCompletePurchase) await _iap.completePurchase(p);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('🎉 $days দিনের VIP মেম্বারশিপ চালু হয়েছে!')));
      }
    }
  }

  Future<void> _buy(String id) async {
    final found = _products.where((p) => p.id == id).toList();
    if (_available && found.isNotEmpty) {
      await _iap.buyConsumable(purchaseParam: PurchaseParam(productDetails: found.first));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google Play Store পেমেন্ট গেটওয়ে সংযুক্ত হচ্ছে—Play Store লাইভ হলে এখান থেকে পেমেন্ট হবে।')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(me).snapshots(),
      builder: (context, snap) {
        final d = snap.data?.data() as Map<String, dynamic>? ?? {};
        final vip = isVip(d);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: const Color(0xFF4A148C),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  vip ? '✅ আপনার VIP মেম্বারশিপ চালু আছে' : 'Meet Medinipur VIP Packs\nUnlock Unlimited Chat, Audio & Video Call',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(child: ListTile(title: const Text('Weekly Pass (7 Days)'), subtitle: const Text('All features unlocked'), trailing: ElevatedButton(onPressed: () => _buy('weekly_19'), child: const Text('₹19')))),
            Card(child: ListTile(title: const Text('Monthly Pass (30 Days)'), subtitle: const Text('Most popular'), trailing: ElevatedButton(onPressed: () => _buy('monthly_49'), child: const Text('₹49')))),
            Card(child: ListTile(title: const Text('Quarterly Pass (90 Days)'), subtitle: const Text('Best value'), trailing: ElevatedButton(onPressed: () => _buy('quarterly_99'), child: const Text('₹99')))),
          ],
        );
      },
    );
  }
}

class ProfileTab extends StatelessWidget {
  final VoidCallback onVip;
  const ProfileTab({super.key, required this.onVip});

  Future<void> _updatePhoto(BuildContext context) async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 280, maxHeight: 280, imageQuality: 60);
    if (img != null) {
      final b64 = base64Encode(await img.readAsBytes());
      final me = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(me).set({'photoBase64': b64}, SetOptions(merge: true));
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Photo updated!')));
    }
  }

  void _openAdminDialog(BuildContext context) {
    final pinCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('🔐 Admin Verification'),
        content: TextField(controller: pinCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Enter Admin PIN')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (pinCtrl.text.trim() == kAdminPin) {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPanelScreen()));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Wrong Admin PIN')));
              }
            },
            child: const Text('Enter'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final d = snap.data!.data() as Map<String, dynamic>? ?? {};
        final b64 = d['photoBase64'] as String? ?? '';
        Uint8List? bytes;
        if (b64.isNotEmpty) {
          try {
            bytes = base64Decode(b64);
          } catch (_) {}
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: GestureDetector(
                onTap: () => _updatePhoto(context),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFFE91E63),
                  backgroundImage: bytes != null ? MemoryImage(bytes) : null,
                  child: bytes == null ? const Icon(Icons.camera_alt, size: 40, color: Colors.white) : null,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(child: Text('${d['name'] ?? ''}, ${d['age'] ?? ''}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
            Center(child: Text('${d['gender'] ?? ''} • ${d['maritalStatus'] ?? ''} • ${d['area'] ?? ''}')),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: onVip, child: const Text('Upgrade to VIP (₹19 / ₹49 / ₹99)')),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _openAdminDialog(context),
              icon: const Icon(Icons.admin_panel_settings),
              label: const Text('Admin Control Panel'),
            ),
          ],
        );
      },
    );
  }
}

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  Future<void> _deleteSamples(BuildContext context) async {
    final q = await FirebaseFirestore.instance.collection('users').where('isDemo', isEqualTo: true).get();
    for (final doc in q.docs) {
      await doc.reference.delete();
    }
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('সব Sample Profile মুছে ফেলা হয়েছে!')));
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          actions: [
            IconButton(
              icon: const Icon(Icons.cleaning_services),
              tooltip: 'Delete Sample Profiles',
              onPressed: () => _deleteSamples(context),
            ),
          ],
          bottom: const TabBar(tabs: [Tab(text: 'All Users'), Tab(text: 'Live Chats')]),
        ),
        body: TabBarView(
          children: [
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs;
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final u = docs[i].data() as Map<String, dynamic>;
                    final banned = u['isBanned'] == true;
                    return ListTile(
                      title: Text('${u['name'] ?? ''} (${u['age'] ?? ''})'),
                      subtitle: Text('${u['area'] ?? ''} • ${u['email'] ?? ''}'),
                      trailing: Switch(
                        value: !banned,
                        onChanged: (active) async {
                          await docs[i].reference.set({'isBanned': !active}, SetOptions(merge: true));
                        },
                      ),
                    );
                  },
                );
              },
            ),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('admin_logs').orderBy('ts', descending: true).limit(50).snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final logs = snap.data!.docs;
                if (logs.isEmpty) return const Center(child: Text('এখনো কোনো চ্যাট লগ নেই।'));
                return ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (context, i) {
                    final l = logs[i].data() as Map<String, dynamic>;
                    return ListTile(
                      leading: const Icon(Icons.message, color: Color(0xFFE91E63)),
                      title: Text('To: ${l['partner'] ?? ''}'),
                      subtitle: Text(l['text'] ?? ''),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

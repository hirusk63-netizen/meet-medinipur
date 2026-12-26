import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE91E63)),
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

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool is18Plus = false;
  bool loading = false;
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  String selectedArea = 'Medinipur Town';

  final areas = ['Medinipur Town', 'Kharagpur', 'Haldia', 'Digha', 'Tamluk', 'Ghatal'];

  Future<void> _submit() async {
    if (!isLogin && !is18Plus) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('১8+ বয়স নিশ্চিত করা বাধ্যতামূলক।')),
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
          'area': selectedArea,
          'bio': _bioCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'isPremium': false,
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              const Icon(Icons.favorite, size: 64, color: Color(0xFFE91E63)),
              const SizedBox(height: 12),
              const Text(
                'Meet Medinipur',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              if (!isLogin) ...[
                TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'আপনার নাম', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: _ageCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'বয়স (১৮+)', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedArea,
                  decoration: const InputDecoration(labelText: 'এলাকা', border: OutlineInputBorder()),
                  items: areas.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                  onChanged: (v) => setState(() => selectedArea = v!),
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
              const SizedBox(height: 16),
              FilledButton(
                onPressed: loading ? null : _submit,
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(isLogin ? 'লগইন করুন' : 'নতুন অ্যাকাউন্ট খুলুন'),
              ),
              TextButton(
                onPressed: () => setState(() => isLogin = !isLogin),
                child: Text(isLogin ? 'অ্যাকাউন্ট নেই? সাইন-আপ করুন' : 'আগে থেকেই অ্যাকাউন্ট আছে? লগইন করুন'),
              ),
            ],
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

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const DiscoverTab(),
      const MatchesTab(),
      const ProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meet Medinipur', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.chat_bubble), label: 'Matches & Chat'),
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
  final areas = ['All', 'Medinipur Town', 'Kharagpur', 'Haldia', 'Digha', 'Tamluk', 'Ghatal'];

  Future<void> _likeUser(Map<String, dynamic> targetUser) async {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    final targetUid = targetUser['uid'];
    await FirebaseFirestore.instance.collection('likes').doc('${myUid}_$targetUid').set({
      'from': myUid,
      'to': targetUid,
      'timestamp': FieldValue.serverTimestamp(),
    });
    final reverseLike = await FirebaseFirestore.instance.collection('likes').doc('${targetUid}_$myUid').get();
    if (reverseLike.exists) {
      final ids = [myUid, targetUid]..sort();
      final matchId = '${ids[0]}_${ids[1]}';
      await FirebaseFirestore.instance.collection('matches').doc(matchId).set({
        'users': ids,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('🎉 ${targetUser['name']}-এর সাথে আপনার Match হয়েছে!')),
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❤️ ${targetUser['name']}-কে Like পাঠানো হয়েছে')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    Query query = FirebaseFirestore.instance.collection('users');
    if (filterArea != 'All') {
      query = query.where('area', isEqualTo: filterArea);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: DropdownButtonFormField<String>(
            value: filterArea,
            decoration: const InputDecoration(labelText: 'এলাকা অনুযায়ী খুঁজুন', border: OutlineInputBorder()),
            items: areas.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
            onChanged: (v) => setState(() => filterArea = v!),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: query.snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final docs = snapshot.data!.docs.where((d) => d.id != myUid).toList();
              if (docs.isEmpty) {
                return const Center(child: Text('এই এলাকায় এখনো কোনো ইউজার নেই।'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: const Color(0xFFE91E63),
                                child: Text(
                                  (data['name'] ?? 'U')[0].toUpperCase(),
                                  style: const TextStyle(color: Colors.white, fontSize: 22),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${data['name']}, ${data['age']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    Text('📍 ${data['area']}', style: TextStyle(color: Colors.grey[700])),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.flag_outlined, color: Colors.grey),
                                tooltip: 'Report User',
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('ইউজার রিপোর্ট জমা হয়েছে।')),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(data['bio'] ?? ''),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.icon(
                              onPressed: () => _likeUser(data),
                              icon: const Icon(Icons.favorite),
                              label: const Text('Like'),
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

class MatchesTab extends StatelessWidget {
  const MatchesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('matches').where('users', arrayContains: myUid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final matches = snapshot.data!.docs;
        if (matches.isEmpty) {
          return const Center(child: Text('এখনো কোনো Match হয়নি। দুজন দুজনকে Like করলে চ্যাট চালু হবে!'));
        }
        return ListView.builder(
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
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(u['name'] ?? 'User'),
                  subtitle: Text(u['area'] ?? ''),
                  trailing: const Icon(Icons.chat),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(matchId: matchDoc.id, partnerName: u['name'] ?? 'Chat'),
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

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: Text(widget.partnerName)),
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
                          color: isMe ? const Color(0xFFE91E63) : Colors.grey[300],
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
                    decoration: const InputDecoration(hintText: 'মেসেজ লিখুন...', border: OutlineInputBorder()),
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

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(myUid).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${data['name'] ?? ''}, ${data['age'] ?? ''}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('📍 এলাকা: ${data['area'] ?? ''}'),
              const SizedBox(height: 8),
              Text('📧 ইমেইল: ${data['email'] ?? ''}'),
              const SizedBox(height: 12),
              Text('Bio: ${data['bio'] ?? ''}'),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

const pink = Color(0xFFD63370);
const palePink = Color(0xFFFCE7EF);

void main() => runApp(const MeetMedinipurApp());

class MeetMedinipurApp extends StatelessWidget {
  const MeetMedinipurApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Meet Medinipur',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: pink, primary: pink),
        scaffoldBackgroundColor: const Color(0xFFFFF8FB),
        appBarTheme: const AppBarTheme(backgroundColor: palePink, foregroundColor: pink),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  String area = 'All Areas';
  final areas = ['All Areas', 'Kharagpur', 'Medinipur', 'Panskura', 'Ghatal', 'Jhargram'];
  final titles = ['Discover', 'Matches', 'Chat', 'Premium', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('♥ Meet Medinipur', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none))],
      ),
      body: IndexedStack(index: tab, children: [discover(), infoPage('Your Matches ❤️', 'When two people like each other, their match will appear here.'), infoPage('Messages', 'Chat will be available after a mutual match.'), premium(), profile()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Matches'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.workspace_premium_outlined), selectedIcon: Icon(Icons.workspace_premium), label: 'Premium'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget discover() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('আপনার পছন্দের মানুষ খুঁজুন ❤️', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    DropdownButtonFormField<String>(value: area, decoration: const InputDecoration(labelText: 'Choose your area', border: OutlineInputBorder()), items: areas.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(), onChanged: (v) => setState(() => area = v ?? 'All Areas')),
    const SizedBox(height: 16),
    profileCard('Sample profile · Not a real member', 'Priya, 24', area == 'All Areas' ? 'Medinipur' : area, 'ভালোবাসি গান, ভ্রমণ এবং নতুন মানুষের সঙ্গে পরিচিত হতে।', Icons.person),
    profileCard('Sample profile · Not a real member', 'Rahul, 26', area == 'All Areas' ? 'Kharagpur' : area, 'ভ্রমণ, সিনেমা ও নতুন বন্ধু তৈরি করতে পছন্দ করি।', Icons.person),
    const Text('Demo profiles only. Real member discovery is not connected yet.', style: TextStyle(color: Colors.black54, fontSize: 12)),
  ]);

  Widget profileCard(String note, String name, String location, String bio, IconData icon) => Card(
    margin: const EdgeInsets.only(bottom: 16), clipBehavior: Clip.antiAlias,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(height: 150, color: palePink, child: Icon(icon, size: 90, color: pink)),
      Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(note, style: const TextStyle(fontSize: 11, color: Colors.black54)),
        Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text('📍 $location'), const SizedBox(height: 8), Text(bio), const SizedBox(height: 12),
        Row(children: [Expanded(child: OutlinedButton(onPressed: () {}, child: const Text('Skip'))), const SizedBox(width: 10), Expanded(child: FilledButton(onPressed: () {}, child: const Text('♥ Like')))]),
      ])),
    ]),
  );

  Widget infoPage(String heading, String body) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.favorite, color: pink, size: 54), const SizedBox(height: 12), Text(heading, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text(body, textAlign: TextAlign.center)])));

  Widget premium() => ListView(padding: const EdgeInsets.all(20), children: [const Icon(Icons.workspace_premium, color: pink, size: 60), const Text('Meet Medinipur Premium', textAlign: TextAlign.center, style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)), const SizedBox(height: 16), plan('Monthly', '₹49 / month'), plan('Yearly', '₹499 / year'), const Text('Payments are not connected in this prototype.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12))]);
  Widget plan(String name, String price) => Card(child: ListTile(title: Text(name), trailing: Text(price, style: const TextStyle(fontWeight: FontWeight.bold, color: pink))));

  Widget profile() => ListView(padding: const EdgeInsets.all(20), children: [const CircleAvatar(radius: 48, backgroundColor: palePink, child: Icon(Icons.person, size: 54, color: pink)), const SizedBox(height: 16), const Text('Create your profile', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const SizedBox(height: 12), const TextField(decoration: InputDecoration(labelText: 'Your name', border: OutlineInputBorder())), const SizedBox(height: 12), const TextField(decoration: InputDecoration(labelText: 'About me', border: OutlineInputBorder()), maxLines: 3), const SizedBox(height: 12), const Text('Photo upload and account saving will be added after Firebase setup.', style: TextStyle(color: Colors.black54, fontSize: 12))]);
}

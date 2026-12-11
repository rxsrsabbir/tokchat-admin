import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

String? _initError;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    _initError = e.toString();
  }
  runApp(const TokChatAdminApp());
}

class TokChatAdminApp extends StatelessWidget {
  const TokChatAdminApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TokChat Admin',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E0E12),
        primaryColor: const Color(0xFFFE2C55),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF16161D),
          elevation: 0,
        ),
      ),
      home: _initError != null
          ? Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Firebase Error: $_initError',
                    style: const TextStyle(color: Colors.redAccent, fontSize: 15),
                  ),
                ),
              ),
            )
          : const AdminSearchScreen(),
    );
  }
}

class AdminSearchScreen extends StatefulWidget {
  const AdminSearchScreen({Key? key}) : super(key: key);

  @override
  State<AdminSearchScreen> createState() => _AdminSearchScreenState();
}

class _AdminSearchScreenState extends State<AdminSearchScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  Widget _buildBadge(String? type, {double size = 20}) {
    String? path;
    if (type == 'owner') path = 'badge_owner.png';
    if (type == 'blue') path = 'badge_blue.png';
    if (type == 'queen') path = 'badge_queen.png';
    if (type == 'queen_t') path = 'badge_queen_t.png';
    if (path == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 5),
      child: Image.asset(path, width: size, height: size, fit: BoxFit.contain),
    );
  }

  Future<void> _setBadge(String uid, String? badgeType, String name) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'badgeType': badgeType ?? FieldValue.delete(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(badgeType == null
                ? '$name-এর ব্যাজ রিমুভ করা হয়েছে'
                : '$name-কে $badgeType ব্যাজ দেওয়া হয়েছে!'),
            backgroundColor: badgeType == null ? Colors.redAccent : Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
  void _openBadgeSheet(String uid, Map<String, dynamic> data) {
    final String name = (data['name'] ?? 'User').toString();
    final String username = (data['username'] ?? '').toString();
    final String? currentBadge = data['badgeType']?.toString();

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                _buildBadge(currentBadge, size: 22),
              ],
            ),
            if (username.isNotEmpty)
              Text('@$username', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 18),
            const Text('যেকোনো একটি ব্যাজ সিলেক্ট করুন:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),
            _badgeOptionTile(ctx, uid, name, 'owner', 'OWNER S Badge', 'badge_owner.png', currentBadge),
            _badgeOptionTile(ctx, uid, name, 'blue', 'Blue Verified Tick', 'badge_blue.png', currentBadge),
            _badgeOptionTile(ctx, uid, name, 'queen', 'QUEEN ★ Badge', 'badge_queen.png', currentBadge),
            _badgeOptionTile(ctx, uid, name, 'queen_t', 'QUEEN T Badge', 'badge_queen_t.png', currentBadge),
            const Divider(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade800),
                icon: const Icon(Icons.remove_circle_outline, color: Colors.white),
                label: const Text('Remove Badge (ব্যাজ মুছুন)', style: TextStyle(color: Colors.white)),
                onPressed: () {
                  Navigator.pop(ctx);
                  _setBadge(uid, null, name);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badgeOptionTile(BuildContext ctx, String uid, String name, String type, String title, String asset, String? current) {
    final bool isSelected = current == type;
    return ListTile(
      leading: Image.asset(asset, width: 32, height: 32),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: Colors.greenAccent)
          : const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: () {
        Navigator.pop(ctx);
        _setBadge(uid, type, name);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TokChat Admin Panel', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'ইউজারনেম (@username) বা নাম লিখে খুঁজুন...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFFFE2C55)),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFF1C1C24),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').snapshots(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Firestore Error: ${snap.error}', style: const TextStyle(color: Colors.redAccent)));
                }
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs.where((d) {
                  if (_query.isEmpty) return true;
                  final data = d.data() as Map<String, dynamic>;
                  final name = (data['name'] ?? '').toString().toLowerCase();
                  final uname = (data['username'] ?? '').toString().toLowerCase();
                  final q = _query.replaceAll('@', '');
                  return name.contains(q) || uname.contains(q) || d.id.toLowerCase().contains(q);
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text('কোনো আইডি পাওয়া যায়নি!'));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    final data = doc.data() as Map<String, dynamic>;
                    final name = (data['name'] ?? 'User').toString();
                    final uname = (data['username'] ?? '').toString();
                    final photo = (data['photoUrl'] ?? '').toString();
                    final badge = data['badgeType']?.toString();

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: photo.isNotEmpty ? CachedNetworkImageProvider(photo) : null,
                        child: photo.isEmpty ? const Icon(Icons.person) : null,
                      ),
                      title: Row(
                        children: [
                          Flexible(child: Text(name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold))),
                          _buildBadge(badge, size: 18),
                        ],
                      ),
                      subtitle: Text(uname.isNotEmpty ? '@$uname' : doc.id, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55)),
                        onPressed: () => _openBadgeSheet(doc.id, data),
                        child: const Text('Badge', style: TextStyle(color: Colors.white)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


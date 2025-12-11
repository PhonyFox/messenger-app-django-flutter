import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/PairDialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'dart:typed_data';
import '../widgets/chat_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String serverMessage = "Waiting for server...";
  String? partnerDisplayName;
  String? partnerEmail;
  String? partnerAvatarUrl;
  String? partnerUid;

  @override
  void initState() {
    super.initState();
    testConnection();
    getFirebaseToken().then((token) {
      if (token != null) fetchPairedUser(token);
    });
  }

  Future<void> uploadAvatarBytes(Uint8List bytes, String firebaseToken) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('http://127.0.0.1:8000/api/upload-avatar/'),
    );
    request.headers['Authorization'] = 'Bearer $firebaseToken';
    request.files.add(
      http.MultipartFile.fromBytes('avatar', bytes, filename: 'avatar.jpg'),
    );
    final response = await request.send();
    final resBody = await response.stream.bytesToString();
    if (response.statusCode == 200) {
      print('✅ Avatar uploaded: $resBody');
    } else {
      print('❌ Upload failed: ${response.statusCode} → $resBody');
    }
  }

  Future<Uint8List?> pickAndCropSquareImageBytes() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    final image = img.decodeImage(bytes)!;
    final size = image.width < image.height ? image.width : image.height;
    final offsetX = (image.width - size) ~/ 2;
    final offsetY = (image.height - size) ~/ 2;
    final cropped = img.copyCrop(image, x: offsetX, y: offsetY, width: size, height: size);
    final croppedBytes = Uint8List.fromList(img.encodeJpg(cropped));
    return croppedBytes;
  }

  Future<void> testConnection() async {
    final url = Uri.parse('http://127.0.0.1:8000/api/test/');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          serverMessage = data["ok"];
        });
      } else {
        setState(() {
          serverMessage = "Server error: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        serverMessage = "Connection failed: $e";
        print(serverMessage);
      });
    }
  }

  Future<String?> fetchMyPairCode(String firebaseToken) async {
    final response = await http.post(
      Uri.parse('http://127.0.0.1:8000/api/pair/'),
      headers: {
        'Authorization': 'Bearer $firebaseToken',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['pair_code'];
    } else {
      print('Failed to fetch pair code: ${response.statusCode}');
      return null;
    }
  }

  Future<void> pairWithPartner(String partnerCode, String firebaseToken) async {
    final response = await http.post(
      Uri.parse('http://127.0.0.1:8000/api/pair/'),
      headers: {
        'Authorization': 'Bearer $firebaseToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'partner_code': partnerCode}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'paired') {
        setState(() {
          partnerDisplayName = data['partner_display_name'];
          partnerEmail = data['partner_email'];
          partnerAvatarUrl = data['partner_avatar'] != null
              ? 'http://127.0.0.1:8000${data['partner_avatar']}'
              : null;
          partnerUid = data['partner_uid'] ?? data['partner_email']; // ← اضافه شد
        });
      }
      print('Pair response: $data');
    } else {
      print('Failed to pair: ${response.statusCode}');
    }
  }

  Future<void> fetchPairedUser(String firebaseToken) async {
    final response = await http.post(
      Uri.parse('http://127.0.0.1:8000/api/pair/'),
      headers: {
        'Authorization': 'Bearer $firebaseToken',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'paired') {
        setState(() {
          partnerDisplayName = data['partner_display_name'];
          partnerEmail = data['partner_email'];
          partnerAvatarUrl = data['partner_avatar'] != null
              ? 'http://127.0.0.1:8000${data['partner_avatar']}'
              : null;
          partnerUid = data['partner_uid'] ?? data['partner_email'];
        });
      }
    } else {
      print('Failed to fetch paired user: ${response.statusCode}');
    }
  }


  Future<String?> getFirebaseToken() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return await user.getIdToken();
    } else {
      throw Exception("User not logged in");
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.lightBlue),
              child: Text(
                "Menu",
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text('Upload Avatar'),
              onTap: () async {
                Navigator.pop(context);
                final croppedBytes = await pickAndCropSquareImageBytes();
                if (croppedBytes != null) {
                  String? firebaseToken = await getFirebaseToken();
                  await uploadAvatarBytes(croppedBytes, firebaseToken!);
                } else {
                  print('❌ No image selected.');
                }
              },
            ),
            if (partnerDisplayName != null)
              ListTile(
                title: Text(
                  partnerDisplayName!,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Email: ${partnerEmail ?? "-"}',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                leading: CircleAvatar(
                  backgroundImage: partnerAvatarUrl != null
                      ? NetworkImage(partnerAvatarUrl!)
                      : const AssetImage('assets/images/cat.png') as ImageProvider,
                  radius: 30,
                ),
                isThreeLine: true,
                onTap: () {
                  try {
                    Navigator.pop(context);
                  } catch (_) {}

                  if (partnerUid != null && partnerUid!.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(partnerUid: partnerUid!),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Partner UID not available')),
                    );
                  }
                },
              ),
            if (partnerDisplayName != null) Divider(indent: 40, endIndent: 40),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text("Home", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.lightBlue,
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          if (partnerDisplayName != null)
            ListTile(
              title: Text(
                partnerDisplayName!,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Email: $partnerEmail',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              leading: CircleAvatar(
                backgroundImage: partnerAvatarUrl != null
                    ? NetworkImage(partnerAvatarUrl!)
                    : AssetImage('assets/images/cat.png') as ImageProvider,
                radius: 30,
              ),
              isThreeLine: true,
            ),
          if (partnerDisplayName != null) Divider(indent: 40, endIndent: 40),
        ],
      ),
      floatingActionButton: SizedBox(
        width: 70,
        height: 70,
        child: FloatingActionButton(
          onPressed: () async {
            String? firebaseToken = await getFirebaseToken();
            String? myPairCode = await fetchMyPairCode(firebaseToken!);
            if (myPairCode != null) {
              showDialog(
                context: context,
                builder: (context) => PairDialog(
                  myPairCode: myPairCode,
                  onPair: (partnerCode) async {
                    await pairWithPartner(partnerCode, firebaseToken);
                    await fetchPairedUser(firebaseToken);
                  },
                ),
              );
            }
          },
          backgroundColor: Colors.blue,
          shape: CircleBorder(),
          child: Icon(Icons.add, size: 35, color: Colors.white),
        ),
      ),
    );
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';

class ChatScreen extends StatefulWidget {
  final String partnerUid;
  const ChatScreen({super.key, required this.partnerUid});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  WebSocketChannel? _channel;
  String? partnerDisplayName;
  String? partnerAvatarUrl;

  @override
  void initState() {
    super.initState();
    _initChat();
  }

  Future<String?> _getFirebaseToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return await user.getIdToken();
    } else {
      throw Exception("User not logged in");
    }
  }

  Future<void> _initChat() async {
    final token = await _getFirebaseToken();

    final res = await http.get(
      Uri.parse('http://127.0.0.1:8000/api/get-messages/${widget.partnerUid}/'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List;
      setState(() {
        _messages.addAll(data.map((m) => {
          'sender_uid': m['sender'],
          'text': m['text'],
        }));
      });
    }

    final pairRes = await http.post(
      Uri.parse('http://127.0.0.1:8000/api/pair/'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
    );
    if (pairRes.statusCode == 200) {
      final data = jsonDecode(pairRes.body);
      setState(() {
        partnerDisplayName = data['partner_display_name'] ?? 'Partner';
        partnerAvatarUrl = data['partner_avatar'] != null
            ? 'http://127.0.0.1:8000${data['partner_avatar']}'
            : null;
      });
    }

    final wsUrl =
        'ws://127.0.0.1:8000/ws/chat/${FirebaseAuth.instance.currentUser!.uid}/?token=$token';
    _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

    _channel!.stream.listen((event) {
      final data = jsonDecode(event);
      setState(() {
        _messages.add({
          'sender_uid': data['sender_uid'],
          'text': data['message'],
        });
      });
    }, onError: (error) {
      print("WebSocket error: $error");
    }, onDone: () {
      print("WebSocket closed");
    });
  }


  void _sendMessage() {
    if (_controller.text.isEmpty || _channel == null) return;
    final msg = {
      'message': _controller.text,
      'receiver_uid': widget.partnerUid,
    };
    _channel!.sink.add(jsonEncode(msg));
    setState(() {
      _messages.add({
        'sender_uid': FirebaseAuth.instance.currentUser!.uid,
        'text': _controller.text,
      });
      _controller.clear();
    });
  }

  @override
  void dispose() {
    _channel?.sink.close();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final currentUid = user.uid;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (partnerAvatarUrl != null)
              CircleAvatar(
                backgroundImage: NetworkImage(partnerAvatarUrl!),
              ),
            const SizedBox(width: 10),
            Text(partnerDisplayName ?? 'Partner'),
          ],
        ),
        backgroundColor: Colors.lightBlue,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[_messages.length - 1 - index];
                final isMe = msg['sender_uid'] == currentUid;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.blue : Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      msg['text'],
                      style: TextStyle(color: isMe ? Colors.white : Colors.black),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            color: Colors.grey[200],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send, color: Colors.blue),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

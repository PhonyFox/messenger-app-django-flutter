import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PairDialog extends StatefulWidget {
  final String myPairCode;
  final void Function(String partnerCode) onPair;

  const PairDialog({super.key, required this.myPairCode, required this.onPair});

  @override
  State<PairDialog> createState() => _PairDialogState();
}

class _PairDialogState extends State<PairDialog> {
  final TextEditingController partnerCodeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Pair with someone"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Your pair code: ${widget.myPairCode}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: widget.myPairCode));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Pair code copied!")),
              );
            },
            child: const Text("Copy pair code"),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: partnerCodeController,
            decoration: const InputDecoration(
              labelText: "Enter partner's code",
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            String partnerCode = partnerCodeController.text.trim();
            if (partnerCode.isNotEmpty) {
              widget.onPair(partnerCode);
              Navigator.pop(context);
            }
          },
          child: const Text("Pair"),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Close"),
        ),
      ],
    );
  }
}

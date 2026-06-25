import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key});

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late bool _useElevenLabs;
  late TextEditingController _apiKeyController;
  late TextEditingController _voiceIdController;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<StoryProvider>(context, listen: false);
    _useElevenLabs = provider.useElevenLabs;
    _apiKeyController = TextEditingController(text: provider.elevenLabsApiKey);
    _voiceIdController = TextEditingController(text: provider.elevenLabsVoiceId);
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _voiceIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<StoryProvider>(context, listen: false);

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      title: const Row(
        children: [
          Icon(Icons.settings, color: Color(0xff6A1BB9), size: 28),
          SizedBox(width: 8),
          Text(
            "AI Buddy Settings",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xff333333),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "By default, Pip reads stories using the device's native voice. You can toggle ElevenLabs to use premium AI voices.",
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              activeThumbColor: const Color(0xff6A1BB9),
              contentPadding: EdgeInsets.zero,
              title: const Text(
                "Enable ElevenLabs AI Voice",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              value: _useElevenLabs,
              onChanged: (val) {
                setState(() {
                  _useElevenLabs = val;
                });
              },
            ),
            if (_useElevenLabs) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _apiKeyController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "ElevenLabs API Key",
                  hintText: "Enter your xi-api-key",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xff6A1BB9), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _voiceIdController,
                decoration: InputDecoration(
                  labelText: "Voice ID",
                  hintText: "e.g. 21m0aTcmKKGxJuK9Wyb0",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xff6A1BB9), width: 2),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Center(
              child: TextButton.icon(
                onPressed: () async {
                  await provider.clearAudioCache();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text("Audio cache cleared successfully!"),
                        backgroundColor: Colors.green.shade700,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
                label: const Text(
                  "Clear Audio Cache",
                  style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            "Cancel",
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        ),
        ElevatedButton(
          onPressed: () async {
            await provider.updateSettings(
              useElevenLabs: _useElevenLabs,
              apiKey: _apiKeyController.text,
              voiceId: _voiceIdController.text,
            );
            if (context.mounted) {
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff6A1BB9),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            "Save Settings",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

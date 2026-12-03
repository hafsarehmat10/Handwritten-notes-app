import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_models.dart';
import '../services/app_state_service.dart';

class ScannerScreen extends StatefulWidget {
  final AppStateService appState;

  const ScannerScreen({super.key, required this.appState});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final ImagePicker _picker = ImagePicker();
  String? _capturedPath;
  bool _useSampleDocument = true;
  bool _flashOn = false;

  Future<void> _captureFromCamera() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 90,
      );
      if (photo != null) {
        setState(() {
          _capturedPath = photo.path;
          _useSampleDocument = false;
        });
      }
    } catch (_) {
      setState(() {
        _capturedPath = null;
        _useSampleDocument = true;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Simulated document scan captured')),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (image != null) {
        setState(() {
          _capturedPath = image.path;
          _useSampleDocument = false;
        });
      }
    } catch (_) {}
  }

  Future<void> _saveScannedNote() async {
    final note = NoteItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Study Notes (Scanned)',
      content: '- Be Focused\n- Practice Regularly\n- Believe in Yourself',
      folderName: 'Study',
      type: NoteType.image,
      accentColorValue: 0xFF6C5CE7,
      updatedAt: DateTime.now(),
      scannedImagePath: _capturedPath,
      isSampleScan: _capturedPath == null,
    );
    await widget.appState.addOrUpdateNote(note);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Scanned document saved to Study notes!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141418),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Document Scanner',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Flash',
            onPressed: () => setState(() => _flashOn = !_flashOn),
            icon: Icon(
              _flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: _flashOn ? Colors.amber : Colors.white,
            ),
          ),
          IconButton(
            tooltip: 'Import from Gallery',
            onPressed: _pickFromGallery,
            icon: const Icon(Icons.photo_library_outlined, color: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: const Color(0xFF23242C),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF6C5CE7),
                  width: 2.2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: _capturedPath != null
                    ? Image.file(
                  File(_capturedPath!),
                  fit: BoxFit.cover,
                  width: double.infinity,
                )
                    : _useSampleDocument
                    ? Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  color: const Color(0xFFDADAE2),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Study Notes',
                        style: TextStyle(
                          color: Color(0xFF2D3436),
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Divider(color: Colors.blueAccent, thickness: 1.5),
                      SizedBox(height: 12),
                      Text(
                        '- Be Focused\n\n- Practice Regularly\n\n- Believe in Yourself',
                        style: TextStyle(
                          color: Color(0xFF1E272E),
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                          height: 1.5,
                        ),
                      ),
                      Spacer(),
                      Center(
                        child: Icon(
                          Icons.sentiment_satisfied_alt_rounded,
                          size: 46,
                          color: Color(0xFF2D3436),
                        ),
                      ),
                      SizedBox(height: 20),
                    ],
                  ),
                )
                    : const Center(
                  child: Text(
                    'Align document inside frame',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _captureFromCamera,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: Center(
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: Colors.black),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _captureFromCamera,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white38),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Retake'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: FilledButton(
                    onPressed: _saveScannedNote,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
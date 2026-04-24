import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/entry.dart';

const List<String> availableTags = [
  'Travel',
  'Food',
  'Erasmus',
  'Ideas',
  'Culture',
  'Other',
];

class CreateEntryScreen extends StatefulWidget {
  const CreateEntryScreen({super.key});

  @override
  State<CreateEntryScreen> createState() => _CreateEntryScreenState();
}

class _CreateEntryScreenState extends State<CreateEntryScreen> {
  final Set<String> _selectedTags = {};
  final titleController = TextEditingController();
  final TextEditingController textController = TextEditingController();
  DateTime selectedDate = DateTime.now();
  int charCounter = 0;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    textController.addListener(() {
      setState(() {
        charCounter = textController.text.length;
      });
    });
  }

  @override
  void dispose() {
    titleController.dispose();
    textController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Z galerii'),
              onTap: () {
                Navigator.pop(context);
                _getImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Z aparatu'),
              onTap: () {
                Navigator.pop(context);
                _getImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _getImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _imagePath = picked.path);
    }
  }

  Future<void> confirmation() async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Do you want to leave?'),
          content: const Text('If you proceed you will lose your typed info.'),
          actions: [
            TextButton(
              child: const Text('Yes'),
              onPressed: () => Navigator.pop(context, true),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No'),
            ),
          ],
        );
      },
    );

    if (isConfirmed == true && mounted) {
      Navigator.pop(context);
    }
  }

  void save() {
    final title = titleController.text.trim();
    final text = textController.text.trim();

    if (title.isNotEmpty && text.isNotEmpty) {
      Entry newEntry = Entry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        text: text,
        date: selectedDate,
        isFav: false,
        tags: _selectedTags.toList(),
        imagePath: _imagePath,
      );
      Navigator.pop(context, newEntry);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in both title and content'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        title: const Text('New Memory', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          color: Colors.white,
          onPressed: confirmation,
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          TextButton(
            onPressed: save,
            child: const Text(
              'SAVE',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colorScheme.primary, colorScheme.primaryContainer],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              TextField(
                controller: titleController,
                style: TextStyle(color: colorScheme.onPrimary),
                decoration: InputDecoration(
                  hintText: 'Give it a title!',
                  hintStyle: TextStyle(color: colorScheme.onPrimary.withOpacity(0.7)),
                  prefixIcon: Icon(Icons.title, color: colorScheme.onPrimary),
                  filled: true,
                  fillColor: colorScheme.onPrimary.withOpacity(0.1),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: colorScheme.onPrimary.withOpacity(0.5)),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: colorScheme.onPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: textController,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(color: colorScheme.onPrimary),
                decoration: InputDecoration(
                  hintText: 'Tell us what happened!',
                  hintStyle: TextStyle(color: colorScheme.onPrimary.withOpacity(0.7)),
                  suffixText: '$charCounter',
                  suffixStyle: TextStyle(color: colorScheme.onPrimary.withOpacity(0.7)),
                  filled: true,
                  fillColor: colorScheme.onPrimary.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Divider(height: 20, thickness: 0.5, color: colorScheme.onPrimary.withOpacity(0.3)),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text('Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.onPrimary.withOpacity(0.2),
                  foregroundColor: colorScheme.onPrimary,
                ),
              ),
              const SizedBox(height: 24),
              Divider(height: 20, thickness: 0.5, color: colorScheme.onPrimary.withOpacity(0.3)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FilledButton.icon(
                    onPressed: _showImageSourceActionSheet,
                    icon: const Icon(Icons.add_a_photo, size: 18),
                    label: const Text('Add Photo'),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.onPrimary.withOpacity(0.2),
                      foregroundColor: colorScheme.onPrimary,
                    ),
                  ),
                  if (_imagePath != null)
                    IconButton(
                      onPressed: () => setState(() => _imagePath = null),
                      icon: const Icon(Icons.cancel),
                      color: colorScheme.onPrimary,
                    ),
                ],
              ),
              if (_imagePath != null) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    File(_imagePath!),
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Divider(color: colorScheme.onPrimary.withOpacity(0.3)),
              ),
              Text(
                'Select Tags',
                style: TextStyle(
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: availableTags.map((tag) {
                  final isSelected = _selectedTags.contains(tag);
                  return FilterChip(
                    label: Text(tag),
                    selected: isSelected,
                    selectedColor: colorScheme.onPrimary,
                    checkmarkColor: colorScheme.primary,
                    labelStyle: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    backgroundColor: Colors.transparent,
                    side: BorderSide(
                      color: isSelected ? colorScheme.onPrimary : colorScheme.onPrimary.withOpacity(0.4),
                    ),
                    shape: const StadiumBorder(),
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
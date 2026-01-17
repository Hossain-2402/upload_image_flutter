import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;
/* https://imgs.search.brave.com/uDEcwBKmk2pulTQswWm7XSMR4qrHMDyagzZBYVIMHLs/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly9jZG4u/dmVjdG9yc3RvY2su/Y29tL2kvNTAwcC8y/OC82Ni9ncmF5LXBy/b2ZpbGUtc2lsaG91/ZXR0ZS1hdmF0YXIt/dmVjdG9yLTIxNTQy/ODY2LmpwZw */
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://rvcociafgfxvkgehunam.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJ2Y29jaWFmZ2Z4dmtnZWh1bmFtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc1NDU1NzQsImV4cCI6MjA4MzEyMTU3NH0.DdqmIppf2OQCGyF8npRvc-7deX3qowal26dLrqdnF5o',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MyHomePage(title: 'Image Picker Web'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  Uint8List? _pickedImage;
String? _netImage;

  Future<String> uploadBytes(Uint8List bytes) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';

    await supabase.storage
        .from('images')
        .uploadBinary(
          fileName,
          bytes,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );

    return supabase.storage.from('images').getPublicUrl(fileName);
  }

  Future<void> _pickImage() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.image);

    if (res == null) return;

    setState(() {
      _pickedImage = res.files.single.bytes;
    });

    if (_pickedImage != null) {
      final url = await uploadBytes(_pickedImage!);
      print('Image URL: $url');
      setState(() {
      		_netImage = url;
            });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.black,
              foregroundImage: _pickedImage != null
                  ? NetworkImage(_netImage!)
                  : null,
            ),
            const SizedBox(height: 25),
            IconButton(
              onPressed: _pickImage,
              icon: const Icon(Icons.add),
              iconSize: 30,
            ),
          ],
        ),
      ),
    );
  }
}

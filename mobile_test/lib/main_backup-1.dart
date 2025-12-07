import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mobile Test Form',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LeadFormPage(),
    );
  }
}

class LeadFormPage extends StatefulWidget {
  const LeadFormPage({super.key});

  @override
  _LeadFormPageState createState() => _LeadFormPageState();
}

class _LeadFormPageState extends State<LeadFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nikController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();
  DateTime? _tanggalLahir;
  XFile? _selfie;
  XFile? _ktp;
  bool _isSubmitting = false;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(bool isSelfie) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        if (isSelfie) {
          _selfie = image;
        } else {
          _ktp = image;
        }
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() && _tanggalLahir != null) {
      setState(() {
        _isSubmitting = true;
      });

      try {
        // 1️⃣ Call Dukcapil API
        final dukcapilResponse = await http.post(
          Uri.parse('http://localhost:5142/thirdparty/dukcapil/check'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "Nik": _nikController.text,
            "Nama": _namaController.text,
            "TanggalLahir": _tanggalLahir!.toIso8601String()
          }),
        );

        if (dukcapilResponse.statusCode != 200) {
          _showResult("Dukcapil API error: ${dukcapilResponse.statusCode}");
          return;
        }

        final dukcapilData = jsonDecode(dukcapilResponse.body);
        if (dukcapilData['stopper'] == true) {
          _showResult("Dukcapil check failed: ${dukcapilData['status']}");
          return;
        }

        // 2️⃣ Call SLIK API
        final slikResponse = await http.post(
          Uri.parse('http://localhost:5142/thirdparty/slik/check'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "Nik": _nikController.text,
            "Nama": _namaController.text,
            "TanggalLahir": _tanggalLahir!.toIso8601String()
          }),
        );

        if (slikResponse.statusCode != 200) {
          _showResult("SLIK API error: ${slikResponse.statusCode}");
          return;
        }

        final slikData = jsonDecode(slikResponse.body);
        if (slikData['stopper'] == true) {
          _showResult(
              "SLIK check failed: kolektibilitas ${slikData['kolektibilitas']}");
          return;
        }

        // 3️⃣ Submit to LOS
        final losResponse = await http.post(
          Uri.parse('http://localhost:5142/los/lead'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "Nik": _nikController.text,
            "Nama": _namaController.text,
            "TanggalLahir": _tanggalLahir!.toIso8601String(),
            "SelfiePath": _selfie?.path ?? "",
            "KtpPath": _ktp?.path ?? "",
            "Status": "submitted"
          }),
        );

        if (losResponse.statusCode != 200) {
          _showResult("LOS API error: ${losResponse.statusCode}");
          return;
        }

        final losData = jsonDecode(losResponse.body);
        _showResult("Lead submitted: ${losData['leadStatus']}");

        _resetForm();
      } catch (e) {
        _showResult("Error: $e");
      } finally {
        setState(() {
          _isSubmitting = false;
        });
      }
    } else {
      _showResult("Lengkapi semua field dan pilih tanggal lahir.");
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nikController.clear();
    _namaController.clear();
    _tanggalLahir = null;
    _selfie = null;
    _ktp = null;
  }

  void _showResult(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Result"),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text("OK"))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mobile Test Form')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nikController,
                decoration: const InputDecoration(labelText: 'NIK'),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isEmpty ? 'NIK wajib diisi' : null,
              ),
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (value) =>
                    value!.isEmpty ? 'Nama wajib diisi' : null,
              ),
              ListTile(
                title: Text(_tanggalLahir == null
                    ? 'Pilih Tanggal Lahir'
                    : _tanggalLahir!.toLocal().toIso8601String().split('T')[0]),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime(1990),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() {
                      _tanggalLahir = picked;
                    });
                  }
                },
              ),
              ElevatedButton(
                  onPressed: () => _pickImage(true), child: const Text('Upload Selfie')),
              ElevatedButton(
                  onPressed: () => _pickImage(false), child: const Text('Upload KTP')),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitForm,
                child: _isSubmitting
                    ? const CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2)
                    : const Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

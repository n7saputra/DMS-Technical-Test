import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mobile Test',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LeadFormPage(),
    );
  }
}

class LeadFormPage extends StatefulWidget {
  const LeadFormPage({super.key});
  @override
  State<LeadFormPage> createState() => _LeadFormPageState();
}

class _LeadFormPageState extends State<LeadFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nikController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _tglLahirController = TextEditingController();

  File? selfieFile;
  File? ktpFile;

  final picker = ImagePicker();
  bool isSubmitting = false;
  String resultMessage = '';

  Future<void> pickImage(bool isSelfie) async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        if (isSelfie) {
          selfieFile = File(pickedFile.path);
        } else {
          ktpFile = File(pickedFile.path);
        }
      });
    }
  }

  Future<Map<String, dynamic>> callDukcapil(String nik, String nama, String tglLahir) async {
    final url = Uri.parse('http://localhost:5142/thirdparty/dukcapil/check');
    final response = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nik': nik, 'nama': nama, 'tanggalLahir': tglLahir}));
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> callSlik(String nik) async {
    final url = Uri.parse('http://localhost:5142/thirdparty/slik/check');
    final response = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nik': nik}));
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> submitLOS(Map<String, dynamic> data) async {
    final url = Uri.parse('http://localhost:5142/los/lead');
    final response = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data));
    return jsonDecode(response.body);
  }

  Future<void> handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (selfieFile == null || ktpFile == null) {
      setState(() {
        resultMessage = 'Harap pilih file selfie dan KTP';
      });
      return;
    }

    setState(() {
      isSubmitting = true;
      resultMessage = '';
    });

    final nik = _nikController.text;
    final nama = _namaController.text;
    final tglLahir = _tglLahirController.text;

    try {
      final dukcapilRes = await callDukcapil(nik, nama, tglLahir);
      if (dukcapilRes['stopper'] == true) {
        setState(() {
          resultMessage = 'Stopper Dukcapil: ${dukcapilRes['message']}';
          isSubmitting = false;
        });
        return;
      }

      final slikRes = await callSlik(nik);
      if (slikRes['stopper'] == true) {
        setState(() {
          resultMessage = 'Stopper SLIK: Kolektibilitas ${slikRes['kolektibilitas']}';
          isSubmitting = false;
        });
        return;
      }

      final losRes = await submitLOS({
        'nik': nik,
        'nama': nama,
        'tanggalLahir': tglLahir,
        'selfie': selfieFile!.path,
        'ktp': ktpFile!.path,
        'dukcapil': dukcapilRes,
        'slik': slikRes,
      });

      setState(() {
        resultMessage = 'LOS submit: ${losRes['status']}';
        isSubmitting = false;
      });
    } catch (e) {
      setState(() {
        resultMessage = 'Error: $e';
        isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lead Form')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(children: [
              TextFormField(
                controller: _nikController,
                decoration: const InputDecoration(labelText: 'NIK'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Harap isi NIK' : null,
              ),
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (value) => value!.isEmpty ? 'Harap isi nama' : null,
              ),
              TextFormField(
                controller: _tglLahirController,
                decoration: const InputDecoration(labelText: 'Tanggal Lahir (YYYY-MM-DD)'),
                validator: (value) => value!.isEmpty ? 'Harap isi tanggal lahir' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton(
                      onPressed: () => pickImage(true),
                      child: const Text('Pilih Selfie')),
                  const SizedBox(width: 16),
                  selfieFile != null ? Text('✓ ${selfieFile!.path.split('/').last}') : const Text('Belum pilih')
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ElevatedButton(
                      onPressed: () => pickImage(false),
                      child: const Text('Pilih KTP')),
                  const SizedBox(width: 16),
                  ktpFile != null ? Text('✓ ${ktpFile!.path.split('/').last}') : const Text('Belum pilih')
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: isSubmitting ? null : handleSubmit,
                child: isSubmitting ? const CircularProgressIndicator() : const Text('Submit'),
              ),
              const SizedBox(height: 24),
              Text(resultMessage, style: const TextStyle(color: Colors.red)),
            ]),
          ),
        ),
      ),
    );
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mobile Test Form',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: LeadFormPage(),
    );
  }
}

class LeadFormPage extends StatefulWidget {
  @override
  _LeadFormPageState createState() => _LeadFormPageState();
}

class _LeadFormPageState extends State<LeadFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nikController = TextEditingController();
  final _namaController = TextEditingController();
  final _tglController = TextEditingController();

  Future<void> submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final nik = _nikController.text;
    final nama = _namaController.text;
    final tgl = _tglController.text;

    try {
      // 1️⃣ Call Dukcapil API
      final dukcapilResp = await http.post(
        Uri.parse('http://localhost:5142/thirdparty/dukcapil/check'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nik': nik, 'nama': nama, 'tanggalLahir': tgl}),
      );
      final dukcapilData = jsonDecode(dukcapilResp.body);

      if (dukcapilData['stopper'] == true) {
        _showResult('Dukcapil: STOPPER → ${dukcapilData['message']}');
        return;
      }

      // 2️⃣ Call SLIK API
      final slikResp = await http.post(
        Uri.parse('http://localhost:5142/thirdparty/slik/check'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nik': nik}),
      );
      final slikData = jsonDecode(slikResp.body);

      if (slikData['stopper'] == true) {
        _showResult('SLIK: STOPPER → kolektibilitas ${slikData['kolektibilitas']}');
        return;
      }

      // 3️⃣ Submit ke LOS
      final losResp = await http.post(
        Uri.parse('http://localhost:5142/los/lead'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'Nik': nik, 'Nama': nama, 'TanggalLahir': tgl}),
      );

      _showResult('LOS Response: ${losResp.body}');
    } catch (e) {
      _showResult('Error: $e');
    }
  }

  void _showResult(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Result'),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text('OK'))
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nikController.dispose();
    _namaController.dispose();
    _tglController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mobile Test Form')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nikController,
                decoration: InputDecoration(labelText: 'NIK'),
                keyboardType: TextInputType.number,
                validator: (val) =>
                    val == null || val.isEmpty ? 'NIK wajib diisi' : null,
              ),
              TextFormField(
                controller: _namaController,
                decoration: InputDecoration(labelText: 'Nama'),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Nama wajib diisi' : null,
              ),
              TextFormField(
                controller: _tglController,
                decoration:
                    InputDecoration(labelText: 'Tanggal Lahir (YYYY-MM-DD)'),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Tanggal wajib diisi' : null,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                  onPressed: submitForm, child: Text('Submit Lead'))
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:io';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/book.dart';
import 'dart:convert'; // for utf8

class BulkUploadScreen extends StatefulWidget {
  const BulkUploadScreen({super.key});

  @override
  State<BulkUploadScreen> createState() => _BulkUploadScreenState();
}

class _BulkUploadScreenState extends State<BulkUploadScreen> {
  String? _filePath;
  bool _isLoading = false;
  int _insertedCount = 0;

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() => _filePath = result.files.single.path!);
    }
  }

  Future<void> _uploadBooks() async {
    if (_filePath == null) return;

    setState(() {
      _isLoading = true;
      _insertedCount = 0;
    });

    try {
      final input = File(_filePath!).openRead();
      final fields = await input
          .transform(utf8.decoder)
          .transform(const CsvToListConverter())
          .toList();

      // Assuming first row is header
      for (int i = 1; i < fields.length; i++) {
        final row = fields[i];
        if (row.length < 4) continue; // skip invalid rows

        final title = row[0].toString();
        final author = row[1].toString();
        final genre = row[2].toString();
        final quantity = int.tryParse(row[3].toString()) ?? 1;

        final book = Book(
          title: title,
          author: author,
          genre: genre,
          quantity: quantity,
          available: quantity,
        );

        await DBHelper.insertBook(book);
        _insertedCount++;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("$_insertedCount books uploaded successfully")),
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Bulk Upload Books")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _filePath == null
                ? const Text("No file selected")
                : Text("Selected: $_filePath"),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.attach_file),
              onPressed: _pickFile,
              label: const Text("Choose CSV File"),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.cloud_upload),
              onPressed: _filePath != null && !_isLoading ? _uploadBooks : null,
              label: const Text("Upload Books"),
            ),
            if (_isLoading) ...[
              const SizedBox(height: 20),
              const CircularProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}

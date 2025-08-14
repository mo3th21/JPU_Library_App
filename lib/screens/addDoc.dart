import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class AcademicFormScreen extends StatefulWidget {
  const AcademicFormScreen({super.key});

  @override
  State<AcademicFormScreen> createState() => _AcademicFormScreenState();
}

class _AcademicFormScreenState extends State<AcademicFormScreen> {
  final _subjectController = TextEditingController();
  final _doctorNameController = TextEditingController();
  String? _selectedFaculty;
  String? _selectedMajor;
  final List<File> _pdfFiles = [];
  bool _isLoading = false;

  final Map<String, List<String>> _facultyMajors = {
    
    'كلية الآداب': [
      'اللغة العربية وآدابها',
      'اللغة الإنجليزية وآدابها',
      'لغة إنجليزية /ترجمة',
    ],
    'كلية الأعمال': [
      'إدارة الأعمال',
      'المحاسبة',
      'إدارة عامة',
      'علوم المالية والمصرفية',
      'إدارة الموارد البشرية',
    ],
    'كلية العلوم التربوية': [
      'معلم صف',
      'تربية خاصة',
      'التربية المهنية والسلامة العامة',
      'تربية رياضية',
    ],
    'كلية العلوم': [
      'الكيمياء',
      'علوم حياتية',
      'الرياضيات',
    ],
    'كلية علوم الحاسوب وتكنولوجيا المعلومات': [
      'علم حاسوب',
      'شبكات حاسوب',
      'الأمن السيبراني',
    ],
    'كلية الزراعة(علوم زراعية)': [
      'إنتاج نباتي وقاية',
      'إنتاج حيواني ووقاية',
      'اقتصاد إرشاد زراعي',
      'علم الغذاء والتغذية',
    ],
    'كلية الحقوق': ['حقوق'],
    'كلية العلوم الطبية التطبيقية': [
      'العلاج الطبيعي',
      'العلوم الطبية المخبرية',
    ],
    'كلية التمريض': ['تمريض'],
    'كلية الشريعة': ['فقه وأصوله'],
    'كلية الهندسة': [
      'هندسة مدنية',
      'هندسة العمارة',
    ],
    'كلية الصيدلة': ['صيدلة'],
  };


  Future<void> _pickPDF() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _pdfFiles.add(File(result.files.single.path!));
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking PDF: $e')),
      );
    }
  }

  Future<void> _submitForm() async {
    if (_selectedFaculty == null ||
        _selectedMajor == null ||
        _subjectController.text.isEmpty ||
        _doctorNameController.text.isEmpty ||
        _pdfFiles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields and upload PDFs')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not authenticated');

      List<String> pdfUrls = [];

      for (var file in _pdfFiles) {
        final String fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('academic_docs')
            .child(user.uid)
            .child(fileName);

        final metadata = SettableMetadata(
          contentType: 'application/pdf',
          customMetadata: {
            'uploadedBy': user.uid,
            'timestamp': DateTime.now().toString(),
            'faculty': _selectedFaculty!,
            'major': _selectedMajor!,
            'doctorName': _doctorNameController.text,
          },
        );

        final uploadTask = storageRef.putFile(file, metadata);

        await uploadTask;
        final pdfUrl = await storageRef.getDownloadURL();
        pdfUrls.add(pdfUrl);
      }

      await FirebaseFirestore.instance.collection('academic_docs').add({
        'faculty': _selectedFaculty,
        'major': _selectedMajor,
        'subject': _subjectController.text.trim(),
        'doctorName': _doctorNameController.text.trim(),
        'pdfUrls': pdfUrls,
        'userId': user.uid,
        'timestamp': FieldValue.serverTimestamp(),
      });

      setState(() {
        _selectedFaculty = null;
        _selectedMajor = null;
        _subjectController.clear();
        _doctorNameController.clear();
        _pdfFiles.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Documents added successfully!')),
      );
    } catch (e) {
      print('Error during submission: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding documents: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _doctorNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Academic Documents', 
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1B5E20),
      ),
      body: Container(
        decoration: BoxDecoration(
          color: Colors.grey[50],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedFaculty,
                isExpanded: true,
                icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF1B5E20)),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[200],
                  labelText: 'College Name',
                  labelStyle: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 3),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                dropdownColor: Colors.grey[200],
                menuMaxHeight: 200,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                items: _facultyMajors.keys.map((String faculty) {
                  return DropdownMenuItem<String>(
                    value: faculty,
                    child: Text(
                      faculty,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.2,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedFaculty = newValue;
                    _selectedMajor = null;
                  });
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedMajor,
                isExpanded: true,
                icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF1B5E20)),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[200],
                  labelText: 'Major Name',
                  labelStyle: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 3),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                dropdownColor: Colors.grey[200],
                menuMaxHeight: 200,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                items: _selectedFaculty != null
                    ? _facultyMajors[_selectedFaculty]!.map((String major) {
                        return DropdownMenuItem<String>(
                          value: major,
                          child: Text(
                            major,
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.2,
                            ),
                          ),
                        );
                      }).toList()
                    : [],
                onChanged: _selectedFaculty != null
                    ? (String? newValue) {
                        setState(() {
                          _selectedMajor = newValue;
                        });
                      }
                    : null,
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _subjectController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[200],
                  labelText: 'Subject Name',
                  hintText: 'Enter subject name...',
                  labelStyle: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 3),
                  ),
                ),
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _doctorNameController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[200],
                  labelText: 'Professor Name',
                  hintText: 'Enter professor name...',
                  labelStyle: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black, width: 3),
                  ),
                ),
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                icon: const Icon(Icons.upload_file, color: Colors.white),
                label: const Text(
                  'Upload PDF File',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _pickPDF,
              ),

              if (_pdfFiles.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('Selected PDFs:', style: TextStyle(fontWeight: FontWeight.bold)),
                ListView.builder(
                  shrinkWrap: true,
                  itemCount: _pdfFiles.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      dense: true,
                      title: Text(
                        _pdfFiles[index].path.split('/').last,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _pdfFiles.removeAt(index);
                          });
                        },
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Save',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

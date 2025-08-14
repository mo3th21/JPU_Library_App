import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:jpulibrary/screens/addDoc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class PDFListScreen extends StatefulWidget {
  const PDFListScreen({super.key});

  @override
  State<PDFListScreen> createState() => _PDFListScreenState();
}

class _PDFListScreenState extends State<PDFListScreen> {
  String _searchQuery = '';
  String? _selectedFaculty;
  String? _selectedMajor;
  final TextEditingController _searchController = TextEditingController();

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

  Future<void> _openPDF(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch $url');
    }
  }

  Query<Map<String, dynamic>> _buildQuery() {
    Query<Map<String, dynamic>> query = FirebaseFirestore.instance.collection('academic_docs');
    
    if (_selectedFaculty != null) {
      query = query.where('faculty', isEqualTo: _selectedFaculty);
    }
    
    if (_selectedMajor != null) {
      query = query.where('major', isEqualTo: _selectedMajor);
    }
    
    return query.orderBy('timestamp', descending: true);
  }

  bool _filterBySearch(Map<String, dynamic> data) {
    if (_searchQuery.isEmpty) return true;
    
    final searchLower = _searchQuery.toLowerCase();
    return (data['subject']?.toString().toLowerCase().contains(searchLower) ?? false) ||
           (data['doctorName']?.toString().toLowerCase().contains(searchLower) ?? false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: AppBar(
        title: const Text('Academic Documents', 
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1B5E20),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by subject or doctor name...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF1A1F24),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFFE0E3E7),
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFFE0E3E7),
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFF1A1F24),
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                
                // Filter Dropdowns
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
                        child: DropdownButtonFormField<String>(
                          value: _selectedFaculty,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Faculty',
                            labelStyle: const TextStyle(
                              color: Color(0xFF57636C),
                              fontSize: 14,
                              fontWeight: FontWeight.normal,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFFE0E3E7), width: 2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFFE0E3E7), width: 2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFF1A1F24), width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          style: const TextStyle(
                            color: Color(0xFF1A1F24),
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                          ),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFF57636C),
                            size: 24,
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text(
                                'All Faculties',
                                style: TextStyle(
                                  color: Color(0xFF57636C),
                                  fontSize: 14,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ),
                            ..._facultyMajors.keys.map((String faculty) {
                              return DropdownMenuItem(
                                value: faculty,
                                child: Text(
                                  faculty,
                                  style: const TextStyle(
                                    color: Color(0xFF1A1F24),
                                    fontSize: 14,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              );
                            }),
                          ],
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedFaculty = newValue;
                              _selectedMajor = null;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
                        child: DropdownButtonFormField<String>(
                          value: _selectedMajor,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Major',
                            labelStyle: const TextStyle(
                              color: Color(0xFF57636C),
                              fontSize: 14,
                              fontWeight: FontWeight.normal,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFFE0E3E7), width: 2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFFE0E3E7), width: 2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFF1A1F24), width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          style: const TextStyle(
                            color: Color(0xFF1A1F24),
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                          ),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFF57636C),
                            size: 24,
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text(
                                'All Majors',
                                style: TextStyle(
                                  color: Color(0xFF57636C),
                                  fontSize: 14,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ),
                            if (_selectedFaculty != null)
                              ..._facultyMajors[_selectedFaculty]!.map((String major) {
                                return DropdownMenuItem(
                                  value: major,
                                  child: Text(
                                    major,
                                    style: const TextStyle(
                                      color: Color(0xFF1A1F24),
                                      fontSize: 14,
                                      fontWeight: FontWeight.normal,
                                    ),
                                  ),
                                );
                              }),
                          ],
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedMajor = newValue;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // PDF List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _buildQuery().snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No documents found'));
                }

                final filteredDocs = snapshot.data!.docs
                    .map((doc) => doc.data() as Map<String, dynamic>)
                    .where(_filterBySearch)
                    .toList();

                if (filteredDocs.isEmpty) {
                  return const Center(child: Text('No matching documents found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final data = filteredDocs[index];
                    final timestamp = (data['timestamp'] as Timestamp).toDate();
                    final formattedDate = DateFormat('yyyy-MM-dd HH:mm').format(timestamp);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.15),
                            spreadRadius: 2,
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            if (data['pdfUrl'] != null) {
                              _openPDF(data['pdfUrl']);
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1B5E20).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.picture_as_pdf,
                                        color: Color(0xFF1B5E20),
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            data['subject'] ?? 'Untitled',
                                            style: const TextStyle(
                                              color: Color(0xFF2D3748),
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'Dr. ${data['doctorName']}',
                                            style: const TextStyle(
                                              color: Color(0xFF4A5568),
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                const Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: Color(0xFFE2E8F0),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.school,
                                                color: Color(0xFF4A5568),
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  data['faculty'],
                                                  style: const TextStyle(
                                                    color: Color(0xFF4A5568),
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.book,
                                                color: Color(0xFF4A5568),
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  data['major'],
                                                  style: const TextStyle(
                                                    color: Color(0xFF4A5568),
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF7FAFC),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        formattedDate,
                                        style: const TextStyle(
                                          color: Color(0xFF4A5568),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 37, 152, 43),
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AcademicFormScreen(),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
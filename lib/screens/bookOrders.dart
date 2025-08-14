import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:google_fonts/google_fonts.dart';

class BookOrdersScreen extends StatelessWidget {
  const BookOrdersScreen({super.key});

  void _toggleReadStatus(DocumentSnapshot document, bool currentStatus) {
    FirebaseFirestore.instance
        .collection('book_orders')
        .doc(document.id)
        .update({'isRead': !currentStatus})
        .then((_) {
          print('Status updated successfully');
        })
        .catchError((error) {
          print('Error updating status: $error');
        });
  }

  void _generatePdf(BuildContext context) async {
    final pdf = pw.Document();

    // تحميل خط عربي من Google Fonts
    final arabicFont = await PdfGoogleFonts.amiriRegular();

    // جلب الطلبات المميزة بـ isRead: true من Firestore
    final querySnapshot = await FirebaseFirestore.instance
        .collection('book_orders')
        .where('isRead', isEqualTo: true)
        .get();

    final orders = querySnapshot.docs;

    // طباعة عدد الطلبات للتحقق
    print('Total read orders fetched: ${orders.length}');

    // إنشاء محتوى ملف PDF مع صفحات متعددة
    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          theme: pw.ThemeData.withFont(base: arabicFont),
          textDirection: pw.TextDirection.rtl,
        ),
        build: (pw.Context context) {
          return orders.map((doc) {
            final order = doc.data() as Map<String, dynamic>;
            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 16),
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'العنوان: ${order['title'] ?? 'غير متوفر'}',
                    style: pw.TextStyle(
                      font: arabicFont,
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'المؤلف: ${order['author'] ?? 'غير معروف'}',
                    style: pw.TextStyle(
                      font: arabicFont,
                    ),
                  ),
                  pw.Text(
                    'الناشر: ${order['publisher'] ?? 'غير معروف'}',
                    style: pw.TextStyle(
                      font: arabicFont,
                    ),
                  ),
                  pw.Text(
                    'السنة: ${order['year']?.toString() ?? 'غير معروفة'}',
                    style: pw.TextStyle(
                      font: arabicFont,
                    ),
                  ),
                  pw.Text(
                    'التاريخ: ${order['timestamp']?.toDate().toString() ?? 'غير معروف'}',
                    style: pw.TextStyle(
                      font: arabicFont,
                    ),
                  ),
                ],
              ),
            );
          }).toList();
        },
      ),
    );

    // عرض أو تنزيل ملف PDF
    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Book Orders',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
             color: Colors.white,
            onPressed: () => _generatePdf(context),
          ),
        ],
        centerTitle: true,
        backgroundColor: Colors.green.shade800,
        elevation: 2,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('book_orders').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final orders = snapshot.data?.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders?.length ?? 0,
            itemBuilder: (context, index) {
              final document = orders![index];
              final order = document.data() as Map<String, dynamic>;
              final bool isRead = order['isRead'] ?? false;

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isRead ? Colors.green.shade200 : Colors.grey.shade300,
                    width: 1,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isRead 
                          ? [Colors.green.shade50, Colors.white]
                          : [Colors.grey.shade50, Colors.white],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                order['title'] ?? 'No Title',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: const Color.fromARGB(255, 5, 5, 5),
                                  letterSpacing: 0.5,
                                  shadows: [
                                    Shadow(
                                      offset: const Offset(0, 1),
                                      blurRadius: 2,
                                      color: Colors.black.withOpacity(0.1),
                                    ),
                                  ],
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _toggleReadStatus(document, isRead),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isRead 
                                      ? Colors.green.shade100 
                                      : Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isRead ? Icons.check_circle : Icons.radio_button_unchecked,
                                      size: 18,
                                      color: isRead 
                                          ? Colors.green.shade800 
                                          : Colors.grey.shade700,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isRead ? 'Read' : 'Unread',
                                      style: TextStyle(
                                        color: isRead 
                                            ? Colors.green.shade800 
                                            : Colors.grey.shade700,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(Icons.person, 'Author', order['author'] ?? 'Unknown'),
                        _buildInfoRow(Icons.business, 'Publisher', order['publisher'] ?? 'Unknown'),
                        _buildInfoRow(Icons.calendar_today, 'Year', order['year']?.toString() ?? 'Unknown'),
                        _buildInfoRow(Icons.access_time, 'Timestamp', 
                            order['timestamp']?.toDate().toString() ?? 'Unknown'),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Colors.green.shade800),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ignore_for_file: unused_import, prefer_const_constructors, use_build_context_synchronously

import 'dart:io';
import 'package:djaj/models/TableEntry.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/client_data.dart';
import 'package:djaj/BarNavigation/Geston_Table_buyer.dart';

class EnhancedPdfGenerator {
  static Future<void> generateComprehensivePdf({
    required BuildContext context,
    required ClientData? client,
    required DateTime selectedMonth,
    required List<TableEntry> tableData,
    required Map<String, double> totals,
  }) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      final arabicFont = pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-Regular.ttf'));
      final boldFont = pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-Bold.ttf'));
      final logoBytes = await rootBundle.load('assets/images/logo.png');

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          build: (pw.Context context) {
            return [
              _buildPdfHeader(client, selectedMonth, arabicFont, boldFont, logoBytes.buffer.asUint8List()),
              pw.SizedBox(height: 20),
              _buildSummarySection(totals, arabicFont, boldFont),
              pw.SizedBox(height: 20),
              _buildDataTable(tableData, selectedMonth, arabicFont, boldFont),
              pw.SizedBox(height: 20),
              _buildPdfFooter(arabicFont),
            ];
          },
        ),
      );

      final directory = await getExternalStorageDirectory();
      final path = directory!.path;
      final fileName = 'جدول_${client?.name ?? 'العميل'}_${selectedMonth.year}_${selectedMonth.month}.pdf';
      final file = File('$path/$fileName');
      await file.writeAsBytes(await pdf.save());

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text('✅ تم حفظ PDF: $fileName')),
            ],
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      _showShareOptions(context, file, fileName);
    } catch (e) {
      Navigator.pop(context);
      print("❌ خطأ في إنشاء PDF: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ خطأ في إنشاء PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  static pw.Widget _buildPdfHeader(
    ClientData? client,
    DateTime selectedMonth,
    pw.Font arabicFont,
    pw.Font boldFont,
    Uint8List logoBytes,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue50,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Image(pw.MemoryImage(logoBytes), width: 60, height: 60),
              pw.Text(
                'جدول بيانات العميل',
                style: pw.TextStyle(font: boldFont, fontSize: 24, color: PdfColors.blue800),
              ),
              pw.Text(_formatDate(DateTime.now()), style: pw.TextStyle(font: arabicFont, fontSize: 12)),
            ],
          ),
          pw.SizedBox(height: 10),
          if (client != null) ...[
            pw.Text('اسم العميل: ${client.name}', style: pw.TextStyle(font: boldFont, fontSize: 18)),
            pw.Text('رقم الهاتف: ${client.phone}', style: pw.TextStyle(font: arabicFont, fontSize: 14)),
            pw.Text('المدينة: ${client.city}', style: pw.TextStyle(font: arabicFont, fontSize: 14)),
          ],
          pw.Text('الشهر: ${_getArabicMonthName(selectedMonth)}', style: pw.TextStyle(font: boldFont, fontSize: 16)),
        ],
      ),
    );
  }

  static pw.Widget _buildSummarySection(
    Map<String, double> totals,
    pw.Font arabicFont,
    pw.Font boldFont,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        color: PdfColors.green50,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        children: [
          pw.Text('ملخص الشهر', style: pw.TextStyle(font: boldFont, fontSize: 18)),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryItem('إجمالي الوزن', formatNumber(totals['weight']), arabicFont, boldFont),
              _buildSummaryItem('إجمالي المبلغ', formatNumber(totals['total']), arabicFont, boldFont),
              _buildSummaryItem('المدفوع', formatNumber(totals['paid']), arabicFont, boldFont),
              _buildSummaryItem('المتبقي', formatNumber(totals['remaining']), arabicFont, boldFont),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSummaryItem(
    String title,
    String value,
    pw.Font arabicFont,
    pw.Font boldFont,
  ) {
    return pw.Column(
      children: [
        pw.Text(title, style: pw.TextStyle(font: arabicFont, fontSize: 12)),
        pw.Text(value, style: pw.TextStyle(font: boldFont, fontSize: 14)),
      ],
    );
  }

  static pw.Widget _buildDataTable(
    List<TableEntry> tableData,
    DateTime selectedMonth,
    pw.Font arabicFont,
    pw.Font boldFont,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildTableCell('الباقي', boldFont, isHeader: true),
            _buildTableCell('المدفوع', boldFont, isHeader: true),
            _buildTableCell('المجموع', boldFont, isHeader: true),
            _buildTableCell('الثمن', boldFont, isHeader: true),
            _buildTableCell('الوزن', boldFont, isHeader: true),
            _buildTableCell('التاريخ', boldFont, isHeader: true),
          ],
        ),
        ...tableData.asMap().entries.map((entry) {
          int index = entry.key;
          TableEntry row = entry.value;
          DateTime date = DateTime(selectedMonth.year, selectedMonth.month, index + 1);

          return pw.TableRow(
            decoration: pw.BoxDecoration(
              color: index % 2 == 0 ? PdfColors.grey100 : PdfColors.white,
            ),
            children: [
              _buildTableCell(formatDisplayValue(row.diki), arabicFont),
              _buildTableCell(formatDisplayValue(row.type), arabicFont),
              _buildTableCell(formatDisplayValue(row.total), arabicFont),
              _buildTableCell(formatDisplayValue(row.teen), arabicFont),
              _buildTableCell(formatDisplayValue(row.weight), arabicFont),
              _buildTableCell('${date.day}/${date.month}', arabicFont),
            ],
          );
        }).toList(),
      ],
    );
  }

  static pw.Widget _buildTableCell(String text, pw.Font font, {bool isHeader = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          font: font,
          fontSize: isHeader ? 12 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _buildPdfFooter(pw.Font arabicFont) {
    return pw.Container(
      alignment: pw.Alignment.center,
      child: pw.Text(
        ' تم إنشاء هذا التقرير بواسطة تطبيق إدارة العملاء - ${_formatDate(DateTime.now())}',
        style: pw.TextStyle(font: arabicFont, fontSize: 10, color: PdfColors.grey600),
      ),
    );
  }

  static String formatNumber(dynamic value) {
    if (value == null) return '';
    double? num = double.tryParse(value.toString());
    if (num == null) return value.toString();
    return num == num.toInt() ? num.toInt().toString() : num.toString();
  }

  static String formatDisplayValue(dynamic value) {
    double? num = double.tryParse(value.toString());
    if (num == null) return value.toString();
    if (num == 0) return '-';
    return num == num.toInt() ? num.toInt().toString() : num.toString();
  }

 static String _formatDate(DateTime date) {
  final hours = date.hour.toString().padLeft(2, '0');
  final minutes = date.minute.toString().padLeft(2, '0');
  return '${date.day}/${date.month}/${date.year} - $hours:$minutes';
}

  static String _getArabicMonthName(DateTime date) {
    List<String> arabicMonths = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return '${arabicMonths[date.month - 1]} ${date.year}';
  }


  static void _showShareOptions(BuildContext context, File file, String fileName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    height: 4,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(height: 20),
                  const Text('مشاركة الملف', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      _buildShareOption(
                        icon: Icons.share,
                        color: Colors.blue,
                        label: 'مشاركة عامة',
                        onTap: () async {
                          Navigator.pop(context);
                          await Share.shareXFiles([XFile(file.path)], text: 'جدول بيانات العميل');
                        },
                      ),
                      SizedBox(width: 20),
                      _buildShareOption(
                        icon: FontAwesomeIcons.whatsapp,
                        color: Colors.green,
                        label: 'واتساب',
                        onTap: () async {
                          Navigator.pop(context);
                          await Share.shareXFiles([XFile(file.path)], text: 'جدول بيانات العميل', subject: fileName);
                        },
                      ),
                      SizedBox(width: 20),
                      _buildShareOption(
                        icon: Icons.download,
                        color: Colors.orange,
                        label: 'تنزيل',
                        onTap: () async {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('✅ تم تنزيل الملف!')),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }


  static Widget _buildShareOption({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            radius: 30,
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black87)),
        ],
      ),
    );
  }
}



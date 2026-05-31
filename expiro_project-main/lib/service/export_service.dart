import 'dart:io';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/items.dart';
import '../theme/app_colors.dart';

class ExportService {
  static const String _cairoRegularUrl =
      'https://github.com/google/fonts/raw/main/ofl/cairo/Cairo-Regular.ttf';
  static const String _cairoBoldUrl =
      'https://github.com/google/fonts/raw/main/ofl/cairo/Cairo-Bold.ttf';

  /// Export items as CSV file and share it.
  static Future<String?> exportToCSV({
    required List<Item> items,
    required String langCode,
    required String Function(dynamic) typeLabel,
    required String Function(dynamic) statusLabel,
    required String Function(int) daysLeftLabel,
    required String idHeader,
    required String nameHeader,
    required String categoryHeader,
    required String expiryHeader,
    required String qtyHeader,
    required String statusHeader,
    required String daysLeftHeader,
  }) async {
    try {
      final List<List<dynamic>> rows = [];

      // Add Headers
      rows.add([
        idHeader,
        nameHeader,
        categoryHeader,
        qtyHeader,
        expiryHeader,
        daysLeftHeader,
        statusHeader,
      ]);

      // Add Item Data
      for (final item in items) {
        final formattedDate =
            '${item.expiryDate.month.toString().padLeft(2, '0')}/${item.expiryDate.day.toString().padLeft(2, '0')}/${item.expiryDate.year}';
        
        rows.add([
          item.id,
          item.name,
          typeLabel(item.type),
          item.quantity,
          formattedDate,
          item.daysLeft < 0 ? '-' : daysLeftLabel(item.daysLeft),
          statusLabel(item.status),
        ]);
      }

      // Convert to CSV
      final csvString = const ListToCsvConverter().convert(rows);

      // Save to Temporary file
      final directory = await getTemporaryDirectory();
      final filename =
          'expiro_export_${DateTime.now().millisecondsSinceEpoch}.csv';
      final file = File('${directory.path}/$filename');
      await file.writeAsString(csvString, encoding: utf8);

      // Share
      await Share.shareXFiles(
        [XFile(file.path)],
        text: langCode == 'ar' ? 'تصدير قائمة منتجات إكسبايرو' : 'Expiro Items Export',
      );
      
      return null;
    } catch (e, stack) {
      print('CSV Export Error: $e\n$stack');
      return e.toString();
    }
  }

  /// Helper to download and cache fonts locally to ensure Arabic text works in PDFs.
  static Future<Map<String, pw.Font>> _loadFonts() async {
    final Map<String, pw.Font> fonts = {};
    try {
      final cacheDir = await getApplicationDocumentsDirectory();
      final regularFile = File('${cacheDir.path}/Cairo-Regular.ttf');
      final boldFile = File('${cacheDir.path}/Cairo-Bold.ttf');

      Uint8List regularBytes;
      Uint8List boldBytes;

      if (await regularFile.exists() && await boldFile.exists()) {
        regularBytes = await regularFile.readAsBytes();
        boldBytes = await boldFile.readAsBytes();
      } else {
        // Download regular font
        final regResponse = await http.get(Uri.parse(_cairoRegularUrl)).timeout(const Duration(seconds: 15));
        regularBytes = regResponse.bodyBytes;
        await regularFile.writeAsBytes(regularBytes);

        // Download bold font
        final boldResponse = await http.get(Uri.parse(_cairoBoldUrl)).timeout(const Duration(seconds: 15));
        boldBytes = boldResponse.bodyBytes;
        await boldFile.writeAsBytes(boldBytes);
      }

      fonts['regular'] = pw.Font.ttf(regularBytes.buffer.asByteData());
      fonts['bold'] = pw.Font.ttf(boldBytes.buffer.asByteData());
    } catch (e) {
      // Fallback to built-in fonts if offline
      fonts['regular'] = pw.Font.helvetica();
      fonts['bold'] = pw.Font.helveticaBold();
    }
    return fonts;
  }

  /// Export items as PDF file and share it.
  static Future<String?> exportToPDF({
    required List<Item> items,
    required String langCode,
    required String Function(dynamic) typeLabel,
    required String Function(dynamic) statusLabel,
    required String Function(int) daysLeftLabel,
    required String idHeader,
    required String nameHeader,
    required String categoryHeader,
    required String expiryHeader,
    required String qtyHeader,
    required String statusHeader,
    required String daysLeftHeader,
    required String appName,
    required String tagline,
    required String reportTitle,
    required String totalItemsLabel,
  }) async {
    try {
      // 1. Load Fonts (for Arabic rendering)
      final fonts = await _loadFonts();
      final baseFont = fonts['regular']!;
      final boldFont = fonts['bold']!;

      final pdf = pw.Document();
      final isAr = langCode == 'ar';
      final textDirection = isAr ? pw.TextDirection.rtl : pw.TextDirection.ltr;

      // Color scheme (Expiro colors)
      final primaryColor = PdfColor.fromInt(0xFF462265); // Dark Purple
      final accentColor = PdfColor.fromInt(0xFF3ECFCF);  // Teal
      final freshColor = PdfColor.fromInt(0xFF43A047);   // Green
      final soonColor = PdfColor.fromInt(0xFFFF7043);    // Orange
      final expiredColor = PdfColor.fromInt(0xFFE53935); // Red

      // Light backgrounds for status badges
      final freshBgColor = PdfColor.fromInt(0xFFE8F5E9);
      final soonBgColor = PdfColor.fromInt(0xFFFFF3E0);
      final expiredBgColor = PdfColor.fromInt(0xFFFFEBEE);

      final theme = pw.ThemeData.withFont(
        base: baseFont,
        bold: boldFont,
      );

      pdf.addPage(
        pw.MultiPage(
          theme: theme,
          textDirection: textDirection,
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (context) {
            return [
              // ── Header Section ─────────────────────────────────────────────
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: isAr ? pw.CrossAxisAlignment.end : pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        appName,
                        style: pw.TextStyle(
                          font: boldFont,
                          fontSize: 28,
                          color: primaryColor,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        tagline,
                        style: pw.TextStyle(
                          font: baseFont,
                          fontSize: 12,
                          color: PdfColors.grey600,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: isAr ? pw.CrossAxisAlignment.start : pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        reportTitle,
                        style: pw.TextStyle(
                          font: boldFont,
                          fontSize: 16,
                          color: accentColor,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                        style: const pw.TextStyle(
                          fontSize: 11,
                          color: PdfColors.grey500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              pw.SizedBox(height: 12),
              pw.Divider(thickness: 1.5, color: accentColor),
              pw.SizedBox(height: 12),

              // Summary Stat Cards
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    '$totalItemsLabel: ${items.length}',
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 14,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 18),

              // ── Items Table ────────────────────────────────────────────────
              pw.Table(
                columnWidths: isAr
                    ? {
                        0: const pw.FixedColumnWidth(40), // ID
                        1: const pw.FlexColumnWidth(3),   // Name
                        2: const pw.FlexColumnWidth(2),   // Category
                        3: const pw.FixedColumnWidth(40), // Qty
                        4: const pw.FlexColumnWidth(2.2), // Expiry
                        5: const pw.FlexColumnWidth(2),   // Days Left
                        6: const pw.FlexColumnWidth(2),   // Status
                      }
                    : {
                        0: const pw.FixedColumnWidth(30), // ID
                        1: const pw.FlexColumnWidth(3.2), // Name
                        2: const pw.FlexColumnWidth(2),   // Category
                        3: const pw.FixedColumnWidth(35), // Qty
                        4: const pw.FlexColumnWidth(2.2), // Expiry
                        5: const pw.FlexColumnWidth(2),   // Days Left
                        6: const pw.FlexColumnWidth(2),   // Status
                      },
                border: const pw.TableBorder(
                  bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.8),
                  horizontalInside: pw.BorderSide(color: PdfColors.grey200, width: 0.5),
                ),
                children: [
                  // Table Header Row
                  pw.TableRow(
                    decoration: pw.BoxDecoration(
                      color: primaryColor,
                      borderRadius: const pw.BorderRadius.vertical(
                        top: pw.Radius.circular(6),
                      ),
                    ),
                    children: [
                      _buildHeaderCell(idHeader, boldFont, isAr),
                      _buildHeaderCell(nameHeader, boldFont, isAr),
                      _buildHeaderCell(categoryHeader, boldFont, isAr),
                      _buildHeaderCell(qtyHeader, boldFont, isAr),
                      _buildHeaderCell(expiryHeader, boldFont, isAr),
                      _buildHeaderCell(daysLeftHeader, boldFont, isAr),
                      _buildHeaderCell(statusHeader, boldFont, isAr),
                    ],
                  ),
                  
                  // Data Rows
                  ...List.generate(items.length, (index) {
                    final item = items[index];
                    final isEven = index % 2 == 0;
                    final formattedDate =
                        '${item.expiryDate.month.toString().padLeft(2, '0')}/${item.expiryDate.day.toString().padLeft(2, '0')}/${item.expiryDate.year}';
                    
                    // Expiration color
                    PdfColor statusColor = freshColor;
                    PdfColor statusBgColor = freshBgColor;
                    if (item.status == ItemStatus.expired) {
                      statusColor = expiredColor;
                      statusBgColor = expiredBgColor;
                    } else if (item.status == ItemStatus.soon) {
                      statusColor = soonColor;
                      statusBgColor = soonBgColor;
                    }

                    return pw.TableRow(
                      decoration: pw.BoxDecoration(
                        color: isEven ? PdfColor.fromInt(0xFFF9F7FC) : PdfColors.white,
                      ),
                      children: [
                        // ID
                        _buildDataCell('${index + 1}', baseFont, isAr),
                        // Name
                        _buildDataCell(item.name, baseFont, isAr, isBold: true, textColor: primaryColor),
                        // Category
                        _buildDataCell(typeLabel(item.type), baseFont, isAr),
                        // Qty
                        _buildDataCell('${item.quantity}', baseFont, isAr),
                        // Expiry Date
                        _buildDataCell(formattedDate, baseFont, isAr),
                        // Days Left
                        _buildDataCell(
                          item.daysLeft < 0 ? '-' : daysLeftLabel(item.daysLeft),
                          baseFont,
                          isAr,
                        ),
                        // Status Badge
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                          child: pw.Container(
                            alignment: pw.Alignment.center,
                            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: pw.BoxDecoration(
                              color: statusBgColor,
                              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                            ),
                            child: pw.Text(
                              statusLabel(item.status),
                              style: pw.TextStyle(
                                font: boldFont,
                                fontSize: 9,
                                color: statusColor,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
              
              pw.SizedBox(height: 24),
              // Footer signature
              pw.Align(
                alignment: pw.Alignment.center,
                child: pw.Text(
                  isAr ? 'صُنع بكل حب بواسطة إكسبايرو' : 'Made with love by Expiro',
                  style: pw.TextStyle(
                    font: baseFont,
                    fontSize: 10,
                    color: PdfColors.grey500,
                    fontStyle: pw.FontStyle.italic,
                  ),
                ),
              ),
            ];
          },
          footer: (context) {
            return pw.Container(
              alignment: pw.Alignment.centerRight,
              margin: const pw.EdgeInsets.only(top: 20),
              child: pw.Text(
                '${context.pageNumber} / ${context.pagesCount}',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey500,
                ),
              ),
            );
          },
        ),
      );

      // Save PDF to Temporary file
      final directory = await getTemporaryDirectory();
      final filename =
          'expiro_export_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${directory.path}/$filename');
      await file.writeAsBytes(await pdf.save());

      // Share
      await Share.shareXFiles(
        [XFile(file.path)],
        text: isAr ? 'تصدير قائمة منتجات إكسبايرو كـ PDF' : 'Expiro Items Export PDF',
      );

      return null;
    } catch (e, stack) {
      print('PDF Export Error: $e\n$stack');
      return e.toString();
    }
  }

  static pw.Widget _buildHeaderCell(String text, pw.Font font, bool isAr) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: pw.Text(
        text,
        textAlign: isAr ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          font: font,
          fontSize: 10,
          color: PdfColors.white,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  static pw.Widget _buildDataCell(
    String text,
    pw.Font font,
    bool isAr, {
    bool isBold = false,
    PdfColor textColor = PdfColors.black,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: pw.Text(
        text,
        textAlign: isAr ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          font: font,
          fontSize: 10,
          color: textColor,
          fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}

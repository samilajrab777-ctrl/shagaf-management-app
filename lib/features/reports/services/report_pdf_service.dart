import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_multilingual/pdf_multilingual.dart';

import '../../../models/report.dart';
import '../../../models/report_item.dart';

class ReportPdfService {
  ReportPdfService._();

  static const green = PdfColor.fromInt(0xFF12613F);
  static const pale = PdfColor.fromInt(0xFFEAF4E2);

  static String money(int value) {
    final s = value.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }

  static MlText txt(
    String value,
    MultilingualFont font, {
    double size = 10,
    PdfColor color = PdfColors.black,
    bool bold = false,
    pw.TextAlign align = pw.TextAlign.right,
  }) =>
      MlText(
        value,
        style: pw.TextStyle(
          font: font,
          fontSize: size,
          color: color,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
        textDirection: pw.TextDirection.rtl,
        textAlign: align,
      );

  static pw.Widget compactCell(
    String value,
    MultilingualFont font, {
    bool header = false,
    bool bold = false,
    PdfColor? background,
    pw.TextAlign align = pw.TextAlign.center,
  }) =>
      pw.Container(
        alignment: pw.Alignment.center,
        padding: const pw.EdgeInsets.symmetric(horizontal: 2.5, vertical: 2),
        color: header ? green : (background ?? PdfColors.white),
        child: txt(
          value,
          font,
          size: header ? 7.2 : 6.5,
          color: header ? PdfColors.white : PdfColors.black,
          bold: header || bold,
          align: align,
        ),
      );

  static pw.Widget workersTable(
    List<ReportItem> items,
    int startIndex,
    MultilingualFont font,
  ) {
    final rows = <pw.TableRow>[
      pw.TableRow(
        repeat: true,
        children: [
          compactCell('إجمالي الأجرة', font, header: true),
          compactCell('الأجرة اليومية', font, header: true),
          compactCell('الأيام', font, header: true),
          compactCell('اسم العامل / المعلم', font, header: true),
          compactCell('الرقم', font, header: true),
        ],
      ),
    ];

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final rowColor = (startIndex + i).isEven ? PdfColors.white : pale;
      rows.add(
        pw.TableRow(
          children: [
            compactCell(
              money(item.totalAmount),
              font,
              bold: true,
              background: rowColor,
            ),
            compactCell(money(item.dailyWage), font, background: rowColor),
            compactCell(item.daysCount.toString(), font, background: rowColor),
            compactCell(
              startIndex + i == 0
                  ? 'المعلم: ${item.workerName}'
                  : item.workerName,
              font,
              background: rowColor,
              align: pw.TextAlign.right,
            ),
            compactCell(item.rowNumber.toString(), font, background: rowColor),
          ],
        ),
      );
    }

    return pw.Table(
      border: pw.TableBorder.all(color: green, width: 0.45),
      columnWidths: {
        0: const pw.FlexColumnWidth(1.15),
        1: const pw.FlexColumnWidth(1.15),
        2: const pw.FlexColumnWidth(0.65),
        3: const pw.FlexColumnWidth(2.4),
        4: const pw.FlexColumnWidth(0.5),
      },
      children: rows,
    );
  }

  static Future<Uint8List> build(
    Report report,
    List<ReportItem> items,
  ) async {
    final data = await rootBundle.load(
      'packages/popular_fonts_icons/lib/fonts/noto_sans_arabic/NotoSansArabic-Variable.ttf',
    );
    final font = MultilingualFont(data);
    final doc = pw.Document(
      theme: MultilingualTheme.withFonts(base: font, bold: font),
    );

    final d = report.reportDate.toLocal();
    final date =
        '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';

    final splitIndex = (items.length / 2).ceil();
    final leftItems = items.take(splitIndex).toList();
    final rightItems = items.skip(splitIndex).toList();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a3.landscape,
        margin: const pw.EdgeInsets.fromLTRB(22, 16, 22, 16),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: green, width: 1),
                borderRadius: pw.BorderRadius.circular(7),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Expanded(
                    flex: 4,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        txt(report.manager1Name, font,
                            size: 8, color: green, bold: true),
                        txt(report.manager1Phone, font,
                            size: 7, color: green),
                        pw.SizedBox(height: 3),
                        txt(report.manager2Name, font,
                            size: 8, color: green, bold: true),
                        txt(report.manager2Phone, font,
                            size: 7, color: green),
                      ],
                    ),
                  ),
                  pw.Container(width: 1, height: 42, color: green),
                  pw.SizedBox(width: 14),
                  pw.Expanded(
                    flex: 8,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        txt(report.teamName, font,
                            size: 20, color: green, bold: true),
                        txt(report.activityDescription, font,
                            size: 8, color: green, bold: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    color: pale,
                    child: txt('التاريخ: $date', font,
                        size: 8, bold: true),
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    color: pale,
                    child: txt(
                      'رقم الكشف: ${report.formattedReportNumber}',
                      font,
                      size: 8,
                      color: green,
                      bold: true,
                    ),
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  flex: 2,
                  child: pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    color: pale,
                    child: txt(
                      'المطلوب من الأخ: ${report.requestedFrom}',
                      font,
                      size: 8,
                      bold: true,
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Expanded(
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: workersTable(leftItems, 0, font),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: workersTable(rightItems, splitIndex, font),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 7),
            pw.Row(
              children: [
                pw.Expanded(
                  child: compactSummary(
                    'مجموع أجور العمال والمعلم',
                    money(report.workersTotal),
                    font,
                  ),
                ),
                if (report.teacherFee > 0) ...[
                  pw.SizedBox(width: 6),
                  pw.Expanded(
                    child: compactSummary(
                      'أجرة المعلم السابقة',
                      money(report.teacherFee),
                      font,
                    ),
                  ),
                ],
                pw.SizedBox(width: 6),
                pw.Expanded(
                  child: compactSummary(
                    'المجموع الكلي',
                    money(report.grandTotal),
                    font,
                    strong: true,
                  ),
                ),
              ],
            ),
            if (report.notes.trim().isNotEmpty) ...[
              pw.SizedBox(height: 5),
              txt('ملاحظات: ${report.notes}', font, size: 7),
            ],
            pw.SizedBox(height: 5),
            pw.Row(
              children: [
                pw.Expanded(child: compactSignature('توقيع المستلم', font)),
                pw.SizedBox(width: 10),
                pw.Expanded(child: compactSignature('توقيع المسؤول', font)),
                pw.SizedBox(width: 10),
                pw.Expanded(
                  child: pw.Center(
                    child: txt(
                      'فرقة الشعف .. معاً لعمل أفضل',
                      font,
                      size: 9,
                      color: green,
                      bold: true,
                      align: pw.TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return doc.save();
  }

  static pw.Widget compactSummary(
    String label,
    String value,
    MultilingualFont font, {
    bool strong = false,
  }) =>
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        decoration: pw.BoxDecoration(
          color: strong ? pale : PdfColors.white,
          border: pw.Border.all(color: green, width: 0.6),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            txt(value, font,
                size: strong ? 9 : 7.5,
                color: strong ? green : PdfColors.black,
                bold: true),
            txt(label, font,
                size: strong ? 8 : 6.8,
                color: strong ? green : PdfColors.black,
                bold: true),
          ],
        ),
      );

  static pw.Widget compactSignature(String label, MultilingualFont font) =>
      pw.Container(
        height: 25,
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: green, width: 0.6),
          borderRadius: pw.BorderRadius.circular(4),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Container(width: 65, height: 0.6, color: PdfColors.grey600),
            txt(label, font, size: 7, bold: true),
          ],
        ),
      );
  }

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

  static MlText txt(String value, MultilingualFont font,
      {double size = 10, PdfColor color = PdfColors.black, bool bold = false,
      pw.TextAlign align = pw.TextAlign.right}) =>
    MlText(value, style: pw.TextStyle(font: font, fontSize: size, color: color,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal),
      textDirection: pw.TextDirection.rtl, textAlign: align);

  static pw.Widget cell(String value, MultilingualFont font,
      {bool header = false, bool bold = false, PdfColor? background,
      pw.TextAlign align = pw.TextAlign.center}) =>
    pw.Container(alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 8),
      color: header ? green : (background ?? PdfColors.white),
      child: txt(value, font,
        color: header ? PdfColors.white : PdfColors.black,
        bold: header || bold, align: align));

  static Future<Uint8List> build(Report report, List<ReportItem> items) async {
    final data = await rootBundle.load(
      'packages/popular_fonts_icons/lib/fonts/noto_sans_arabic/NotoSansArabic-Variable.ttf');
    final font = MultilingualFont(data);
    final doc = pw.Document(theme: MultilingualTheme.withFonts(base: font, bold: font));
    final d = report.reportDate.toLocal();
    final date = '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';

    final workerRows = items.asMap().entries.map((entry) {
      final item = entry.value;
      final rowColor = entry.key.isEven ? PdfColors.white : pale;
      return pw.TableRow(children: [
        cell(money(item.totalAmount), font, bold: true, background: rowColor),
        cell(money(item.dailyWage), font, background: rowColor),
        cell(item.daysCount.toString(), font, background: rowColor),
        cell(item.workerName, font, background: rowColor, align: pw.TextAlign.right),
        cell(item.rowNumber.toString(), font, background: rowColor),
      ]);
    }).toList();

    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(28, 24, 28, 24),
      textDirection: pw.TextDirection.rtl,
      header: (ctx) => pw.Column(children: [
        pw.Container(
          padding: const pw.EdgeInsets.fromLTRB(10, 8, 10, 10),
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            border: pw.Border.all(color: green, width: 1.2),
            borderRadius: pw.BorderRadius.circular(10),
          ),
          child: pw.Row(
            textDirection: pw.TextDirection.ltr,
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Expanded(
                flex: 5,
                child: pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: pw.BoxDecoration(
                    color: pale,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                    children: [
                      txt(report.manager1Name, font, size: 10, color: green, bold: true),
                      pw.SizedBox(height: 2),
                      txt(report.manager1Phone, font, size: 10, color: green, bold: true),
                      pw.Container(height: 0.6, color: PdfColors.grey400,
                        margin: const pw.EdgeInsets.symmetric(vertical: 4)),
                      txt(report.manager2Name, font, size: 10, color: green, bold: true),
                      pw.SizedBox(height: 2),
                      txt(report.manager2Phone, font, size: 10, color: green, bold: true),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Container(width: 1.5, height: 70, color: green),
              pw.SizedBox(width: 12),
              pw.Expanded(
                flex: 7,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    txt(report.teamName, font, size: 27, color: green, bold: true),
                    pw.SizedBox(height: 4),
                    txt(report.activityDescription, font, size: 10, color: green, bold: true),
                    pw.SizedBox(height: 8),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.end,
                      children: [
                        pw.Container(width: 22, height: 3, color: green),
                        pw.SizedBox(width: 4),
                        pw.Container(width: 12, height: 3, color: PdfColor.fromInt(0xFF8DBB70)),
                        pw.SizedBox(width: 4),
                        pw.Container(width: 7, height: 3, color: pale),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 9),
        pw.Container(
          height: 5,
          decoration: pw.BoxDecoration(
            color: green,
            borderRadius: pw.BorderRadius.circular(3),
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          textDirection: pw.TextDirection.rtl,
          children: [
            pw.Expanded(
              child: pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                decoration: pw.BoxDecoration(
                  color: pale,
                  border: pw.Border.all(color: green, width: 1),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: txt('التاريخ: $date', font, size: 12, bold: true),
              ),
            ),
            pw.SizedBox(width: 9),
            pw.Expanded(
              child: pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                decoration: pw.BoxDecoration(
                  color: pale,
                  border: pw.Border.all(color: green, width: 1),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: txt('رقم الكشف: ${report.formattedReportNumber}', font,
                  size: 13, color: green, bold: true),
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: green, width: 1),
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: txt('المطلوب من الأخ: ${report.requestedFrom}', font,
            size: 12, bold: true),
        ),
        pw.SizedBox(height: 13),
      ]),
      build: (ctx) => [
        pw.Table(border: pw.TableBorder.all(color: green, width: 0.65),
          columnWidths: {
            0: const pw.FlexColumnWidth(1.2), 1: const pw.FlexColumnWidth(1.2),
            2: const pw.FlexColumnWidth(0.8), 3: const pw.FlexColumnWidth(2.2),
            4: const pw.FlexColumnWidth(0.5),
          },
          children: [
            pw.TableRow(children: [
              cell('إجمالي الأجرة', font, header: true),
              cell('الأجرة اليومية', font, header: true),
              cell('عدد الأيام', font, header: true),
              cell('اسم العامل', font, header: true),
              cell('الرقم', font, header: true),
            ]),
            ...workerRows,
          ]),
        pw.SizedBox(height: 12),
        pw.Table(border: pw.TableBorder.all(color: green),
          columnWidths: {0: const pw.FlexColumnWidth(1.2), 1: const pw.FlexColumnWidth(1)},
          children: [
            summary('مجموع أجور العمال', money(report.workersTotal), font, true),
            summary('أجرة المعلم', money(report.teacherFee), font, false),
            summary('المجموع الكلي', money(report.grandTotal), font, true, true),
          ]),
        pw.SizedBox(height: 20),
        pw.Row(children: [
          pw.Expanded(child: signature('توقيع المستلم', font)),
          pw.SizedBox(width: 10),
          pw.Expanded(child: signature('توقيع المسؤول', font)),
        ]),
        if (report.notes.trim().isNotEmpty) ...[
          pw.SizedBox(height: 10),
          txt('ملاحظات: ${report.notes}', font),
        ],
        pw.SizedBox(height: 18),
        pw.Center(child: txt('فرقة الشغف .. معاً لعمل أفضل', font,
          size: 14, color: green, bold: true)),
        pw.SizedBox(height: 5),
        pw.Container(height: 3, color: green),
        pw.SizedBox(height: 6),
        pw.Center(child: txt('فرقة الشغف | معاً لعمل أفضل',
          font, size: 9, color: green, bold: true)),
      ],
      footer: (ctx) => pw.Center(child: txt(
        'صفحة ${ctx.pageNumber} من ${ctx.pagesCount}',
        font, size: 8, color: PdfColors.grey700, align: pw.TextAlign.center)),
    ));
    return doc.save();
  }

  static pw.TableRow summary(String label, String value, MultilingualFont font,
      bool highlighted, [bool strong = false]) {
    final bg = highlighted ? pale : PdfColors.white;
    return pw.TableRow(children: [
      pw.Container(color: bg, padding: const pw.EdgeInsets.all(9),
        child: txt(value, font, size: strong ? 17 : 12, color: strong ? green : PdfColors.black,
          bold: true, align: pw.TextAlign.center)),
      pw.Container(color: bg, padding: const pw.EdgeInsets.all(9),
        child: txt(label, font, size: strong ? 14 : 11, color: strong ? green : PdfColors.black,
          bold: true)),
    ]);
  }

  static pw.Widget signature(String label, MultilingualFont font) =>
    pw.Container(height: 62, padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: green),
        borderRadius: pw.BorderRadius.circular(7)),
      child: pw.Column(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          txt(label, font, size: 12, bold: true, align: pw.TextAlign.center),
          pw.Container(height: 1, width: double.infinity, color: PdfColors.grey600),
        ]));
}

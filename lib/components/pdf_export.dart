import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> exportWeddingPdf({
  required int guests,
  required int seats,
  required List<List<String>> guestsByTable,
}) async {
  final pdf = pw.Document();

  final font = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Alexandria/Alexandria-SemiBold.ttf'),
  );

  final titleFont = pw.Font.ttf(
    await rootBundle.load('assets/fonts/ElMessiri/ElMessiri-Medium.ttf'),
  );

  final navy = PdfColor.fromInt(0xFF0D202B);
  final teal = PdfColor.fromInt(0xFF123B45);
  final gold = PdfColor.fromInt(0xFFD8B982);
  final turquoise = PdfColor.fromInt(0xFF27B7B2);
  final light = PdfColor.fromInt(0xFFEDF5F5);

  int totalSeated = 0;

  for (final table in guestsByTable) {
    totalSeated += table.length;
  }

  final remaining = guests - totalSeated;

  pw.Widget stat(String label, String value) {
    return pw.Expanded(
      child: pw.Container(
        margin: const pw.EdgeInsets.all(4),
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          color: light,
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          children: [
            pw.Text(
              value,
              style: pw.TextStyle(font: font, fontSize: 20, color: teal),
            ),
            pw.SizedBox(height: 5),
            pw.Text(
              label,
              textDirection: pw.TextDirection.rtl,
              style: pw.TextStyle(font: font, fontSize: 10, color: navy),
            ),
          ],
        ),
      ),
    );
  }

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(35),
      maxPages: 1000,

      theme: pw.ThemeData.withFont(base: font),

      footer: (context) {
        return pw.Column(
          children: [
            pw.Divider(color: gold),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  '${context.pageNumber} / ${context.pagesCount}',
                  style: pw.TextStyle(fontSize: 10, color: teal),
                ),
                pw.Text(
                  'عرس بلا زعل',
                  textDirection: pw.TextDirection.rtl,
                  style: pw.TextStyle(fontSize: 10, color: teal),
                ),
              ],
            ),
          ],
        );
      },

      build: (context) {
        return [
          pw.Center(
            child: pw.Text(
              'عرس بلا زعل',
              textDirection: pw.TextDirection.rtl,
              style: pw.TextStyle(font: titleFont, fontSize: 34, color: navy),
            ),
          ),

          pw.Center(
            child: pw.Text(
              'مخطّط توزيع المعازيم',
              textDirection: pw.TextDirection.rtl,
              style: pw.TextStyle(fontSize: 16, color: teal),
            ),
          ),

          pw.Divider(color: gold, thickness: 2),

          pw.SizedBox(height: 15),

          pw.Row(
            children: [
              stat('بعدن ناطرين', '$remaining'),
              stat('تم توزيعهم', '$totalSeated'),
              stat('كل المعازيم', '$guests'),
            ],
          ),

          pw.Row(
            children: [
              stat(
                'نسبة التوزيع',
                '${guests > 0 ? (totalSeated / guests * 100).round() : 0}%',
              ),
              stat('كراسي بكل طاولة', '$seats'),
              stat('عدد الطاولات', '${guestsByTable.length}'),
            ],
          ),

          pw.SizedBox(height: 25),

          for (int i = 0; i < guestsByTable.length; i++) ...[
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              color: teal,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    '${guestsByTable[i].length}/$seats',
                    style: pw.TextStyle(color: gold, fontSize: 13),
                  ),

                  pw.Text(
                    'طاولة رقم ${i + 1}',
                    textDirection: pw.TextDirection.rtl,
                    style: pw.TextStyle(color: PdfColors.white, fontSize: 14),
                  ),
                ],
              ),
            ),

            if (guestsByTable[i].isEmpty)
              pw.Padding(
                padding: const pw.EdgeInsets.all(10),
                child: pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text(
                    'ما في معازيم عهالطاولة',
                    textDirection: pw.TextDirection.rtl,
                  ),
                ),
              ),

            for (int j = 0; j < guestsByTable[i].length; j++)
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: PdfColors.grey300),
                  ),
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        guestsByTable[i][j],
                        textAlign: pw.TextAlign.right,
                        textDirection:
                            RegExp(
                              r'[\u0600-\u06FF]',
                            ).hasMatch(guestsByTable[i][j])
                            ? pw.TextDirection.rtl
                            : pw.TextDirection.ltr,
                        style: pw.TextStyle(color: navy, fontSize: 12),
                      ),
                    ),

                    pw.SizedBox(width: 15),

                    pw.Text('${j + 1}.', style: pw.TextStyle(color: turquoise)),
                  ],
                ),
              ),

            pw.SizedBox(height: 15),
          ],
        ];
      },
    ),
  );

  await Printing.sharePdf(
    bytes: await pdf.save(),
    filename: 'wedding-seating-arrangement.pdf',
  );
}

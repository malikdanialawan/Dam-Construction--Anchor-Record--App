import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../company/models/company.dart';
import '../../anchor/models/anchor.dart';

class PdfService {
  static Future<String> generateAndSaveReport({
    required Company company,
    required List<Anchor> anchors,
    required String location,
    required String bitDia,
    required String elevation,
    required String remarks,
    required bool imprintSubContractor,
    required bool imprintVerifier,
    required bool imprintApprover,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final userName = prefs.getString('userName') ?? '';
    final userCraft = prefs.getString('userCraft') ?? '';
    final signaturePath = prefs.getString('signaturePath');

    final pdf = pw.Document();

    // Calculate Totals
    int totalHoles = anchors.length;
    double totalMeters = 0.0;
    for (var anchor in anchors) {
      // Extract numbers from strings like "45m"
      String cleanDepth = anchor.depth.replaceAll(RegExp(r'[^0-9.]'), '');
      if (cleanDepth.isNotEmpty) {
        totalMeters += double.parse(cleanDepth);
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            _buildHeader(company, location, bitDia, elevation),
            pw.SizedBox(height: 10),
            _buildTable(anchors),
            pw.SizedBox(height: 10),
            _buildSummary(totalHoles, totalMeters, remarks, bitDia),
            pw.SizedBox(height: 20),
            _buildSignatureBlock(
              companyName: company.name,
              userName: userName,
              userCraft: userCraft,
              signaturePath: signaturePath,
              imprintSubContractor: imprintSubContractor,
              imprintVerifier: imprintVerifier,
              imprintApprover: imprintApprover,
            ),
          ];
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final cleanName = company.name.replaceAll(' ', '_');
    final file = File('${output.path}/${cleanName}_Drilling_Record.pdf');
    await file.writeAsBytes(await pdf.save());

    return file.path;
  }

  // --- 1. HEADER (Matches top of paper) ---
  static pw.Widget _buildHeader(
      Company company, String location, String bitDia, String elevation) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Left Side
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Drilling Record',
                style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    decoration: pw.TextDecoration.underline)),
            pw.SizedBox(height: 4),
            pw.Text('Drilling for: Tension Ground Anchors',
                style: const pw.TextStyle(fontSize: 10)),
            pw.Text('Location: $location',
                style: const pw.TextStyle(fontSize: 10)),
            pw.Row(children: [
              pw.Text('Drilling Bit Dia ',
                  style: const pw.TextStyle(fontSize: 10)),
              pw.Text(bitDia,
                  style: pw.TextStyle(
                      fontSize: 10, decoration: pw.TextDecoration.underline)),
              pw.Text(' mm  Elevation ',
                  style: const pw.TextStyle(fontSize: 10)),
              pw.Text(elevation,
                  style: pw.TextStyle(
                      fontSize: 10, decoration: pw.TextDecoration.underline)),
              pw.Text(' meter  Date _________',
                  style: const pw.TextStyle(fontSize: 10)),
            ]),
          ],
        ),
        // Right Side
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('Descon Engineering Pvt. LTD',
                style:
                    pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            pw.Text('${company.name.toUpperCase()} DRILLING COMPANY',
                style: const pw.TextStyle(fontSize: 10)),
            pw.Text('Data Approval Running Bill',
                style: const pw.TextStyle(fontSize: 10)),
          ],
        ),
      ],
    );
  }

  // --- 2. TABLE (Exact columns) ---
  static pw.Widget _buildTable(List<Anchor> anchors) {
    final headers = [
      'Sr#',
      'Hole No',
      'RD',
      'Hole\nDepth (m)',
      'Drilling\nDate',
      'Description'
    ];
    final data = anchors.asMap().entries.map((entry) {
      int idx = entry.key + 1;
      Anchor anchor = entry.value;
      String dateStr =
          '${anchor.date.day}/${anchor.date.month}/${anchor.date.year.toString().substring(2)}';
      return [
        idx.toString(),
        anchor.holeNo,
        anchor.rd,
        anchor.depth,
        dateStr,
        anchor.description,
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      border: pw.TableBorder.all(color: PdfColors.black, width: 0.5),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellAlignments: {
        0: pw.Alignment.center,
        1: pw.Alignment.center,
        2: pw.Alignment.center,
        3: pw.Alignment.center,
        4: pw.Alignment.center,
        5: pw.Alignment.centerLeft,
      },
      columnWidths: {
        0: const pw.FlexColumnWidth(1),
        1: const pw.FlexColumnWidth(2),
        2: const pw.FlexColumnWidth(2),
        3: const pw.FlexColumnWidth(2),
        4: const pw.FlexColumnWidth(2),
        5: const pw.FlexColumnWidth(5),
      },
    );
  }

  // --- 3. SUMMARY & TOTALS ---
  static pw.Widget _buildSummary(
      int totalHoles, double totalMeters, String remarks, String bitDia) {
    return pw
        .Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('Hole Verified  $totalHoles  No\'s',
              style: const pw.TextStyle(fontSize: 10)),
          pw.Text('Previous Approved  0  No\'s',
              style: const pw.TextStyle(fontSize: 10)),
          pw.Text('Total Approved  $totalHoles  No\'s',
              style: const pw.TextStyle(fontSize: 10)),
        ]),
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('Total Drilling  $totalMeters  meter',
              style: const pw.TextStyle(fontSize: 10)),
          pw.Text('Current Approved  $totalHoles  No\'s   $totalMeters meter',
              style: const pw.TextStyle(fontSize: 10)),
        ]),
      ]),
      pw.SizedBox(height: 10),
      pw.Text('Remarks: $remarks (Bit Dia ${bitDia}mm)',
          style: const pw.TextStyle(
              fontSize: 10, decoration: pw.TextDecoration.underline)),
    ]);
  }

  // --- 4. SIGNATURE GRID ---
  static pw.Widget _buildSignatureBlock({
    required String companyName,
    required String userName,
    required String userCraft,
    required String? signaturePath,
    required bool imprintSubContractor,
    required bool imprintVerifier,
    required bool imprintApprover,
  }) {
    pw.ImageProvider? signImage;
    if (signaturePath != null && File(signaturePath).existsSync()) {
      signImage = pw.MemoryImage(File(signaturePath).readAsBytesSync());
    }

    final headers = [
      'Submitted By\n(${companyName.toUpperCase()})',
      'Verified By\n(DESCON Engineering)',
      'Approved By\n(DESCON Engineering)'
    ];

    final row1Name = [
      'Name',
      imprintSubContractor ? userName : '',
      imprintVerifier ? 'Aijaz Ahmad' : '',
      ''
    ];
    final row2Craft = [
      'Craft',
      imprintSubContractor ? userCraft : '',
      imprintVerifier ? 'Verifier' : '',
      ''
    ];
    final row3Sign = ['Sign', '', '', '']; // Handled custom below

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: [
        [
          imprintSubContractor ? userName : '',
          imprintVerifier ? 'Aijaz Ahmad' : '',
          ''
        ],
        [
          imprintSubContractor ? userCraft : '',
          imprintVerifier ? 'Engineer' : '',
          ''
        ],
        ['', '', ''] // Empty row for the visual signature image
      ],
      border: pw.TableBorder.all(color: PdfColors.black, width: 0.5),
      headerStyle: const pw.TextStyle(fontSize: 9),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellAlignments: {
        0: pw.Alignment.center,
        1: pw.Alignment.center,
        2: pw.Alignment.center
      },
      cellHeight: 25,
    );
  }
}

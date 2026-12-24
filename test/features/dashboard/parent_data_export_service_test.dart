import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truelearn/features/dashboard/data/services/parent_data_export_service.dart';
import 'package:truelearn/features/dashboard/presentation/screens/parent_data_privacy_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  const service = ParentDataExportService();

  Map<String, dynamic> loadSampleExport() {
    final sampleFile = File(
      r'c:\Users\PABANI\Downloads\truelern_parent_data_2026-12-24T02-55-09.193900Z.json',
    );
    if (sampleFile.existsSync()) {
      return jsonDecode(sampleFile.readAsStringSync()) as Map<String, dynamic>;
    }
    return {
      'exportVersion': '1.0',
      'generatedAt': '2026-12-24T02:55:09.172041Z',
      'scope': 'authenticated parent and linked students',
      'parent': {
        'data': {
          'user': {'firstName': 'Robin', 'lastName': 'Hood', 'email': 'parent@truelern.com'},
          'parent': {
            'parentId': 'PAR-1001',
            'firstName': 'Robin',
            'lastName': 'Hood',
            'email': 'parent@truelern.com',
            'phone': '+1-582482346',
            'status': 'active',
          },
        },
      },
      'children': [
        {
          'studentId': 's1',
          'profile': {'studentCode': 'STD-1001', 'name': 'Alex Mercer', 'age': 10},
          'attendance': {
            'data': {
              'summary': {'totalSessions': 2, 'presentCount': 2, 'attendancePercentage': 100},
              'records': [
                {'date': '2026-10-15T08:30:00.000Z', 'status': 'present', 'durationAttended': 3600, 'classTitle': 'Intro'},
              ],
            },
          },
          'assignments': {
            'data': [
              {
                'title': 'test3',
                'description': '<p><strong><em>hello,testing</em></strong></p>',
                'type': 'homework',
                'totalMarks': 100,
                'dueDate': '2026-10-24T00:00:00.000Z',
                'submission': {
                  'submissionNumber': 'SUB-00009',
                  'submittedAt': '2026-10-05T11:02:25.138Z',
                  'status': 'accepted',
                  'files': ['data:application/vnd.openxmlformats-officedocument.wordprocessingml.document;base64,AAAA'],
                },
              },
            ],
          },
          'certificates': {
            'data': [
              {'certificateNumber': 'CRT-000002', 'issueDate': '2026-12-23T05:54:39.255Z', 'status': 'issued'},
            ],
          },
          'finance': {
            'data': {
              'overview': {'totalInvoiced': 113500, 'totalPaid': 113500, 'totalDue': 0, 'currency': 'CAD'},
              'invoices': [
                {'invoiceNumber': 'INV-000001', 'courseName': 'Academic Program', 'issueDate': '2026-08-20T13:29:03.995Z', 'totalAmount': 113500, 'status': 'paid', 'currency': 'CAD'},
              ],
            },
          },
        },
      ],
      'demos': {'data': []},
      'notifications': {
        'data': [
          {'title': 'Welcome', 'content': 'Welcome to TrueLern', 'createdAt': '2026-08-21T05:39:41.388Z'},
        ],
      },
    };
  }

  test('buildSummaryPdf outputs valid formatted PDF without HTML or base64 blobs', () {
    final export = loadSampleExport();
    final pdfBytes = service.buildSummaryPdf(export);
    final pdfText = latin1.decode(pdfBytes);

    expect(pdfText.startsWith('%PDF-1.4'), isTrue);
    expect(pdfText.trimRight().endsWith('%%EOF'), isTrue);
    expect(pdfText, contains('xref'));
    expect(pdfText, contains('startxref'));
    expect(pdfText, contains('Account Data Summary'));
    expect(pdfText, contains('Robin Hood'));
    expect(pdfText, contains('Alex Mercer'));
    expect(pdfText, contains('hello,testing'));
    expect(pdfText, contains('CAD 1,135.00'));
    expect(pdfText, contains('CRT-000002'));
    expect(pdfText, isNot(contains('<p>')));
    expect(pdfText, isNot(contains('<strong>')));
    expect(pdfText, isNot(contains(';base64,')));

    // Write preview artifacts outside OneDrive for manual/ZipFile verification.
    final outDir = Directory(r'C:\Users\PABANI\AppData\Local\Temp\truelern_export_preview');
    outDir.createSync(recursive: true);
    File('${outDir.path}\\summary.pdf').writeAsBytesSync(pdfBytes);
  });

  test('buildCompleteArchiveZip produces valid PKZIP archive with PDF, JSON, CSVs, and README', () {
    final export = loadSampleExport();
    final zipBytes = service.buildCompleteArchiveZip(export);

    // Local file header signature PK\x03\x04
    expect(zipBytes[0], 0x50);
    expect(zipBytes[1], 0x4B);
    expect(zipBytes[2], 0x03);
    expect(zipBytes[3], 0x04);

    final rawAscii = latin1.decode(zipBytes);
    expect(rawAscii, contains('README.txt'));
    expect(rawAscii, contains('TrueLern_Data_Summary.pdf'));
    expect(rawAscii, contains('raw_data.json'));
    expect(rawAscii, contains('csv/parent_profile.csv'));
    expect(rawAscii, contains('csv/children.csv'));
    expect(rawAscii, contains('csv/attendance.csv'));
    expect(rawAscii, contains('csv/assignments.csv'));
    expect(rawAscii, contains('csv/certificates.csv'));
    expect(rawAscii, contains('csv/invoices.csv'));
    expect(rawAscii, contains('csv/payments_and_receipts.csv'));
    expect(rawAscii, contains('csv/demo_bookings.csv'));
    expect(rawAscii, contains('csv/notifications.csv'));

    final outDir = Directory(r'C:\Users\PABANI\AppData\Local\Temp\truelern_export_preview');
    outDir.createSync(recursive: true);
    File('${outDir.path}\\complete_archive.zip').writeAsBytesSync(zipBytes);
  });

  testWidgets('Two-choice download bottom sheet renders PDF (Recommended) and ZIP options', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ParentDataPrivacyScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Request Data Download'));
    await tester.pumpAndSettle();

    expect(find.text('Readable Summary (PDF)'), findsOneWidget);
    expect(find.text('Recommended'), findsOneWidget);
    expect(find.text('Complete Data Archive (ZIP)'), findsOneWidget);
    expect(find.text('Download PDF Summary'), findsOneWidget);

    await tester.tap(find.text('Complete Data Archive (ZIP)'));
    await tester.pumpAndSettle();
    expect(find.text('Download ZIP Archive'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });
}

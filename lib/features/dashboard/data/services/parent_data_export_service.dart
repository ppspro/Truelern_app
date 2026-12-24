import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Supported user-facing export formats on the Data & Privacy screen.
enum ParentDataExportFormat {
  pdf,
  zip,
}

/// Generates human-readable PDF summaries and complete ZIP archives (PDF + JSON
/// + Excel-ready CSVs + README) directly from the authenticated parent export
/// map with zero external package dependencies.
class ParentDataExportService {
  const ParentDataExportService();

  /// Generates a styled, multi-page PDF 1.4 summary document.
  Uint8List buildSummaryPdf(Map<String, dynamic> export) {
    final doc = _SimplePdfDocument();
    final generatedAt = _formatDateTime(export['generatedAt']);
    final parentCtx = _unwrapMap(export['parent']);
    final userMap = _asMap(parentCtx['user']);
    final parentMap = _asMap(parentCtx['parent']);
    final childrenRaw = _asList(export['children']);
    final notifications = _unwrapList(export['notifications']);
    final parentDemos = _unwrapDemoList(export['demos']);

    final parentName = _fullName(
      parentMap['firstName'] ?? userMap['firstName'],
      parentMap['lastName'] ?? userMap['lastName'],
      fallback: _str(userMap['email'], fallback: 'Parent Account'),
    );
    final parentId = _str(parentMap['parentId']);
    final parentEmail = _str(parentMap['email'] ?? userMap['email']);
    final parentPhone = _str(parentMap['phone']);
    final parentStatus = _titleCase(_str(parentMap['status']));
    final parentAddress = _joinNonEmpty([
      _str(parentMap['address']),
      _str(parentMap['city']),
      _str(parentMap['state']),
      _str(parentMap['country']),
    ], ', ');

    // Gather high-level KPI totals across all linked children.
    int totalAssignments = 0;
    int totalCertificates = 0;
    int totalAttendanceSessions = 0;
    int totalInvoices = 0;
    for (final childItem in childrenRaw) {
      final child = _asMap(childItem);
      totalAssignments += _unwrapList(child['assignments']).length;
      totalCertificates += _unwrapList(child['certificates']).length;
      final attData = _unwrapMap(child['attendance']);
      final summary = _asMap(attData['summary']);
      totalAttendanceSessions +=
          _toInt(summary['totalSessions']) ?? _asList(attData['records']).length;
      final finData = _unwrapMap(child['finance']);
      totalInvoices += _asList(finData['invoices']).length;
    }

    // ── Header Banner ──
    doc.drawHeroBanner(
      brand: 'TrueLern',
      title: 'Account Data Summary',
      subtitle: 'Prepared for $parentName  |  Generated $generatedAt',
    );

    // ── KPI Summary Row ──
    doc.drawKpiRow([
      _KpiItem('Linked Children', '${childrenRaw.length}'),
      _KpiItem('Sessions Logged', '$totalAttendanceSessions'),
      _KpiItem('Assignments', '$totalAssignments'),
      _KpiItem('Certificates', '$totalCertificates'),
    ]);

    // ── Parent Profile Section ──
    doc.drawSectionHeader('Parent Account Details');
    doc.drawKeyValueRows([
      MapEntry('Full Name', parentName),
      if (parentId.isNotEmpty) MapEntry('Parent ID', parentId),
      if (parentEmail.isNotEmpty) MapEntry('Email', parentEmail),
      if (parentPhone.isNotEmpty) MapEntry('Phone / WhatsApp', parentPhone),
      if (parentAddress.isNotEmpty) MapEntry('Address', parentAddress),
      if (parentStatus.isNotEmpty) MapEntry('Account Status', parentStatus),
      MapEntry('Total Invoices', '$totalInvoices'),
      MapEntry('Notifications', '${notifications.length}'),
    ]);

    // ── Linked Children Summary Table ──
    doc.drawSectionHeader('Linked Children (${childrenRaw.length})');
    if (childrenRaw.isEmpty) {
      doc.drawMutedLine('No linked students found on this account.');
    } else {
      final rows = <List<String>>[];
      for (final childItem in childrenRaw) {
        final child = _asMap(childItem);
        final profile = _asMap(child['profile']);
        final dashboard = _unwrapMap(child['dashboard']);
        final studentInfo = _asMap(dashboard['student']);
        final name = _str(
          profile['name'] ?? studentInfo['name'],
          fallback: _fullName(profile['firstName'], profile['lastName']),
        );
        final code = _str(
          profile['studentCode'] ?? studentInfo['studentId'],
          fallback: _str(child['studentId']),
        );
        final age = profile['age'] != null ? '${profile['age']}' : '-';
        final relation = _titleCase(_str(profile['relationshipType'], fallback: '-'));
        final att = _asMap(_unwrapMap(child['attendance'])['summary']);
        final attPct = att['attendancePercentage'] != null
            ? '${att['attendancePercentage']}%'
            : '-';
        rows.add([name, code, age, relation, attPct]);
      }
      doc.drawTable(
        headers: const ['Student Name', 'Code', 'Age', 'Relation', 'Attendance'],
        columnWidths: const [165, 105, 45, 95, 114],
        rows: rows,
      );
    }

    // ── Per-Child Detailed Sections ──
    for (var i = 0; i < childrenRaw.length; i++) {
      final child = _asMap(childrenRaw[i]);
      final profile = _asMap(child['profile']);
      final dashboard = _unwrapMap(child['dashboard']);
      final studentInfo = _asMap(dashboard['student']);
      final name = _str(
        profile['name'] ?? studentInfo['name'],
        fallback: _fullName(
          profile['firstName'],
          profile['lastName'],
          fallback: 'Student ${i + 1}',
        ),
      );
      final code = _str(
        profile['studentCode'] ?? studentInfo['studentId'],
        fallback: _str(child['studentId']),
      );
      final school = _str(profile['schoolCollege']);
      final location = _joinNonEmpty([
        _str(profile['city']),
        _str(profile['state']),
        _str(profile['country']),
      ], ', ');
      final batches = _asList(dashboard['enrolledBatches']);
      final enrollmentStatus = _unwrapMap(child['enrollmentStatus']);
      final attData = _unwrapMap(child['attendance']);
      final attSummary = _asMap(attData['summary']);
      final attRecords = _asList(attData['records']);
      final assignments = _unwrapList(child['assignments']);
      final certificates = _unwrapList(child['certificates']);
      final finance = _unwrapMap(child['finance']);
      final invoices = _asList(finance['invoices']);
      final payments = _asList(finance['payments']);
      final receipts = _asList(finance['receipts']);
      final childDemos = _unwrapDemoList(child['demo']);
      final teacherMessages = _asList(dashboard['recentTeacherCommunication']);

      doc.ensureSpace(90);
      doc.drawChildBanner(
        name: name,
        meta: _joinNonEmpty([
          if (code.isNotEmpty) code,
          if (profile['age'] != null) 'Age ${profile['age']}',
          if (school.isNotEmpty) school,
          if (_str(enrollmentStatus['description']).isNotEmpty)
            _str(enrollmentStatus['description']),
        ], '  |  '),
      );

      final profileDetails = <MapEntry<String, String>>[];
      if (location.isNotEmpty) {
        profileDetails.add(MapEntry('Location', location));
      }
      if (_str(profile['phone']).isNotEmpty) {
        profileDetails.add(MapEntry('Contact Phone', _str(profile['phone'])));
      }
      if (_str(profile['dob']).isNotEmpty) {
        profileDetails.add(MapEntry('Date of Birth', _formatDate(profile['dob'])));
      }
      if (_str(profile['status']).isNotEmpty) {
        profileDetails.add(
          MapEntry('Status', _titleCase(_str(profile['status']))),
        );
      }
      if (profileDetails.isNotEmpty) {
        doc.drawKeyValueRows(profileDetails);
      }

      // Enrolled Batches
      if (batches.isNotEmpty) {
        doc.drawSubHeader('Enrolled Classes');
        final batchRows = batches.map((b) {
          final m = _asMap(b);
          return [
            _str(m['courseName'] ?? m['batchName'], fallback: '-'),
            _str(m['batchCode'], fallback: '-'),
            _str(m['instructor'], fallback: '-'),
          ];
        }).toList();
        doc.drawTable(
          headers: const ['Course / Batch', 'Code', 'Instructor'],
          columnWidths: const [250, 124, 150],
          rows: batchRows,
        );
      }

      // Attendance
      if (attSummary.isNotEmpty || attRecords.isNotEmpty) {
        doc.drawSubHeader('Attendance');
        if (attSummary.isNotEmpty) {
          final summaryText = _joinNonEmpty([
            if (attSummary['attendancePercentage'] != null)
              'Rate: ${attSummary['attendancePercentage']}%',
            if (attSummary['totalSessions'] != null)
              'Total: ${attSummary['totalSessions']}',
            if (attSummary['presentCount'] != null)
              'Present: ${attSummary['presentCount']}',
            if (attSummary['lateCount'] != null)
              'Late: ${attSummary['lateCount']}',
            if (attSummary['absentCount'] != null)
              'Absent: ${attSummary['absentCount']}',
            if (attSummary['currentStreak'] != null)
              'Streak: ${attSummary['currentStreak']}',
          ], '   |   ');
          doc.drawParagraph(summaryText, bold: true, fontSize: 9);
        }
        if (attRecords.isNotEmpty) {
          final recRows = attRecords.take(30).map((r) {
            final m = _asMap(r);
            return [
              _formatDate(m['date']),
              _titleCase(_str(m['status'], fallback: '-')),
              _formatDuration(m['durationAttended']),
              _cleanText(
                _str(m['classTitle'], fallback: _str(m['remarks'], fallback: '-')),
              ),
            ];
          }).toList();
          doc.drawTable(
            headers: const ['Date', 'Status', 'Duration', 'Session / Notes'],
            columnWidths: const [82, 66, 66, 310],
            rows: recRows,
          );
          if (attRecords.length > 30) {
            doc.drawMutedLine(
              'Showing first 30 of ${attRecords.length} attendance records. Full list is included in the ZIP archive.',
            );
          }
        }
      }

      // Assignments
      if (assignments.isNotEmpty) {
        doc.drawSubHeader('Assignments (${assignments.length})');
        for (final aItem in assignments) {
          final a = _asMap(aItem);
          final title = _cleanText(_str(a['title'], fallback: 'Untitled Assignment'));
          final type = _titleCase(_str(a['type']));
          final due = _formatDate(a['dueDate']);
          final marks = a['totalMarks'] != null ? '${a['totalMarks']} marks' : '';
          final submission = _asMap(a['submission']);
          final subStatus = submission.isNotEmpty
              ? _titleCase(_str(submission['status'], fallback: 'Submitted'))
              : 'Not submitted';
          final desc = _cleanText(_str(a['description']));
          final subFiles = _asList(submission['files']);

          doc.ensureSpace(44);
          doc.drawCard(
            title: title,
            meta: _joinNonEmpty([
              if (type.isNotEmpty) type,
              if (due.isNotEmpty && due != '-') 'Due: $due',
              if (marks.isNotEmpty) marks,
              'Status: $subStatus',
            ], '  |  '),
            body: _joinNonEmpty([
              if (desc.isNotEmpty) desc,
              if (submission.isNotEmpty && submission['submittedAt'] != null)
                'Submitted on ${_formatDate(submission['submittedAt'])}'
                    '${_str(submission['submissionNumber']).isNotEmpty ? ' (${_str(submission['submissionNumber'])})' : ''}',
              if (subFiles.isNotEmpty)
                'Attachments: ${subFiles.map(_describeFileRef).join(', ')}',
            ], '\n'),
          );
        }
      }

      // Certificates
      if (certificates.isNotEmpty) {
        doc.drawSubHeader('Certificates (${certificates.length})');
        final certRows = certificates.map((c) {
          final m = _asMap(c);
          return [
            _str(m['certificateNumber'] ?? m['certificateId'], fallback: '-'),
            _formatDate(m['issueDate']),
            _titleCase(_str(m['status'], fallback: '-')),
          ];
        }).toList();
        doc.drawTable(
          headers: const ['Certificate Number', 'Issue Date', 'Status'],
          columnWidths: const [230, 160, 134],
          rows: certRows,
        );
      }

      // Finance / Invoices / Payments
      if (invoices.isNotEmpty || payments.isNotEmpty || receipts.isNotEmpty) {
        doc.drawSubHeader('Fees, Invoices & Payments');
        final overview = _asMap(finance['overview']);
        final defaultCurrency = _str(overview['currency'], fallback: 'CAD');
        if (overview.isNotEmpty) {
          doc.drawParagraph(
            _joinNonEmpty([
              if (overview['totalInvoiced'] != null)
                'Invoiced: ${_formatMoney(overview['totalInvoiced'], defaultCurrency)}',
              if (overview['totalPaid'] != null)
                'Paid: ${_formatMoney(overview['totalPaid'], defaultCurrency)}',
              if (overview['totalDue'] != null)
                'Balance Due: ${_formatMoney(overview['totalDue'], defaultCurrency)}',
            ], '   |   '),
            bold: true,
            fontSize: 9,
          );
        }
        if (invoices.isNotEmpty) {
          final invRows = invoices.map((inv) {
            final m = _asMap(inv);
            final cur = _str(m['currency'], fallback: defaultCurrency);
            return [
              _str(m['invoiceNumber'], fallback: '-'),
              _cleanText(_str(m['courseName'], fallback: '-')),
              _formatDate(m['issueDate']),
              _formatMoney(m['totalAmount'], cur),
              _titleCase(_str(m['status'], fallback: '-')),
            ];
          }).toList();
          doc.drawTable(
            headers: const ['Invoice #', 'Program', 'Issued', 'Total', 'Status'],
            columnWidths: const [92, 178, 86, 94, 74],
            rows: invRows,
          );
        }
        if (payments.isNotEmpty) {
          final payRows = payments.map((pay) {
            final m = _asMap(pay);
            final cur = _str(m['currency'], fallback: defaultCurrency);
            final receipt = _asMap(m['receipt']);
            return [
              _str(m['paymentNumber'], fallback: '-'),
              _formatDate(m['paymentDate']),
              _formatMoney(m['amount'], cur),
              _titleCase(_str(m['paymentMethod'], fallback: '-').replaceAll('-', ' ')),
              _str(receipt['receiptNumber'], fallback: _titleCase(_str(m['status'], fallback: '-'))),
            ];
          }).toList();
          doc.drawTable(
            headers: const ['Payment #', 'Date', 'Amount', 'Method', 'Receipt #'],
            columnWidths: const [95, 86, 94, 120, 129],
            rows: payRows,
          );
        }
      }

      // Demo Bookings for child
      if (childDemos.isNotEmpty) {
        doc.drawSubHeader('Demo Sessions');
        final demoRows = childDemos.map((d) {
          final m = _asMap(d);
          final teacher = _asMap(m['teacher']);
          return [
            _str(m['demoCode'], fallback: '-'),
            _cleanText(_str(m['courseName'] ?? m['interestedCourse'], fallback: '-')),
            _formatDateTime(m['scheduledStart'] ?? m['scheduledTime']),
            _str(teacher['name'], fallback: _str(m['teacherStatus'], fallback: '-')),
            _titleCase(_str(m['status'], fallback: '-')),
          ];
        }).toList();
        doc.drawTable(
          headers: const ['Code', 'Course', 'Scheduled', 'Teacher', 'Status'],
          columnWidths: const [94, 146, 124, 92, 68],
          rows: demoRows,
        );
      }

      // Recent Teacher Messages
      if (teacherMessages.isNotEmpty) {
        doc.drawSubHeader('Recent Teacher Notes');
        final msgRows = teacherMessages.take(15).map((msg) {
          final m = _asMap(msg);
          return [
            _formatDate(m['createdAt']),
            _str(m['teacherName'], fallback: '-'),
            _cleanText(_str(m['message'], fallback: '-')),
          ];
        }).toList();
        doc.drawTable(
          headers: const ['Date', 'Teacher', 'Message'],
          columnWidths: const [86, 128, 310],
          rows: msgRows,
        );
      }

      if (batches.isEmpty &&
          attRecords.isEmpty &&
          assignments.isEmpty &&
          certificates.isEmpty &&
          invoices.isEmpty &&
          childDemos.isEmpty &&
          teacherMessages.isEmpty) {
        doc.drawMutedLine('No classes, assignments, or certificates recorded yet.');
      }
    }

    // ── Account-Level Demo Bookings ──
    if (parentDemos.isNotEmpty) {
      doc.drawSectionHeader('Account Demo Bookings (${parentDemos.length})');
      final demoRows = parentDemos.map((d) {
        final m = _asMap(d);
        final teacher = _asMap(m['teacher']);
        return [
          _str(m['demoCode'], fallback: '-'),
          _cleanText(_str(m['courseName'] ?? m['interestedCourse'], fallback: '-')),
          _formatDateTime(m['scheduledStart'] ?? m['scheduledTime']),
          _str(teacher['name'], fallback: '-'),
          _titleCase(_str(m['status'], fallback: '-')),
        ];
      }).toList();
      doc.drawTable(
        headers: const ['Code', 'Course', 'Scheduled', 'Teacher', 'Status'],
        columnWidths: const [94, 146, 124, 92, 68],
        rows: demoRows,
      );
    }

    // ── Notifications ──
    doc.drawSectionHeader('Notifications (${notifications.length})');
    if (notifications.isEmpty) {
      doc.drawMutedLine('No notifications recorded.');
    } else {
      final nRows = notifications.take(40).map((n) {
        final m = _asMap(n);
        return [
          _formatDate(m['createdAt']),
          _cleanText(_str(m['title'], fallback: '-')),
          _cleanText(_str(m['content'], fallback: '-')),
        ];
      }).toList();
      doc.drawTable(
        headers: const ['Date', 'Title', 'Details'],
        columnWidths: const [84, 152, 288],
        rows: nRows,
      );
      if (notifications.length > 40) {
        doc.drawMutedLine(
          'Showing first 40 of ${notifications.length} notifications. Full list is included in the ZIP archive.',
        );
      }
    }

    return doc.build(footerLabel: 'TrueLern Personal Data Export  |  $generatedAt');
  }

  /// Generates a valid `.zip` archive containing:
  /// - `TrueLern_Data_Summary.pdf` (readable report)
  /// - `raw_data.json` (full structured data)
  /// - `csv/*.csv` (spreadsheet-friendly tables)
  /// - `README.txt` (plain-English contents guide)
  Uint8List buildCompleteArchiveZip(Map<String, dynamic> export) {
    final zip = _ZipBuilder();
    final pdfBytes = buildSummaryPdf(export);
    final sanitizedRaw = _sanitizeForPortableJson(export);
    final jsonText = const JsonEncoder.withIndent('  ').convert(sanitizedRaw);

    final readme = '''
TrueLern Complete Data Archive
==============================
Generated: ${_formatDateTime(export['generatedAt'])}
Scope: ${_str(export['scope'], fallback: 'Authenticated parent and linked students')}

What is inside this folder:
1. TrueLern_Data_Summary.pdf
   A formatted, easy-to-read summary ready for viewing or printing.

2. csv/
   Spreadsheet-ready CSV files you can open in Excel, Google Sheets, or Numbers:
   - parent_profile.csv
   - children.csv
   - attendance.csv
   - assignments.csv
   - certificates.csv
   - invoices.csv
   - payments_and_receipts.csv
   - demo_bookings.csv
   - notifications.csv

3. raw_data.json
   Complete structured export for transferring data to another app or service.
''';

    zip.addBytes('README.txt', utf8.encode(readme));
    zip.addBytes('TrueLern_Data_Summary.pdf', pdfBytes);
    zip.addBytes('raw_data.json', utf8.encode(jsonText));

    final csvFiles = _buildCsvFiles(export);
    csvFiles.forEach((name, content) {
      zip.addBytes('csv/$name', utf8.encode(content));
    });

    return zip.build();
  }

  Map<String, String> _buildCsvFiles(Map<String, dynamic> export) {
    final files = <String, String>{};
    final parentCtx = _unwrapMap(export['parent']);
    final userMap = _asMap(parentCtx['user']);
    final parentMap = _asMap(parentCtx['parent']);

    files['parent_profile.csv'] = _toCsv(
      headers: const [
        'Parent ID',
        'First Name',
        'Last Name',
        'Email',
        'Phone',
        'Address',
        'City',
        'State',
        'Country',
        'Status',
      ],
      rows: [
        [
          _str(parentMap['parentId']),
          _str(parentMap['firstName'] ?? userMap['firstName']),
          _str(parentMap['lastName'] ?? userMap['lastName']),
          _str(parentMap['email'] ?? userMap['email']),
          _str(parentMap['phone']),
          _str(parentMap['address']),
          _str(parentMap['city']),
          _str(parentMap['state']),
          _str(parentMap['country']),
          _str(parentMap['status']),
        ],
      ],
    );

    final childRows = <List<String>>[];
    final attendanceRows = <List<String>>[];
    final assignmentRows = <List<String>>[];
    final certificateRows = <List<String>>[];
    final invoiceRows = <List<String>>[];
    final paymentRows = <List<String>>[];
    final demoRows = <List<String>>[];

    for (final childItem in _asList(export['children'])) {
      final child = _asMap(childItem);
      final profile = _asMap(child['profile']);
      final studentName = _str(
        profile['name'],
        fallback: _fullName(profile['firstName'], profile['lastName']),
      );
      final studentCode = _str(
        profile['studentCode'],
        fallback: _str(child['studentId']),
      );
      final status = _unwrapMap(child['enrollmentStatus']);
      final attSummary = _asMap(_unwrapMap(child['attendance'])['summary']);

      childRows.add([
        studentCode,
        studentName,
        _str(profile['gender']),
        _formatDate(profile['dob']),
        profile['age']?.toString() ?? '',
        _str(profile['schoolCollege']),
        _str(profile['relationshipType']),
        _str(profile['phone']),
        _joinNonEmpty([
          _str(profile['city']),
          _str(profile['state']),
          _str(profile['country']),
        ], ', '),
        _str(status['description']),
        attSummary['attendancePercentage']?.toString() ?? '',
      ]);

      for (final rec in _asList(_unwrapMap(child['attendance'])['records'])) {
        final m = _asMap(rec);
        attendanceRows.add([
          studentCode,
          studentName,
          _formatDate(m['date']),
          _str(m['status']),
          _str(m['mode']),
          _formatDuration(m['durationAttended']),
          _cleanText(_str(m['classTitle'])),
          _cleanText(_str(m['remarks'])),
        ]);
      }

      for (final a in _unwrapList(child['assignments'])) {
        final m = _asMap(a);
        final sub = _asMap(m['submission']);
        final subFiles = _asList(sub['files']).map(_describeFileRef).join('; ');
        assignmentRows.add([
          studentCode,
          studentName,
          _cleanText(_str(m['title'])),
          _str(m['type']),
          _str(m['difficultyLevel']),
          _formatDate(m['dueDate']),
          m['totalMarks']?.toString() ?? '',
          _str(m['status']),
          _cleanText(_str(m['description'])),
          _cleanText(_str(m['instructions'])),
          _str(sub['submissionNumber']),
          _formatDate(sub['submittedAt']),
          _str(sub['status']),
          subFiles,
        ]);
      }

      for (final cert in _unwrapList(child['certificates'])) {
        final m = _asMap(cert);
        certificateRows.add([
          studentCode,
          studentName,
          _str(m['certificateNumber'] ?? m['certificateId']),
          _formatDate(m['issueDate']),
          _str(m['status']),
        ]);
      }

      final finance = _unwrapMap(child['finance']);
      final defCur = _str(_asMap(finance['overview'])['currency'], fallback: 'CAD');
      for (final inv in _asList(finance['invoices'])) {
        final m = _asMap(inv);
        final cur = _str(m['currency'], fallback: defCur);
        invoiceRows.add([
          studentCode,
          studentName,
          _str(m['invoiceNumber']),
          _cleanText(_str(m['courseName'])),
          _formatDate(m['issueDate']),
          _formatDate(m['dueDate']),
          cur,
          _formatMoneyRaw(m['totalAmount']),
          _formatMoneyRaw(m['amountPaid']),
          _formatMoneyRaw(m['amountDue']),
          _str(m['status']),
        ]);
      }

      for (final pay in _asList(finance['payments'])) {
        final m = _asMap(pay);
        final receipt = _asMap(m['receipt']);
        final cur = _str(m['currency'], fallback: defCur);
        paymentRows.add([
          studentCode,
          studentName,
          _str(m['paymentNumber']),
          _formatDate(m['paymentDate']),
          cur,
          _formatMoneyRaw(m['amount']),
          _str(m['paymentMethod']),
          _str(m['transactionReference']),
          _str(m['status']),
          _str(receipt['receiptNumber']),
          _formatDate(receipt['issueDate']),
        ]);
      }

      for (final d in _unwrapDemoList(child['demo'])) {
        final m = _asMap(d);
        demoRows.add([
          studentCode,
          studentName,
          _str(m['demoCode']),
          _cleanText(_str(m['courseName'] ?? m['interestedCourse'])),
          _formatDateTime(m['scheduledStart'] ?? m['scheduledTime']),
          _str(_asMap(m['teacher'])['name']),
          _str(m['status']),
        ]);
      }
    }

    for (final d in _unwrapDemoList(export['demos'])) {
      final m = _asMap(d);
      final studentId = _str(m['studentId']);
      final alreadyIncluded = demoRows.any((r) => r[2] == _str(m['demoCode']));
      if (!alreadyIncluded) {
        demoRows.add([
          studentId,
          '',
          _str(m['demoCode']),
          _cleanText(_str(m['courseName'] ?? m['interestedCourse'])),
          _formatDateTime(m['scheduledStart'] ?? m['scheduledTime']),
          _str(_asMap(m['teacher'])['name']),
          _str(m['status']),
        ]);
      }
    }

    files['children.csv'] = _toCsv(
      headers: const [
        'Student Code',
        'Name',
        'Gender',
        'Date of Birth',
        'Age',
        'School / College',
        'Relationship',
        'Phone',
        'Location',
        'Enrollment Status',
        'Attendance %',
      ],
      rows: childRows,
    );
    files['attendance.csv'] = _toCsv(
      headers: const [
        'Student Code',
        'Student Name',
        'Date',
        'Status',
        'Mode',
        'Duration',
        'Class Title',
        'Remarks',
      ],
      rows: attendanceRows,
    );
    files['assignments.csv'] = _toCsv(
      headers: const [
        'Student Code',
        'Student Name',
        'Title',
        'Type',
        'Difficulty',
        'Due Date',
        'Total Marks',
        'Status',
        'Description',
        'Instructions',
        'Submission #',
        'Submitted At',
        'Submission Status',
        'Attachments',
      ],
      rows: assignmentRows,
    );
    files['certificates.csv'] = _toCsv(
      headers: const [
        'Student Code',
        'Student Name',
        'Certificate Number',
        'Issue Date',
        'Status',
      ],
      rows: certificateRows,
    );
    files['invoices.csv'] = _toCsv(
      headers: const [
        'Student Code',
        'Student Name',
        'Invoice Number',
        'Course',
        'Issue Date',
        'Due Date',
        'Currency',
        'Total Amount',
        'Amount Paid',
        'Amount Due',
        'Status',
      ],
      rows: invoiceRows,
    );
    files['payments_and_receipts.csv'] = _toCsv(
      headers: const [
        'Student Code',
        'Student Name',
        'Payment Number',
        'Payment Date',
        'Currency',
        'Amount',
        'Method',
        'Transaction Ref',
        'Status',
        'Receipt Number',
        'Receipt Issue Date',
      ],
      rows: paymentRows,
    );
    files['demo_bookings.csv'] = _toCsv(
      headers: const [
        'Student Code',
        'Student Name',
        'Demo Code',
        'Course',
        'Scheduled Time',
        'Teacher',
        'Status',
      ],
      rows: demoRows,
    );

    final notificationRows = _unwrapList(export['notifications']).map((n) {
      final m = _asMap(n);
      return [
        _formatDateTime(m['createdAt']),
        _str(m['type']),
        _cleanText(_str(m['title'])),
        _cleanText(_str(m['content'])),
      ];
    }).toList();
    files['notifications.csv'] = _toCsv(
      headers: const ['Created At', 'Type', 'Title', 'Content'],
      rows: notificationRows,
    );

    return files;
  }

  /// Keeps raw JSON faithful while replacing huge inline base64 data URIs with
  /// readable size labels so `raw_data.json` remains portable and lightweight.
  dynamic _sanitizeForPortableJson(dynamic value) {
    if (value is String) {
      if (value.startsWith('data:') && value.contains(';base64,')) {
        return _describeFileRef(value);
      }
      return value;
    }
    if (value is List) {
      return value.map(_sanitizeForPortableJson).toList();
    }
    if (value is Map) {
      return value.map(
        (key, val) => MapEntry(key.toString(), _sanitizeForPortableJson(val)),
      );
    }
    return value;
  }
}

// ────────────────────────── Formatting Helpers ──────────────────────────

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((k, v) => MapEntry(k.toString(), v));
  }
  return const <String, dynamic>{};
}

List<dynamic> _asList(dynamic value) {
  if (value is List) return value;
  return const <dynamic>[];
}

Map<String, dynamic> _unwrapMap(dynamic value) {
  final map = _asMap(value);
  final data = map['data'];
  if (data is Map) return _asMap(data);
  return map;
}

List<dynamic> _unwrapList(dynamic value) {
  if (value is List) return value;
  final map = _asMap(value);
  final data = map['data'];
  if (data is List) return data;
  if (data is Map) {
    for (final key in const ['items', 'records', 'notifications', 'children']) {
      if (data[key] is List) return data[key] as List<dynamic>;
    }
  }
  return const <dynamic>[];
}

List<dynamic> _unwrapDemoList(dynamic value) {
  if (value is List) return value;
  final map = _asMap(value);
  final data = map['data'];
  if (data is List) return data;
  if (data is Map && data.isNotEmpty) {
    if (data['demoId'] != null ||
        data['demoCode'] != null ||
        data['status'] != null) {
      return [data];
    }
    if (data['demos'] is List) return data['demos'] as List<dynamic>;
  }
  return const <dynamic>[];
}

String _str(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  final s = value.toString().trim();
  return s.isEmpty ? fallback : s;
}

String _fullName(dynamic first, dynamic last, {String fallback = ''}) {
  final joined = _joinNonEmpty([_str(first), _str(last)], ' ');
  return joined.isEmpty ? fallback : joined;
}

String _joinNonEmpty(List<String> parts, String separator) {
  return parts.where((p) => p.trim().isNotEmpty).join(separator);
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

String _titleCase(String raw) {
  if (raw.trim().isEmpty) return '';
  return raw
      .replaceAll('_', ' ')
      .split(RegExp(r'\s+'))
      .map(
        (w) => w.isEmpty
            ? w
            : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
      )
      .join(' ');
}

const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _formatDate(dynamic raw) {
  final s = _str(raw);
  if (s.isEmpty) return '-';
  final parsed = DateTime.tryParse(s);
  if (parsed == null) return s;
  final local = parsed.toUtc();
  return '${local.day.toString().padLeft(2, '0')} ${_monthNames[local.month - 1]} ${local.year}';
}

String _formatDateTime(dynamic raw) {
  final s = _str(raw);
  if (s.isEmpty) return '-';
  final parsed = DateTime.tryParse(s);
  if (parsed == null) return s;
  final u = parsed.toUtc();
  final date =
      '${u.day.toString().padLeft(2, '0')} ${_monthNames[u.month - 1]} ${u.year}';
  final hh = u.hour.toString().padLeft(2, '0');
  final mm = u.minute.toString().padLeft(2, '0');
  return '$date, $hh:$mm UTC';
}

String _formatDuration(dynamic secondsRaw) {
  final secs = _toInt(secondsRaw);
  if (secs == null || secs <= 0) return '-';
  if (secs < 60) return '${secs}s';
  final mins = secs ~/ 60;
  if (mins < 60) return '${mins}m';
  final hrs = mins ~/ 60;
  final rem = mins % 60;
  return rem == 0 ? '${hrs}h' : '${hrs}h ${rem}m';
}

String _formatMoneyRaw(dynamic minorUnits) {
  if (minorUnits is num) {
    return (minorUnits / 100.0).toStringAsFixed(2);
  }
  return _str(minorUnits);
}

String _formatMoney(dynamic minorUnits, String currency) {
  if (minorUnits is num) {
    final amount = minorUnits / 100.0;
    final parts = amount.toStringAsFixed(2).split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
    return '${currency.toUpperCase()} $intPart.${parts[1]}';
  }
  return _str(minorUnits, fallback: '-');
}

String _describeFileRef(dynamic ref) {
  if (ref is Map) {
    final name = _str(ref['fileName'] ?? ref['name']);
    return name.isNotEmpty ? name : 'Attachment';
  }
  final s = _str(ref);
  if (s.startsWith('data:') && s.contains(';base64,')) {
    final mime = s.substring(5, s.indexOf(';base64,'));
    if (mime.contains('wordprocessingml')) return 'Submitted file (DOCX)';
    if (mime.contains('pdf')) return 'Submitted file (PDF)';
    if (mime.contains('image/')) return 'Submitted image';
    return 'Submitted file';
  }
  return s.isEmpty ? 'Attachment' : s;
}

String _cleanText(String raw) {
  if (raw.isEmpty) return '';
  var text = raw;
  // Convert block tags to spaces before stripping tags.
  text = text.replaceAll(RegExp(r'<\s*br\s*/?\s*>', caseSensitive: false), ' ');
  text = text.replaceAll(RegExp(r'</\s*(p|div|li|h[1-6])\s*>', caseSensitive: false), ' ');
  text = text.replaceAll(RegExp(r'<[^>]+>'), '');
  text = text
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'");
  // Fix common UTF-8 mojibake observed in invoice descriptions.
  text = text
      .replaceAll('â€“', '-')
      .replaceAll('â€”', '-')
      .replaceAll('â€™', "'")
      .replaceAll('â€œ', '"')
      .replaceAll('â€', '"');
  text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  return text;
}

String _toCsv({
  required List<String> headers,
  required List<List<String>> rows,
}) {
  final sb = StringBuffer();
  sb.writeln(headers.map(_csvCell).join(','));
  for (final row in rows) {
    sb.writeln(row.map(_csvCell).join(','));
  }
  return sb.toString();
}

String _csvCell(String raw) {
  final cleaned = raw.replaceAll('\r\n', ' ').replaceAll('\n', ' ');
  if (cleaned.contains(',') ||
      cleaned.contains('"') ||
      cleaned.contains('\r')) {
    return '"${cleaned.replaceAll('"', '""')}"';
  }
  return cleaned;
}

// ───────────────────── Minimal PDF 1.4 Layout Engine ─────────────────────

class _KpiItem {
  const _KpiItem(this.label, this.value);
  final String label;
  final String value;
}

class _SimplePdfDocument {
  // US Letter (612 x 792 pt)
  static const double pageWidth = 612;
  static const double marginX = 44;
  static const double topY = 748;
  static const double bottomY = 58;
  static const double contentWidth = pageWidth - (marginX * 2);

  final List<StringBuffer> _pages = [];
  double _y = topY;

  _SimplePdfDocument() {
    _addPage();
  }

  StringBuffer get _buf => _pages.last;

  void _addPage() {
    _pages.add(StringBuffer());
    _y = topY;
  }

  void ensureSpace(double height) {
    if (_y - height < bottomY) {
      _addPage();
    }
  }

  void drawHeroBanner({
    required String brand,
    required String title,
    required String subtitle,
  }) {
    const double h = 84;
    ensureSpace(h + 18);
    final bottom = _y - h;
    // Royal blue rounded-look rectangle
    _setFill(0.05, 0.22, 0.66);
    _buf.writeln('${_n(marginX)} ${_n(bottom)} ${_n(contentWidth)} ${_n(h)} re f');
    // Subtle accent stripe at bottom of banner
    _setFill(0.23, 0.51, 0.96);
    _buf.writeln('${_n(marginX)} ${_n(bottom)} ${_n(contentWidth)} 4 re f');

    // Brand tag
    _drawText(brand.toUpperCase(), marginX + 20, _y - 24, font: '/F2', size: 10, r: 0.78, g: 0.87, b: 1.0);
    // Title
    _drawText(title, marginX + 20, _y - 49, font: '/F2', size: 22, r: 1, g: 1, b: 1);
    // Subtitle
    _drawText(subtitle, marginX + 20, _y - 68, font: '/F1', size: 9.5, r: 0.88, g: 0.93, b: 1.0);

    _y = bottom - 16;
  }

  void drawKpiRow(List<_KpiItem> items) {
    if (items.isEmpty) return;
    const double h = 50;
    const double gap = 10;
    ensureSpace(h + 16);
    final cardW = (contentWidth - gap * (items.length - 1)) / items.length;
    final bottom = _y - h;

    for (var i = 0; i < items.length; i++) {
      final x = marginX + i * (cardW + gap);
      _setFill(0.95, 0.97, 1.0);
      _setStroke(0.84, 0.88, 0.96);
      _buf.writeln('0.7 w ${_n(x)} ${_n(bottom)} ${_n(cardW)} ${_n(h)} re B');
      _drawText(items[i].value, x + 12, _y - 24, font: '/F2', size: 16, r: 0.05, g: 0.22, b: 0.66);
      _drawText(items[i].label, x + 12, _y - 40, font: '/F1', size: 8.5, r: 0.35, g: 0.40, b: 0.50);
    }

    _y = bottom - 18;
  }

  void drawSectionHeader(String title) {
    ensureSpace(34);
    _y -= 6;
    _drawText(title, marginX, _y - 12, font: '/F2', size: 13, r: 0.06, g: 0.09, b: 0.16);
    _setStroke(0.05, 0.22, 0.66);
    _buf.writeln('1.2 w ${_n(marginX)} ${_n(_y - 18)} m ${_n(marginX + contentWidth)} ${_n(_y - 18)} l S');
    _y -= 28;
  }

  void drawChildBanner({required String name, required String meta}) {
    const double h = 40;
    ensureSpace(h + 44);
    _y -= 8;
    final bottom = _y - h;
    _setFill(0.92, 0.94, 0.99);
    _buf.writeln('${_n(marginX)} ${_n(bottom)} ${_n(contentWidth)} ${_n(h)} re f');
    // Left accent bar
    _setFill(0.05, 0.22, 0.66);
    _buf.writeln('${_n(marginX)} ${_n(bottom)} 4 ${_n(h)} re f');

    _drawText(name, marginX + 14, _y - 17, font: '/F2', size: 12.5, r: 0.06, g: 0.09, b: 0.16);
    if (meta.isNotEmpty) {
      _drawText(
        _truncate(meta, 94),
        marginX + 14,
        _y - 31,
        font: '/F1',
        size: 8.5,
        r: 0.30,
        g: 0.35,
        b: 0.44,
      );
    }
    _y = bottom - 12;
  }

  void drawSubHeader(String title) {
    ensureSpace(26);
    _y -= 4;
    _drawText(title, marginX, _y - 10, font: '/F2', size: 10.5, r: 0.11, g: 0.23, b: 0.56);
    _y -= 18;
  }

  void drawKeyValueRows(List<MapEntry<String, String>> entries) {
    const double lineH = 15;
    for (final entry in entries) {
      final wrapped = _wrapText(entry.value, 68);
      final needed = wrapped.length * lineH;
      ensureSpace(needed + 4);
      _drawText(entry.key, marginX + 2, _y - 10, font: '/F2', size: 9, r: 0.32, g: 0.37, b: 0.45);
      for (var i = 0; i < wrapped.length; i++) {
        _drawText(
          wrapped[i],
          marginX + 140,
          _y - 10 - (i * lineH),
          font: '/F1',
          size: 9,
          r: 0.08,
          g: 0.10,
          b: 0.15,
        );
      }
      _y -= needed;
    }
    _y -= 8;
  }

  void drawParagraph(String text, {bool bold = false, double fontSize = 9}) {
    final charsPerLine = (contentWidth / (fontSize * 0.50)).floor();
    final lines = _wrapText(text, charsPerLine);
    final lineH = fontSize + 4;
    ensureSpace(lines.length * lineH + 4);
    for (final line in lines) {
      ensureSpace(lineH);
      _drawText(
        line,
        marginX,
        _y - fontSize,
        font: bold ? '/F2' : '/F1',
        size: fontSize,
        r: 0.12,
        g: 0.16,
        b: 0.23,
      );
      _y -= lineH;
    }
    _y -= 6;
  }

  void drawMutedLine(String text) {
    final lines = _wrapText(text, 92);
    for (final line in lines) {
      ensureSpace(14);
      _drawText(line, marginX, _y - 9, font: '/F1', size: 8.5, r: 0.42, g: 0.47, b: 0.55);
      _y -= 13;
    }
    _y -= 6;
  }

  void drawCard({required String title, required String meta, required String body}) {
    final bodyLines = body.isNotEmpty
        ? body
            .split('\n')
            .expand((paragraph) => _wrapText(paragraph, 92))
            .toList()
        : <String>[];
    final h = 32.0 + (bodyLines.length * 12.0) + (bodyLines.isNotEmpty ? 6.0 : 0.0);
    ensureSpace(h + 8);
    final bottom = _y - h;
    _setFill(0.985, 0.988, 0.996);
    _setStroke(0.86, 0.89, 0.94);
    _buf.writeln('0.5 w ${_n(marginX)} ${_n(bottom)} ${_n(contentWidth)} ${_n(h)} re B');

    _drawText(_truncate(title, 82), marginX + 10, _y - 13, font: '/F2', size: 9.5, r: 0.07, g: 0.09, b: 0.15);
    _drawText(_truncate(meta, 100), marginX + 10, _y - 25, font: '/F1', size: 8, r: 0.30, g: 0.36, b: 0.46);
    for (var i = 0; i < bodyLines.length; i++) {
      _drawText(
        bodyLines[i],
        marginX + 10,
        _y - 38 - (i * 12.0),
        font: '/F1',
        size: 8.2,
        r: 0.20,
        g: 0.24,
        b: 0.32,
      );
    }
    _y = bottom - 6;
  }

  void drawTable({
    required List<String> headers,
    required List<double> columnWidths,
    required List<List<String>> rows,
  }) {
    void drawHeader() {
      const double h = 20;
      ensureSpace(h + 18);
      final bottom = _y - h;
      _setFill(0.11, 0.23, 0.56);
      _buf.writeln('${_n(marginX)} ${_n(bottom)} ${_n(contentWidth)} ${_n(h)} re f');
      var x = marginX;
      for (var i = 0; i < headers.length; i++) {
        _drawText(headers[i], x + 6, _y - 13, font: '/F2', size: 8, r: 1, g: 1, b: 1);
        x += columnWidths[i];
      }
      _y = bottom;
    }

    drawHeader();
    for (var rIdx = 0; rIdx < rows.length; rIdx++) {
      final row = rows[rIdx];
      final cellLines = <List<String>>[];
      var maxLines = 1;
      for (var cIdx = 0; cIdx < headers.length; cIdx++) {
        final raw = cIdx < row.length ? row[cIdx] : '';
        final maxChars = (columnWidths[cIdx] / 4.7).floor().clamp(6, 90);
        final wrapped = _wrapText(raw, maxChars);
        cellLines.add(wrapped.isEmpty ? ['-'] : wrapped);
        if (wrapped.length > maxLines) maxLines = wrapped.length;
      }
      final rowH = (maxLines * 11.5) + 8.0;
      if (_y - rowH < bottomY) {
        _addPage();
        drawHeader();
      }
      final bottom = _y - rowH;
      if (rIdx.isOdd) {
        _setFill(0.965, 0.975, 0.992);
        _buf.writeln('${_n(marginX)} ${_n(bottom)} ${_n(contentWidth)} ${_n(rowH)} re f');
      }
      _setStroke(0.88, 0.90, 0.94);
      _buf.writeln('0.4 w ${_n(marginX)} ${_n(bottom)} m ${_n(marginX + contentWidth)} ${_n(bottom)} l S');

      var x = marginX;
      for (var cIdx = 0; cIdx < headers.length; cIdx++) {
        final lines = cellLines[cIdx];
        for (var lIdx = 0; lIdx < lines.length; lIdx++) {
          _drawText(
            lines[lIdx],
            x + 6,
            _y - 12 - (lIdx * 11.5),
            font: '/F1',
            size: 8,
            r: 0.12,
            g: 0.15,
            b: 0.21,
          );
        }
        x += columnWidths[cIdx];
      }
      _y = bottom;
    }
    _y -= 10;
  }

  void _setFill(double r, double g, double b) {
    _buf.writeln('${_n(r)} ${_n(g)} ${_n(b)} rg');
  }

  void _setStroke(double r, double g, double b) {
    _buf.writeln('${_n(r)} ${_n(g)} ${_n(b)} RG');
  }

  void _drawText(
    String text,
    double x,
    double y, {
    required String font,
    required double size,
    required double r,
    required double g,
    required double b,
  }) {
    final safe = _pdfEscape(_toPdfAscii(text));
    _buf.writeln('BT $font ${_n(size)} Tf ${_n(r)} ${_n(g)} ${_n(b)} rg ${_n(x)} ${_n(y)} Td ($safe) Tj ET');
  }

  Uint8List build({required String footerLabel}) {
    final totalPages = _pages.length;
    for (var i = 0; i < totalPages; i++) {
      final buf = _pages[i];
      buf.writeln('0.85 0.88 0.92 RG 0.5 w ${_n(marginX)} 42 m ${_n(marginX + contentWidth)} 42 l S');
      final leftSafe = _pdfEscape(_toPdfAscii(footerLabel));
      final rightSafe = _pdfEscape('Page ${i + 1} of $totalPages');
      buf.writeln('BT /F1 8 Tf 0.45 0.50 0.58 rg ${_n(marginX)} 29 Td ($leftSafe) Tj ET');
      buf.writeln('BT /F1 8 Tf 0.45 0.50 0.58 rg ${_n(pageWidth - marginX - 54)} 29 Td ($rightSafe) Tj ET');
    }

    // Assemble PDF objects:
    // 1: Catalog, 2: Pages, 3: Helvetica (/F1), 4: Helvetica-Bold (/F2),
    // then pairs of (Page, ContentStream) for each page.
    final objects = <List<int>>[];
    objects.add(latin1.encode('<< /Type /Catalog /Pages 2 0 R >>'));

    final kidsRefs = List.generate(totalPages, (i) => '${5 + (i * 2)} 0 R').join(' ');
    objects.add(
      latin1.encode('<< /Type /Pages /Kids [$kidsRefs] /Count $totalPages >>'),
    );
    objects.add(
      latin1.encode(
        '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>',
      ),
    );
    objects.add(
      latin1.encode(
        '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>',
      ),
    );

    for (var i = 0; i < totalPages; i++) {
      final pageObjNum = 5 + (i * 2);
      final contentObjNum = pageObjNum + 1;
      objects.add(
        latin1.encode(
          '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
          '/Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> '
          '/Contents $contentObjNum 0 R >>',
        ),
      );
      final streamBytes = latin1.encode(_pages[i].toString());
      final header = latin1.encode('<< /Length ${streamBytes.length} >>\nstream\n');
      final footer = latin1.encode('\nendstream');
      final combined = BytesBuilder(copy: false)
        ..add(header)
        ..add(streamBytes)
        ..add(footer);
      objects.add(combined.toBytes());
    }

    final out = BytesBuilder(copy: false);
    out.add(latin1.encode('%PDF-1.4\n%\xE2\xE3\xCF\xD3\n'));

    final offsets = <int>[0];
    for (var i = 0; i < objects.length; i++) {
      offsets.add(out.length);
      out.add(latin1.encode('${i + 1} 0 obj\n'));
      out.add(objects[i]);
      out.add(latin1.encode('\nendobj\n'));
    }

    final xrefOffset = out.length;
    out.add(latin1.encode('xref\n0 ${objects.length + 1}\n'));
    out.add(latin1.encode('0000000000 65535 f \n'));
    for (var i = 1; i <= objects.length; i++) {
      final off = offsets[i].toString().padLeft(10, '0');
      out.add(latin1.encode('$off 00000 n \n'));
    }

    out.add(
      latin1.encode(
        'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
        'startxref\n$xrefOffset\n%%EOF\n',
      ),
    );
    return out.toBytes();
  }

  static String _n(double value) => value.toStringAsFixed(2);

  static String _truncate(String input, int maxLen) {
    final safe = _toPdfAscii(input);
    if (safe.length <= maxLen) return safe;
    return '${safe.substring(0, maxLen - 3)}...';
  }

  static List<String> _wrapText(String text, int maxChars) {
    final cleaned = _toPdfAscii(text).replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.isEmpty) return const [];
    if (maxChars <= 4) return [cleaned];

    final words = cleaned.split(' ');
    final lines = <String>[];
    var current = '';
    for (final word in words) {
      if (word.length > maxChars) {
        if (current.isNotEmpty) {
          lines.add(current);
          current = '';
        }
        var rest = word;
        while (rest.length > maxChars) {
          lines.add(rest.substring(0, maxChars));
          rest = rest.substring(maxChars);
        }
        current = rest;
        continue;
      }
      final candidate = current.isEmpty ? word : '$current $word';
      if (candidate.length <= maxChars) {
        current = candidate;
      } else {
        lines.add(current);
        current = word;
      }
    }
    if (current.isNotEmpty) lines.add(current);
    return lines;
  }

  static String _toPdfAscii(String input) {
    final replaced = input
        .replaceAll('—', '-')
        .replaceAll('–', '-')
        .replaceAll('•', '*')
        .replaceAll('·', '|')
        .replaceAll('“', '"')
        .replaceAll('”', '"')
        .replaceAll('‘', "'")
        .replaceAll('’', "'")
        .replaceAll('…', '...')
        .replaceAll('\u00A0', ' ')
        .replaceAll('₹', 'INR ');
    final sb = StringBuffer();
    for (final rune in replaced.runes) {
      if (rune >= 0x20 && rune <= 0x7E) {
        sb.writeCharCode(rune);
      } else if (rune == 0x09 || rune == 0x0A || rune == 0x0D) {
        sb.write(' ');
      } else {
        sb.write('?');
      }
    }
    return sb.toString();
  }

  static String _pdfEscape(String input) {
    return input
        .replaceAll(r'\', r'\\')
        .replaceAll('(', r'\(')
        .replaceAll(')', r'\)');
  }
}

// ───────────────────── Minimal PKZIP Builder (Deflate/Store) ─────────────────────

class _ZipEntry {
  const _ZipEntry({
    required this.nameBytes,
    required this.compressedBytes,
    required this.uncompressedSize,
    required this.crc32,
    required this.method,
    required this.localHeaderOffset,
  });

  final List<int> nameBytes;
  final List<int> compressedBytes;
  final int uncompressedSize;
  final int crc32;
  final int method; // 0 = STORE, 8 = DEFLATE
  final int localHeaderOffset;
}

class _ZipBuilder {
  final BytesBuilder _body = BytesBuilder(copy: false);
  final List<_ZipEntry> _entries = [];

  static final List<int> _crcTable = _buildCrcTable();

  static List<int> _buildCrcTable() {
    final table = List<int>.filled(256, 0);
    for (var n = 0; n < 256; n++) {
      var c = n;
      for (var k = 0; k < 8; k++) {
        c = (c & 1) != 0 ? (0xEDB88320 ^ (c >>> 1)) : (c >>> 1);
      }
      table[n] = c;
    }
    return table;
  }

  static int _crc32(List<int> bytes) {
    var c = 0xFFFFFFFF;
    for (final b in bytes) {
      c = _crcTable[(c ^ b) & 0xFF] ^ (c >>> 8);
    }
    return (c ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }

  void addBytes(String name, List<int> rawBytes) {
    final nameBytes = utf8.encode(name);
    final crc = _crc32(rawBytes);
    final deflated = ZLibCodec(raw: true, level: 6).encode(rawBytes);
    final useDeflate = deflated.length < rawBytes.length;
    final data = useDeflate ? deflated : rawBytes;
    final method = useDeflate ? 8 : 0;

    final offset = _body.length;
    final header = ByteData(30);
    header.setUint32(0, 0x04034B50, Endian.little); // Local file header sig
    header.setUint16(4, 20, Endian.little); // Version needed
    header.setUint16(6, 0x0800, Endian.little); // UTF-8 filename flag
    header.setUint16(8, method, Endian.little);
    header.setUint16(10, 0, Endian.little); // mod time
    header.setUint16(12, 0x5421, Endian.little); // mod date
    header.setUint32(14, crc, Endian.little);
    header.setUint32(18, data.length, Endian.little);
    header.setUint32(22, rawBytes.length, Endian.little);
    header.setUint16(26, nameBytes.length, Endian.little);
    header.setUint16(28, 0, Endian.little); // extra length

    _body.add(header.buffer.asUint8List());
    _body.add(nameBytes);
    _body.add(data);

    _entries.add(
      _ZipEntry(
        nameBytes: nameBytes,
        compressedBytes: data,
        uncompressedSize: rawBytes.length,
        crc32: crc,
        method: method,
        localHeaderOffset: offset,
      ),
    );
  }

  Uint8List build() {
    final cdStart = _body.length;
    final cd = BytesBuilder(copy: false);

    for (final entry in _entries) {
      final h = ByteData(46);
      h.setUint32(0, 0x02014B50, Endian.little); // Central directory sig
      h.setUint16(4, 20, Endian.little); // version made by
      h.setUint16(6, 20, Endian.little); // version needed
      h.setUint16(8, 0x0800, Endian.little); // UTF-8 filename flag
      h.setUint16(10, entry.method, Endian.little);
      h.setUint16(12, 0, Endian.little);
      h.setUint16(14, 0x5421, Endian.little);
      h.setUint32(16, entry.crc32, Endian.little);
      h.setUint32(20, entry.compressedBytes.length, Endian.little);
      h.setUint32(24, entry.uncompressedSize, Endian.little);
      h.setUint16(28, entry.nameBytes.length, Endian.little);
      h.setUint16(30, 0, Endian.little); // extra len
      h.setUint16(32, 0, Endian.little); // comment len
      h.setUint16(34, 0, Endian.little); // disk number
      h.setUint16(36, 0, Endian.little); // internal attrs
      h.setUint32(38, 0, Endian.little); // external attrs
      h.setUint32(42, entry.localHeaderOffset, Endian.little);
      cd.add(h.buffer.asUint8List());
      cd.add(entry.nameBytes);
    }

    final cdBytes = cd.toBytes();
    final eocd = ByteData(22);
    eocd.setUint32(0, 0x06054B50, Endian.little); // EOCD sig
    eocd.setUint16(4, 0, Endian.little);
    eocd.setUint16(6, 0, Endian.little);
    eocd.setUint16(8, _entries.length, Endian.little);
    eocd.setUint16(10, _entries.length, Endian.little);
    eocd.setUint32(12, cdBytes.length, Endian.little);
    eocd.setUint32(16, cdStart, Endian.little);
    eocd.setUint16(20, 0, Endian.little);

    return (BytesBuilder(copy: false)
          ..add(_body.toBytes())
          ..add(cdBytes)
          ..add(eocd.buffer.asUint8List()))
        .toBytes();
  }
}

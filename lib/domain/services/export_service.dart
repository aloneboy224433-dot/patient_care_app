import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/models/vitals_model.dart';
import '../../data/models/meal_model.dart';
import '../../data/models/hygiene_model.dart';
import '../../data/models/toileting_model.dart';
import '../../data/models/exercise_model.dart';
import '../../data/models/audit_log_model.dart';

class ExportService {
  static Future<void> exportVitalsReport(List<VitalsModel> vitals) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Patient Vitals Report',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headers: [
                  'Date',
                  'Shift',
                  'BP',
                  'Pulse',
                  'Temp',
                  'SpO2',
                  'Insulin'
                ],
                data: vitals.map((v) => [
                  v.recordTime.split('T')[0],
                  v.shift,
                  '${v.bloodPressureSys ?? '-'}/${v.bloodPressureDia ?? '-'}',
                  v.pulse?.toString() ?? '-',
                  v.temperature?.toString() ?? '-',
                  v.spo2?.toString() ?? '-',
                  '${v.insulinDose?.toString() ?? '-'} ${v.insulinSite ?? ''}',
                ]).toList(),
              ),
            ],
          );
        },
      ),
    );

    await _saveAndSharePdf(pdf, 'vitals_report.pdf');
  }

  static Future<void> exportMealsReport(List<MealModel> meals) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Patient Meals Report',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headers: [
                  'Date',
                  'Type',
                  'Time',
                  'Food',
                  'Amount',
                  'Medication'
                ],
                data: meals.map((m) => [
                  m.mealDate,
                  m.mealType,
                  m.timeServed ?? '-',
                  m.foodDescription ?? '-',
                  m.amountEaten ?? '-',
                  m.medicationGiven ? 'Yes' : 'No',
                ]).toList(),
              ),
            ],
          );
        },
      ),
    );

    await _saveAndSharePdf(pdf, 'meals_report.pdf');
  }

  static Future<void> exportAuditReport(List<AuditLogModel> logs) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Audit Log Report',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headers: ['Timestamp', 'User', 'Action', 'Table', 'Record ID'],
                data: logs.map((l) => [
                  l.timestamp,
                  'User ${l.userId}',
                  l.action,
                  l.tableName ?? '-',
                  l.recordId?.toString() ?? '-',
                ]).toList(),
              ),
            ],
          );
        },
      ),
    );

    await _saveAndSharePdf(pdf, 'audit_report.pdf');
  }

  static Future<void> _saveAndSharePdf(pw.Document pdf, String filename) async {
    final bytes = await pdf.save();
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$filename');
    await file.writeAsBytes(bytes);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'Patient Care Report',
    );
  }
}

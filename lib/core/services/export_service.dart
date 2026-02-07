import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../features/analysis/logic/cost_calculator.dart';
import '../utils/currency_helper.dart';
import '../utils/date_formatter.dart';

/// Export service for generating PDF reports and CSV data
class ExportService {
  /// Generate PDF report with commute analysis
  Future<Uint8List> generatePdfReport({
    required String userName,
    required DateTime startDate,
    required DateTime endDate,
    required List<CostCalculationResult> results,
    required CommuteComparisonResult comparison,
    String? userCurrency,
  }) async {
    final pdf = pw.Document();

    // Load logo or use placeholder
    final logoData = await _loadAppLogo();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          // Header
          _buildHeader(logoData, userName, startDate, endDate),
          pw.SizedBox(height: 20),

          // Summary Section
          _buildSummarySection(comparison, userCurrency ?? 'USD'),
          pw.SizedBox(height: 20),

          // Detailed Breakdown
          _buildDetailedBreakdown(results, userCurrency ?? 'USD'),
          pw.SizedBox(height: 20),

          // Recommendations
          _buildRecommendations(comparison, userCurrency ?? 'USD'),

          pw.Spacer(),

          // Footer
          _buildFooter(),
        ],
      ),
    );

    return pdf.save();
  }

  /// Build PDF header
  pw.Widget _buildHeader(
    pw.ImageProvider? logo,
    String userName,
    DateTime startDate,
    DateTime endDate,
  ) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#00509D'),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      padding: const pw.EdgeInsets.all(16),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (logo != null)
                pw.Image(logo, width: 40, height: 40)
              else
                pw.Container(
                  width: 40,
                  height: 40,
                  color: PdfColors.white,
                ),
              pw.SizedBox(height: 8),
              pw.Text(
                'CommuteIQ Report',
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                userName,
                style: const pw.TextStyle(color: PdfColors.white, fontSize: 14),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                '${DateFormatter.formatDate(startDate)} - ${DateFormatter.formatDate(endDate)}',
                style: const pw.TextStyle(color: PdfColors.white, fontSize: 12),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Generated: ${DateFormatter.formatDateTime(DateTime.now())}',
                style: const pw.TextStyle(color: PdfColors.white, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build summary section
  pw.Widget _buildSummarySection(
    CommuteComparisonResult comparison,
    String currency,
  ) {
    final cheapest = comparison.cheapestOption;

    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColor.fromHex('#06D6A0'), width: 2),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      padding: const pw.EdgeInsets.all(16),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            '💡 Best Commute Option',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Mode: ${cheapest.vehicleName}'),
                  pw.Text('Route: ${cheapest.routeName}'),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Monthly: ${CurrencyHelper.format(cheapest.monthlyCost, currencyCode: currency)}',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#06D6A0'),
                    ),
                  ),
                  pw.Text(
                    'Yearly: ${CurrencyHelper.format(cheapest.yearlyCost, currencyCode: currency)}',
                  ),
                ],
              ),
            ],
          ),
          if (comparison.maxMonthlySavings > 0) ...[
            pw.SizedBox(height: 8),
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#E8F5E9'),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text(
                '💰 Potential Savings: ${CurrencyHelper.format(comparison.maxMonthlySavings, currencyCode: currency)}/month',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Build detailed breakdown table
  pw.Widget _buildDetailedBreakdown(
    List<CostCalculationResult> results,
    String currency,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Detailed Cost Breakdown',
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 12),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400),
          children: [
            // Header
            pw.TableRow(
              decoration: pw.BoxDecoration(color: PdfColor.fromHex('#F5F5F5')),
              children: [
                _buildTableCell('Mode', isHeader: true),
                _buildTableCell('Route', isHeader: true),
                _buildTableCell('Distance', isHeader: true),
                _buildTableCell('Daily', isHeader: true),
                _buildTableCell('Monthly', isHeader: true),
                _buildTableCell('Yearly', isHeader: true),
              ],
            ),
            // Data rows
            ...results.map((result) => pw.TableRow(
                  children: [
                    _buildTableCell(result.vehicleName),
                    _buildTableCell(result.routeName),
                    _buildTableCell(
                        '${result.distanceKm.toStringAsFixed(1)} km',),
                    _buildTableCell(
                      CurrencyHelper.format(result.dailyCost,
                          currencyCode: currency,),
                    ),
                    _buildTableCell(
                      CurrencyHelper.format(result.monthlyCost,
                          currencyCode: currency,),
                    ),
                    _buildTableCell(
                      CurrencyHelper.format(result.yearlyCost,
                          currencyCode: currency,),
                    ),
                  ],
                ),),
          ],
        ),
      ],
    );
  }

  /// Build recommendations section
  pw.Widget _buildRecommendations(
    CommuteComparisonResult comparison,
    String currency,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#F0F9FF'),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Recommendations',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            '• Switch to ${comparison.cheapestOption.vehicleName} for maximum savings',
          ),
          if (comparison.maxMonthlySavings > 0)
            pw.Text(
              '• Save up to ${CurrencyHelper.format(comparison.maxYearlySavings, currencyCode: currency)} per year',
            ),
          pw.Text(
            '• Track your commute regularly to optimize costs',
          ),
        ],
      ),
    );
  }

  /// Build table cell
  pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 10 : 9,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  /// Build footer
  pw.Widget _buildFooter() {
    return pw.Container(
      alignment: pw.Alignment.center,
      child: pw.Text(
        'Generated by CommuteIQ - AI Commute Cost Analyzer',
        style: const pw.TextStyle(color: PdfColors.grey, fontSize: 10),
      ),
    );
  }

  /// Load app logo
  Future<pw.ImageProvider?> _loadAppLogo() async {
    try {
      final data = await rootBundle.load('assets/icons/app_icon.png');
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (e) {
      return null; // Logo not found
    }
  }

  /// Generate CSV data export
  Future<String> generateCsvExport({
    required List<CostCalculationResult> results,
    String? currency,
  }) async {
    final rows = <List<String>>[
      // Header
      [
        'Vehicle',
        'Route',
        'Distance (km)',
        'Cost per km',
        'Daily Cost',
        'Monthly Cost',
        'Yearly Cost',
        'Work Days/Month',
        'Fixed Costs Daily',
      ],
      // Data
      ...results.map((result) => [
            result.vehicleName,
            result.routeName,
            result.distanceKm.toStringAsFixed(2),
            result.costPerKm.toStringAsFixed(2),
            result.dailyCost.toStringAsFixed(2),
            result.monthlyCost.toStringAsFixed(2),
            result.yearlyCost.toStringAsFixed(2),
            result.workDaysPerMonth.toString(),
            result.fixedCostsDaily.toStringAsFixed(2),
          ],),
    ];

    return const ListToCsvConverter().convert(rows);
  }

  /// Save and share PDF
  Future<void> sharePdfReport(Uint8List pdfData, String fileName) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName.pdf');
    await file.writeAsBytes(pdfData);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'CommuteIQ Report',
      text: 'Here is your commute cost analysis report.',
    );
  }

  /// Save and share CSV
  Future<void> shareCsvExport(String csvData, String fileName) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName.csv');
    await file.writeAsString(csvData);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'CommuteIQ Data Export',
      text: 'Here is your commute data export.',
    );
  }

  /// Print PDF report
  Future<void> printPdfReport(Uint8List pdfData) async {
    await Printing.layoutPdf(
      onLayout: (format) async => pdfData,
    );
  }
}

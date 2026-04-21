import 'package:flutter/material.dart' show BuildContext;
import 'package:flutter/services.dart';
import '../widgets/solarium_toast.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../features/mentor/domain/entities/santri_extensions.dart';
import '../../features/mentor/data/models/santri_model.dart';

class PdfGenerator {
  /// Generate and preview a PDF report for Admin Dashboard.
  static Future<void> generateAdminReport(
      {List<SantriModel>? santris,
      BuildContext? context,
      List<dynamic>? mentors}) async {
    final safeSantris = santris ?? const <SantriModel>[];
    final safeContext = context;
    final pdf = pw.Document();

    try {
      // Basic styling
      final titleStyle = pw.TextStyle(
        fontSize: 24,
        fontWeight: pw.FontWeight.bold,
        color: const PdfColor(0.1, 0.36, 0.12), // Equivalent to Deep Green
      );

      final normalStyle = pw.TextStyle(fontSize: 12);

      // Create PDF Content
      pdf.addPage(
        pw.MultiPage(
          pageTheme: pw.PageTheme(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(32),
          ),
          build:
              (pw.Context pdfContext) => [
                // Header
                pw.Header(
                  level: 0,
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('SMARTSANTREN', style: titleStyle),
                          pw.Text(
                            'Laporan Data Administratif Santri',
                            style: normalStyle.copyWith(
                              color: PdfColors.grey700,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'Dicetak pada: ${DateTime.now().toLocal().toString().split('.')[0]}',
                            style: pw.TextStyle(
                              fontSize: 10,
                              color: PdfColors.grey600,
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(
                        height: 50,
                        width: 50,
                        child: pw.Placeholder(), // Placeholder for Logo
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),

                // Summary Section
                pw.Text(
                  'Ringkasan Statistik',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSummaryBox(
                      'Total Santri Teregistrasi',
                      safeSantris.length.toString(),
                    ),
                    _buildSummaryBox(
                      'Rata-rata Progress',
                      '${_calculateAverageProgress(safeSantris)}%',
                    ),
                    _buildSummaryBox('Status Sistem', 'Online / Aktif'),
                  ],
                ),
                pw.SizedBox(height: 24),

                // Data Table
                pw.Text(
                  'Daftar Detail Santri',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.TableHelper.fromTextArray(
                  headers: [
                    'No',
                    'Nama Santri',
                    'ID / Referensi',
                    'Target Hafalan',
                    'Progress (%)',
                  ],
                  data: List<List<String>>.generate(safeSantris.length, (i) {
                    final s = safeSantris[i];
                    return [
                      (i + 1).toString(),
                      s.name,
                      s.id,
                      s.activeTarget,
                      (s.cumulativeProgress * 100).toStringAsFixed(0),
                    ];
                  }),
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                  headerDecoration: const pw.BoxDecoration(
                    color: PdfColor(0.1, 0.36, 0.12),
                  ),
                  cellHeight: 30,
                  cellAlignments: {
                    0: pw.Alignment.center,
                    1: pw.Alignment.centerLeft,
                    2: pw.Alignment.centerLeft,
                    3: pw.Alignment.centerLeft,
                    4: pw.Alignment.center,
                  },
                ),
              ],
        ),
      );

      // Print / Preview the Document natively depending on the platform
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name:
            'SmartSantren_Laporan_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      if (safeContext != null && safeContext.mounted) {
        HapticFeedback.mediumImpact();
        SolariumToast.showSuccess(
          safeContext,
          'Laporan berhasil diekspor',
          fromTop: true,
        );
      }
    } catch (e) {
      if (safeContext != null && safeContext.mounted) {
        SolariumToast.showError(
          safeContext,
          'Gagal mengekspor laporan: ${e.toString().split('\n').first}',
          fromTop: true,
        );
      }
    }
  }

  static pw.Widget _buildSummaryBox(String title, String value) {
    return pw.Container(
      width: 150,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  static String _calculateAverageProgress(List<SantriModel> santris) {
    if (santris.isEmpty) return '0';
    double total = 0.0;
    for (var s in santris) {
      total += s.cumulativeProgress;
    }
    return ((total / santris.length) * 100).toStringAsFixed(0);
  }

  /// Generate and preview a PDF report for Mentor (Rapor Ibadah bimbingan).
  static Future<void> generateMentorReport(
    List<SantriModel> santris,
    BuildContext context,
  ) async {
    final pdf = pw.Document();

    try {
      final titleStyle = pw.TextStyle(
        fontSize: 22,
        fontWeight: pw.FontWeight.bold,
        color: const PdfColor(0.1, 0.36, 0.12),
      );
      final normalStyle = pw.TextStyle(fontSize: 11);

      pdf.addPage(
        pw.MultiPage(
          pageTheme: pw.PageTheme(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(28),
          ),
          build: (pw.Context pdfContext) => [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('SMARTSANTREN', style: titleStyle),
                      pw.Text(
                        'Rapor Ibadah · Bimbingan Mentor',
                        style: normalStyle.copyWith(color: PdfColors.grey700),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Dicetak: ${DateTime.now().toLocal().toString().split('.')[0]}',
                        style: pw.TextStyle(
                          fontSize: 9,
                          color: PdfColors.grey600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              'Ringkasan',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryBox('Total Santri Bimbingan', santris.length.toString()),
                _buildSummaryBox('Rata-rata Progress Hafalan', '${_calculateAverageProgress(santris)}%'),
                _buildSummaryBox('Total Setoran', _totalSetoran(santris).toString()),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Text(
              'Detail per Santri',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: [
                'No',
                'Nama',
                'Target',
                'Progress (%)',
                'Setoran',
                'Sholat (%)',
                'Tadarus (%)',
              ],
              data: List<List<String>>.generate(santris.length, (i) {
                final s = santris[i];
                return [
                  (i + 1).toString(),
                  s.name,
                  s.activeTarget,
                  (s.cumulativeProgress * 100).toStringAsFixed(0),
                  s.history.length.toString(),
                  (s.sholatProgress * 100).toStringAsFixed(0),
                  (s.tadarusProgress * 100).toStringAsFixed(0),
                ];
              }),
              border: pw.TableBorder.all(color: PdfColors.grey300),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor(0.1, 0.36, 0.12),
              ),
              cellHeight: 28,
              cellAlignments: {
                for (int i = 0; i < 7; i++) i: pw.Alignment.center,
              },
            ),
          ],
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'SmartSantren_RaporMentor_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      if (context.mounted) {
        HapticFeedback.mediumImpact();
        SolariumToast.showSuccess(
          context,
          'Rapor berhasil diekspor',
          fromTop: true,
        );
      }
    } catch (e) {
      if (context.mounted) {
        SolariumToast.showError(
          context,
          'Gagal mengekspor rapor: ${e.toString().split('\n').first}',
          fromTop: true,
        );
      }
    }
  }

  static int _totalSetoran(List<SantriModel> santris) {
    return santris.fold<int>(0, (sum, s) => sum + s.history.length);
  }
}

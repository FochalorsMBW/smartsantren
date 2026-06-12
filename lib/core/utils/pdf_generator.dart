import 'package:flutter/foundation.dart' show visibleForTesting;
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
  static Future<void> generateAdminReport({
    List<SantriModel>? santris,
    BuildContext? context,
    List<dynamic>? mentors,
    String? pondokName,
    String? pondokAddress,
    String? pondokContact,
  }) async {
    final safeContext = context;
    try {
      final bytes = await buildAdminReportBytes(
        santris: santris,
        mentors: mentors,
        pondokName: pondokName,
        pondokAddress: pondokAddress,
        pondokContact: pondokContact,
      );

      await Printing.sharePdf(
        bytes: bytes,
        filename:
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

  @visibleForTesting
  static Future<Uint8List> buildAdminReportBytes({
    List<SantriModel>? santris,
    List<dynamic>? mentors,
    String? pondokName,
    String? pondokAddress,
    String? pondokContact,
    DateTime? generatedAt,
    bool loadLogo = true,
    bool loadFonts = true,
  }) async {
    final safeSantris = santris ?? const <SantriModel>[];
    final reportTheme = loadFonts ? await _loadReportTheme() : null;
    final pdf = _buildDocument(theme: reportTheme);
    final reportPondokName =
        _cleanReportValue(pondokName, fallback: 'SmartSantren')!;
    final reportAddress = _cleanReportValue(pondokAddress);
    final reportContact = _cleanReportValue(pondokContact);
    final printedAt = generatedAt ?? DateTime.now();

    final logoImage = loadLogo ? await _loadReportLogoImage() : null;

    final santrisWithSetoran =
        safeSantris.where((s) => s.history.isNotEmpty).toList();
    final santrisNeedSetoran =
        safeSantris.where((s) => s.history.isEmpty).toList();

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
          theme: reportTheme,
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
                        pw.Text(reportPondokName, style: titleStyle),
                        pw.Text(
                          'Laporan Admin SmartSantren',
                          style: normalStyle.copyWith(color: PdfColors.grey700),
                        ),
                        if (reportAddress != null)
                          pw.Text(
                            reportAddress,
                            style: pw.TextStyle(
                              fontSize: 10,
                              color: PdfColors.grey600,
                            ),
                          ),
                        if (reportContact != null)
                          pw.Text(
                            reportContact,
                            style: pw.TextStyle(
                              fontSize: 10,
                              color: PdfColors.grey600,
                            ),
                          ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Dicetak pada: ${printedAt.toLocal().toString().split('.')[0]}',
                          style: pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey600,
                          ),
                        ),
                      ],
                    ),
                    _buildReportLogo(logoImage),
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
                    'Total Santri',
                    safeSantris.length.toString(),
                    width: 115,
                  ),
                  _buildSummaryBox(
                    'Total Mentor',
                    (mentors ?? []).length.toString(),
                    width: 115,
                  ),
                  _buildSummaryBox(
                    'Rata-rata Hafalan',
                    '${_calculateAverageProgress(safeSantris)}%',
                    width: 115,
                  ),
                  _buildSummaryBox(
                    'Status Sistem',
                    'Online / Aktif',
                    width: 115,
                  ),
                ],
              ),
              pw.SizedBox(height: 24),

              // Monitoring Section
              pw.Text(
                'Monitoring Keterisian Setoran',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: const pw.BoxDecoration(
                            color: PdfColor(0.1, 0.36, 0.12),
                            borderRadius: pw.BorderRadius.all(
                              pw.Radius.circular(4),
                            ),
                          ),
                          child: pw.Text(
                            'Setoran Tercatat',
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        santrisWithSetoran.isEmpty
                            ? pw.Text(
                              'Belum ada santri dengan catatan setoran.',
                              style: pw.TextStyle(
                                fontSize: 10,
                                color: PdfColors.grey600,
                                fontStyle: pw.FontStyle.italic,
                              ),
                            )
                            : pw.TableHelper.fromTextArray(
                              headers: ['Nama', 'Setoran'],
                              data:
                                  santrisWithSetoran
                                      .map(
                                        (s) => [
                                          s.name,
                                          '${s.history.length} catatan',
                                        ],
                                      )
                                      .toList(),
                              border: pw.TableBorder.all(
                                color: PdfColors.grey300,
                              ),
                              headerStyle: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 8,
                              ),
                              cellStyle: const pw.TextStyle(fontSize: 8),
                              cellHeight: 18,
                            ),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 16),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: const pw.BoxDecoration(
                            color: PdfColor(0.6, 0.1, 0.1),
                            borderRadius: pw.BorderRadius.all(
                              pw.Radius.circular(4),
                            ),
                          ),
                          child: pw.Text(
                            'Perlu Kelengkapan Catatan',
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        santrisNeedSetoran.isEmpty
                            ? pw.Text(
                              'Semua santri sudah memiliki catatan setoran.',
                              style: pw.TextStyle(
                                fontSize: 10,
                                color: PdfColors.grey600,
                                fontStyle: pw.FontStyle.italic,
                              ),
                            )
                            : pw.TableHelper.fromTextArray(
                              headers: ['Nama', 'Status'],
                              data:
                                  santrisNeedSetoran
                                      .map((s) => [s.name, 'Belum ada catatan'])
                                      .toList(),
                              border: pw.TableBorder.all(
                                color: PdfColors.grey300,
                              ),
                              headerStyle: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 8,
                              ),
                              cellStyle: const pw.TextStyle(fontSize: 8),
                              cellHeight: 18,
                            ),
                      ],
                    ),
                  ),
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
                  'Status Catatan',
                ],
                data: List<List<String>>.generate(safeSantris.length, (i) {
                  final s = safeSantris[i];
                  return [
                    (i + 1).toString(),
                    s.name,
                    s.id,
                    s.activeTarget,
                    (s.cumulativeProgress * 100).toStringAsFixed(0),
                    _recordStatus(s),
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
                  5: pw.Alignment.center,
                },
              ),
            ],
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildSummaryBox(
    String title,
    String value, {
    double width = 150,
  }) {
    return pw.Container(
      width: width,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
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

  static String _recordStatus(SantriModel santri) {
    if (santri.history.isEmpty) return 'Belum ada catatan';
    return '${santri.history.length} setoran tercatat';
  }

  /// Generate and preview a PDF report for Mentor guidance records.
  static Future<void> generateMentorReport(
    List<SantriModel> santris,
    BuildContext context, {
    String? pondokName,
    String? pondokAddress,
    String? pondokContact,
  }) async {
    if (santris.isEmpty) {
      if (context.mounted) {
        SolariumToast.showInfo(
          context,
          'Belum ada santri bimbingan untuk diekspor.',
          fromTop: true,
        );
      }
      return;
    }

    try {
      final bytes = await buildMentorReportBytes(
        santris: santris,
        pondokName: pondokName,
        pondokAddress: pondokAddress,
        pondokContact: pondokContact,
      );

      await Printing.sharePdf(
        bytes: bytes,
        filename:
            'SmartSantren_LaporanMentor_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      if (context.mounted) {
        HapticFeedback.mediumImpact();
        SolariumToast.showSuccess(
          context,
          'Laporan berhasil diekspor',
          fromTop: true,
        );
      }
    } catch (e) {
      if (context.mounted) {
        SolariumToast.showError(
          context,
          'Gagal mengekspor laporan: ${e.toString().split('\n').first}',
          fromTop: true,
        );
      }
    }
  }

  @visibleForTesting
  static Future<Uint8List> buildMentorReportBytes({
    required List<SantriModel> santris,
    String? pondokName,
    String? pondokAddress,
    String? pondokContact,
    DateTime? generatedAt,
    bool loadLogo = true,
    bool loadFonts = true,
  }) async {
    final reportTheme = loadFonts ? await _loadReportTheme() : null;
    final pdf = _buildDocument(theme: reportTheme);
    final reportPondokName =
        _cleanReportValue(pondokName, fallback: 'SmartSantren')!;
    final reportAddress = _cleanReportValue(pondokAddress);
    final reportContact = _cleanReportValue(pondokContact);
    final printedAt = generatedAt ?? DateTime.now();
    final logoImage = loadLogo ? await _loadReportLogoImage() : null;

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
          theme: reportTheme,
        ),
        build:
            (pw.Context pdfContext) => [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(reportPondokName, style: titleStyle),
                        pw.Text(
                          'Laporan Bimbingan Mentor',
                          style: normalStyle.copyWith(color: PdfColors.grey700),
                        ),
                        if (reportAddress != null)
                          pw.Text(
                            reportAddress,
                            style: pw.TextStyle(
                              fontSize: 9,
                              color: PdfColors.grey600,
                            ),
                          ),
                        if (reportContact != null)
                          pw.Text(
                            reportContact,
                            style: pw.TextStyle(
                              fontSize: 9,
                              color: PdfColors.grey600,
                            ),
                          ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Dicetak: ${printedAt.toLocal().toString().split('.')[0]}',
                          style: pw.TextStyle(
                            fontSize: 9,
                            color: PdfColors.grey600,
                          ),
                        ),
                      ],
                    ),
                    _buildReportLogo(logoImage, size: 46),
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
                  _buildSummaryBox(
                    'Total Santri Bimbingan',
                    santris.length.toString(),
                  ),
                  _buildSummaryBox(
                    'Rata-rata Hafalan',
                    '${_calculateAverageProgress(santris)}%',
                  ),
                  _buildSummaryBox(
                    'Total Setoran',
                    _totalSetoran(santris).toString(),
                  ),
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
                  'Keterisian Sholat (%)',
                  'Keterisian Tilawah (%)',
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

    return pdf.save();
  }

  static int _totalSetoran(List<SantriModel> santris) {
    return santris.fold<int>(0, (sum, s) => sum + s.history.length);
  }

  static Future<pw.MemoryImage?> _loadReportLogoImage() async {
    try {
      final logoBytes = await rootBundle.load(
        'assets/branding/smartsantren-logo-mark.png',
      );
      return pw.MemoryImage(
        logoBytes.buffer.asUint8List(
          logoBytes.offsetInBytes,
          logoBytes.lengthInBytes,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  static pw.Document _buildDocument({pw.ThemeData? theme}) {
    if (theme == null) return pw.Document();
    return pw.Document(theme: theme);
  }

  static Future<pw.ThemeData?> _loadReportTheme() async {
    try {
      final regular = await rootBundle.load('assets/fonts/roboto-regular.ttf');
      final bold = await rootBundle.load('assets/fonts/roboto-bold.ttf');
      final italic = await rootBundle.load('assets/fonts/roboto-italic.ttf');
      return pw.ThemeData.withFont(
        base: pw.Font.ttf(regular),
        bold: pw.Font.ttf(bold),
        italic: pw.Font.ttf(italic),
      );
    } catch (_) {
      return null;
    }
  }

  static pw.Widget _buildReportLogo(
    pw.MemoryImage? logoImage, {
    double size = 54,
  }) {
    if (logoImage != null) {
      return pw.Image(logoImage, height: size, width: size);
    }
    return pw.Container(
      height: size,
      width: size,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
      ),
      child: pw.Text(
        'SS',
        style: pw.TextStyle(
          fontSize: size * 0.3,
          fontWeight: pw.FontWeight.bold,
          color: const PdfColor(0.1, 0.36, 0.12),
        ),
      ),
    );
  }

  @visibleForTesting
  static String? cleanReportValueForTest(String? value, {String? fallback}) {
    return _cleanReportValue(value, fallback: fallback);
  }

  static String? _cleanReportValue(String? value, {String? fallback}) {
    final normalized = value?.trim();
    if (normalized == null ||
        normalized.isEmpty ||
        normalized.toLowerCase() == 'belum diisi') {
      return fallback;
    }
    return normalized;
  }
}

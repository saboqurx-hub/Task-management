import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import '../../providers/task_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/admin_bottom_nav_bar.dart';
import '../../services/api_service.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);

    final totalTasks = taskProvider.tasks.length;
    final completedTasks = taskProvider.tasks.where((t) => t.isCompleted).length;
    final pendingTasks = totalTasks - completedTasks;
    final completionRate = totalTasks > 0 ? (completedTasks / totalTasks * 100) : 0.0;
    final totalUsers = userProvider.totalUsers;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Reports & Statistics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Export PDF',
            onPressed: () => _exportToPDF(context, taskProvider, userProvider),
          ),
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Export CSV',
            onPressed: () => _exportToCSV(context, taskProvider),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Statistics Overview',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF424242),
                ),
              ),
              const SizedBox(height: 24),
              // Chart-like cards
              _buildStatCard(
                context,
                'Total Users',
                totalUsers.toString(),
                Icons.people,
                const Color(0xFF2196F3),
              ),
              const SizedBox(height: 16),
              _buildStatCard(
                context,
                'Total Tasks',
                totalTasks.toString(),
                Icons.task,
                const Color(0xFF4CAF50),
              ),
              const SizedBox(height: 16),
              _buildStatCard(
                context,
                'Completed Tasks',
                completedTasks.toString(),
                Icons.check_circle,
                const Color(0xFF8BC34A),
              ),
              const SizedBox(height: 16),
              _buildStatCard(
                context,
                'Pending Tasks',
                pendingTasks.toString(),
                Icons.pending,
                const Color(0xFFFF9800),
              ),
              const SizedBox(height: 32),
              // Progress indicator
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Completion Rate',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF424242),
                        ),
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: completionRate / 100,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF4CAF50),
                        ),
                        minHeight: 12,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${completionRate.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF424242),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Mock Chart
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tasks Over Time',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF424242),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 200,
                        child: CustomPaint(
                          painter: ChartPainter(
                            completed: completedTasks.toDouble(),
                            pending: pendingTasks.toDouble(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Category distribution
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Category Distribution',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF424242),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...['Faculty', 'Work', 'Course', 'Design'].map((category) {
                        final count = taskProvider.tasks
                            .where((t) => t.category == category)
                            .length;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                category,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF424242),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2196F3).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  count.toString(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2196F3),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AdminBottomNavBar(currentIndex: 3),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF424242),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _exportToCSV(BuildContext context, TaskProvider taskProvider) {
    if (taskProvider.tasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No tasks to export'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Generate CSV content
    StringBuffer csv = StringBuffer();
    
    // CSV Header
    csv.writeln('ID,Title,Description,Date,Start Time,End Time,Category,Status,User ID');
    
    // CSV Rows
    for (var task in taskProvider.tasks) {
      csv.writeln([
        task.id,
        _escapeCsvField(task.title),
        _escapeCsvField(task.description),
        '${task.date.year}-${task.date.month.toString().padLeft(2, '0')}-${task.date.day.toString().padLeft(2, '0')}',
        task.startTime,
        task.endTime,
        _escapeCsvField(task.category),
        task.isCompleted ? 'Completed' : 'Pending',
        task.userId,
      ].join(','));
    }
    
    // Copy to clipboard
    Clipboard.setData(ClipboardData(text: csv.toString()));
    
    // Show success message with option to view
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('CSV Export'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('CSV data has been copied to your clipboard!'),
            const SizedBox(height: 16),
            const Text(
              'You can paste it into:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('• Excel or Google Sheets'),
            const Text('• Notepad or any text editor'),
            const Text('• Save as .csv file'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showCSVPreview(context, csv.toString());
                },
                child: const Text('View CSV Data'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _escapeCsvField(String? field) {
    if (field == null || field.isEmpty) return '';
    // Escape quotes and wrap in quotes if contains comma, quote, or newline
    if (field.contains(',') || field.contains('"') || field.contains('\n')) {
      return '"${field.replaceAll('"', '""')}"';
    }
    return field;
  }

  void _showCSVPreview(BuildContext context, String csvData) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('CSV Export Data'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              csvData,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: csvData));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('CSV data copied to clipboard again'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Copy Again'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportToPDF(
    BuildContext context,
    TaskProvider taskProvider,
    UserProvider userProvider,
  ) async {
    if (taskProvider.tasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No tasks to export'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final totalTasks = taskProvider.tasks.length;
      final completedTasks = taskProvider.tasks.where((t) => t.isCompleted).length;
      final pendingTasks = totalTasks - completedTasks;
      final completionRate = totalTasks > 0 ? (completedTasks / totalTasks * 100) : 0.0;
      final totalUsers = userProvider.totalUsers;

      // Create PDF document
      final pdf = pw.Document();

      // Add page
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return [
              // Header
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Tasks Management System',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'Report',
                      style: pw.TextStyle(
                        fontSize: 18,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Generated on: ${DateTime.now().toString().substring(0, 19)}',
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
              ),
              pw.SizedBox(height: 30),

              // Statistics Section
              pw.Text(
                'Statistics Overview',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 15),
              pw.Table(
                columnWidths: {
                  0: const pw.FlexColumnWidth(1),
                  1: const pw.FlexColumnWidth(1),
                  2: const pw.FlexColumnWidth(1),
                  3: const pw.FlexColumnWidth(1),
                  4: const pw.FlexColumnWidth(1),
                },
                children: [
                  pw.TableRow(
                    children: [
                      _buildStatCell('Total Users', totalUsers.toString(), PdfColors.blue),
                      _buildStatCell('Total Tasks', totalTasks.toString(), PdfColors.green),
                      _buildStatCell('Completed', completedTasks.toString(), PdfColors.green700),
                      _buildStatCell('Pending', pendingTasks.toString(), PdfColors.orange),
                      _buildStatCell('Completion Rate', '${completionRate.toStringAsFixed(1)}%', PdfColors.blue700),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 30),

              // Tasks Table
              pw.Text(
                'Tasks Details',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 15),
              pw.Table(
                border: pw.TableBorder.all(),
                columnWidths: {
                  0: const pw.FlexColumnWidth(0.5),
                  1: const pw.FlexColumnWidth(2),
                  2: const pw.FlexColumnWidth(2),
                  3: const pw.FlexColumnWidth(1),
                  4: const pw.FlexColumnWidth(1),
                  5: const pw.FlexColumnWidth(1),
                  6: const pw.FlexColumnWidth(1),
                  7: const pw.FlexColumnWidth(1),
                },
                children: [
                  // Header row
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      _buildTableCell('ID', isHeader: true),
                      _buildTableCell('Title', isHeader: true),
                      _buildTableCell('Description', isHeader: true),
                      _buildTableCell('Date', isHeader: true),
                      _buildTableCell('Start', isHeader: true),
                      _buildTableCell('End', isHeader: true),
                      _buildTableCell('Category', isHeader: true),
                      _buildTableCell('Status', isHeader: true),
                    ],
                  ),
                  // Data rows
                  ...taskProvider.tasks.map((task) {
                    return pw.TableRow(
                      children: [
                        _buildTableCell(task.id),
                        _buildTableCell(task.title),
                        _buildTableCell(task.description.length > 30 
                            ? '${task.description.substring(0, 30)}...' 
                            : task.description),
                        _buildTableCell('${task.date.year}-${task.date.month.toString().padLeft(2, '0')}-${task.date.day.toString().padLeft(2, '0')}'),
                        _buildTableCell(task.startTime),
                        _buildTableCell(task.endTime),
                        _buildTableCell(task.category),
                        _buildTableCell(
                          task.isCompleted ? 'Completed' : 'Pending',
                          color: task.isCompleted ? PdfColors.green700 : PdfColors.orange,
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),
            ];
          },
        ),
      );

      // Save and share PDF
      final bytes = await pdf.save();
      
      // Close loading dialog
      if (context.mounted) {
        Navigator.pop(context);
      }

      // Show options dialog
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('PDF Export'),
            content: const Text('PDF generated successfully! Choose an action:'),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  // Save to file and share
                  final directory = await getApplicationDocumentsDirectory();
                  final file = File('${directory.path}/tasks_report_${DateTime.now().millisecondsSinceEpoch}.pdf');
                  await file.writeAsBytes(bytes);
                  await Share.shareXFiles(
                    [XFile(file.path)],
                    text: 'Tasks Report PDF',
                  );
                },
                child: const Text('Share'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  // Print or preview
                  await Printing.layoutPdf(
                    onLayout: (PdfPageFormat format) async => bytes,
                  );
                },
                child: const Text('Print/Preview'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (context.mounted) {
        Navigator.pop(context);
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  pw.Widget _buildStatCell(String label, String value, PdfColor color) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      margin: const pw.EdgeInsets.all(5),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildTableCell(String text, {bool isHeader = false, PdfColor? color}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 10 : 8,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color ?? (isHeader ? PdfColors.white : PdfColors.black),
        ),
      ),
    );
  }
}

// Simple chart painter
class ChartPainter extends CustomPainter {
  final double completed;
  final double pending;

  ChartPainter({required this.completed, required this.pending});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final total = completed + pending;

    if (total == 0) {
      // Draw empty state
      paint.color = Colors.grey.shade300;
      canvas.drawRect(
        Rect.fromLTWH(0, size.height * 0.5, size.width, 40),
        paint,
      );
      return;
    }

    final completedWidth = (completed / total) * size.width;
    final pendingWidth = (pending / total) * size.width;

    // Draw completed bar
    paint.color = const Color(0xFF4CAF50);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.4, completedWidth, 40),
      paint,
    );

    // Draw pending bar
    paint.color = const Color(0xFFFF9800);
    canvas.drawRect(
      Rect.fromLTWH(completedWidth, size.height * 0.4, pendingWidth, 40),
      paint,
    );

    // Draw labels
    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    if (completedWidth > 50) {
      textPainter.text = const TextSpan(
        text: 'Completed',
        style: TextStyle(color: Colors.white, fontSize: 12),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(completedWidth / 2 - textPainter.width / 2, size.height * 0.4 + 12),
      );
    }

    if (pendingWidth > 50) {
      textPainter.text = const TextSpan(
        text: 'Pending',
        style: TextStyle(color: Colors.white, fontSize: 12),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(completedWidth + pendingWidth / 2 - textPainter.width / 2, size.height * 0.4 + 12),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

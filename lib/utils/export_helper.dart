// lib/utils/export_helper.dart

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart'; // For Clipboard
import 'package:flutter/material.dart'; // For Colors in toast (used by Fluttertoast)
import 'package:fluttertoast/fluttertoast.dart'; // For showing toasts
import 'package:excel/excel.dart'; // Corrected import alias
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'dart:io' show File, Platform, Directory;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'dart:convert';
import 'dart:html' as html; // Web-only for downloading

class ExportHelper {
  // --- Private Helper Methods ---

  static Future<bool> _requestPermission() async {
    if (kIsWeb) return true; // No permission needed on web

    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      if (status.isGranted) {
        return true;
      } else if (status.isPermanentlyDenied) {
        openAppSettings();
        _showToast(
          "Storage permission permanently denied. Please enable it in app settings.",
        );
        return false;
      } else {
        _showToast("Storage permission denied. Cannot save file.");
        return false;
      }
    } else if (Platform.isIOS) {
      return true;
    }

    return true;
  }

  static Future<String?> _getDownloadPath() async {
    if (kIsWeb) return null;

    Directory? directory;
    if (Platform.isAndroid) {
      directory = await getExternalStorageDirectory();
      return directory?.path;
    } else if (Platform.isIOS) {
      directory = await getApplicationDocumentsDirectory();
      return directory.path;
    }
    return null;
  }

  static void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.black54,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  // --- Public Export Methods ---

  static Future<void> exportToCsv(
    List<List<dynamic>> data,
    String fileName,
  ) async {
    if (kIsWeb) {
      try {
        final List<List<String>> stringData = data
            .map((row) => row.map((cell) => cell.toString()).toList())
            .toList();
        final String csv = const ListToCsvConverter().convert(stringData);
        final bytes = utf8.encode(csv);
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", "$fileName.csv")
          ..click();
        html.Url.revokeObjectUrl(url);
        _showToast("CSV downloaded");
      } catch (e) {
        _showToast("Failed to export CSV on web: ${e.toString()}");
      }
      return;
    }

    if (!await _requestPermission()) return;

    final String? directory = await _getDownloadPath();
    if (directory == null) {
      _showToast("Could not find a suitable directory to save the file.");
      return;
    }

    final String path = '$directory/$fileName.csv';
    final File file = File(path);

    try {
      final List<List<String>> stringData = data
          .map((row) => row.map((cell) => cell.toString()).toList())
          .toList();
      final String csv = const ListToCsvConverter().convert(stringData);
      await file.writeAsString(csv);
      _showToast("CSV saved to $path");
    } catch (e) {
      _showToast("Failed to save CSV: ${e.toString()}");
      print("Error saving CSV: $e");
    }
  }

  static Future<void> exportToExcel(
    List<List<dynamic>> data,
    String fileName,
  ) async {
    if (kIsWeb) {
      try {
        final excel = Excel.createExcel();
        final sheetObject = excel[excel.getDefaultSheet()!];

        for (int rowIndex = 0; rowIndex < data.length; rowIndex++) {
          final row = data[rowIndex];
          for (int colIndex = 0; colIndex < row.length; colIndex++) {
            sheetObject
                .cell(
                  CellIndex.indexByColumnRow(
                    columnIndex: colIndex,
                    rowIndex: rowIndex,
                  ),
                )
                .value = TextCellValue(
              row[colIndex].toString(),
            );
          }
        }

        final List<int>? excelBytes = excel.encode();
        if (excelBytes != null) {
          final blob = html.Blob([excelBytes]);
          final url = html.Url.createObjectUrlFromBlob(blob);
          final anchor = html.AnchorElement(href: url)
            ..setAttribute("download", "$fileName.xlsx")
            ..click();
          html.Url.revokeObjectUrl(url);
          _showToast("Excel downloaded");
        } else {
          _showToast("Failed to encode Excel data.");
        }
      } catch (e) {
        _showToast("Failed to export Excel on web: ${e.toString()}");
      }
      return;
    }

    if (!await _requestPermission()) return;

    final String? directory = await _getDownloadPath();
    if (directory == null) {
      _showToast("Could not find a suitable directory to save the file.");
      return;
    }

    final String path = '$directory/$fileName.xlsx';
    final File file = File(path);

    try {
      final excel = Excel.createExcel();
      final sheetObject = excel[excel.getDefaultSheet()!];

      for (int rowIndex = 0; rowIndex < data.length; rowIndex++) {
        final row = data[rowIndex];
        for (int colIndex = 0; colIndex < row.length; colIndex++) {
          sheetObject
              .cell(
                CellIndex.indexByColumnRow(
                  columnIndex: colIndex,
                  rowIndex: rowIndex,
                ),
              )
              .value = TextCellValue(
            row[colIndex].toString(),
          );
        }
      }

      final List<int>? excelBytes = excel.encode();
      if (excelBytes != null) {
        await file.writeAsBytes(excelBytes);
        _showToast("Excel saved to $path");
      } else {
        _showToast("Failed to encode Excel data.");
      }
    } catch (e) {
      _showToast("Failed to save Excel: ${e.toString()}");
      print("Error saving Excel: $e");
    }
  }

  static Future<void> exportToPdf(
    List<List<dynamic>> data,
    String fileName,
  ) async {
    if (kIsWeb) {
      try {
        final pdf = pw.Document();

        if (data.isEmpty) {
          _showToast("No data to export to PDF.");
          return;
        }

        final List<String> headers = data.first
            .map((e) => e.toString())
            .toList();
        final List<List<String>> rows = data
            .skip(1)
            .toList()
            .map((row) => row.map((cell) => cell.toString()).toList())
            .toList();

        pdf.addPage(
          pw.MultiPage(
            pageFormat: PdfPageFormat.a4,
            build: (pw.Context context) {
              return [
                pw.Center(
                  child: pw.Text(
                    '$fileName Report',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Table.fromTextArray(
                  headers: headers,
                  data: rows,
                  border: pw.TableBorder.all(color: PdfColors.black),
                  headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                  headerDecoration: const pw.BoxDecoration(
                    color: PdfColors.blue700,
                  ),
                  cellAlignment: pw.Alignment.centerLeft,
                  cellPadding: const pw.EdgeInsets.all(5),
                  columnWidths: {
                    0: const pw.FixedColumnWidth(0.5),
                    1: const pw.FixedColumnWidth(2.0),
                    2: const pw.FixedColumnWidth(1.0),
                    3: const pw.FixedColumnWidth(0.8),
                    4: const pw.FixedColumnWidth(2.0),
                  },
                ),
              ];
            },
          ),
        );

        final Uint8List bytes = await pdf.save();
        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute("download", "$fileName.pdf")
          ..click();
        html.Url.revokeObjectUrl(url);
        _showToast("PDF downloaded");
      } catch (e) {
        _showToast("Failed to export PDF on web: ${e.toString()}");
      }
      return;
    }

    if (!await _requestPermission()) return;

    final String? directory = await _getDownloadPath();
    if (directory == null) {
      _showToast("Could not find a suitable directory to save the file.");
      return;
    }

    final String path = '$directory/$fileName.pdf';
    final File file = File(path);

    try {
      final pdf = pw.Document();

      if (data.isEmpty) {
        _showToast("No data to export to PDF.");
        return;
      }

      final List<String> headers = data.first.map((e) => e.toString()).toList();
      final List<List<String>> rows = data
          .skip(1)
          .toList()
          .map((row) => row.map((cell) => cell.toString()).toList())
          .toList();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              pw.Center(
                child: pw.Text(
                  '$fileName Report',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headers: headers,
                data: rows,
                border: pw.TableBorder.all(color: PdfColors.black),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.blue700,
                ),
                cellAlignment: pw.Alignment.centerLeft,
                cellPadding: const pw.EdgeInsets.all(5),
                columnWidths: {
                  0: const pw.FixedColumnWidth(0.5),
                  1: const pw.FixedColumnWidth(2.0),
                  2: const pw.FixedColumnWidth(1.0),
                  3: const pw.FixedColumnWidth(0.8),
                  4: const pw.FixedColumnWidth(2.0),
                },
              ),
            ];
          },
        ),
      );

      await file.writeAsBytes(await pdf.save());
      _showToast("PDF saved to $path");
    } catch (e) {
      _showToast("Failed to save PDF: ${e.toString()}");
      print("Error saving PDF: $e");
    }
  }

  static Future<void> copyToClipboard(List<List<dynamic>> data) async {
    String formattedData = data
        .map((row) => row.map((cell) => cell.toString()).join('\t'))
        .join('\n');
    await Clipboard.setData(ClipboardData(text: formattedData));
    _showToast("Data copied to clipboard.");
  }
}

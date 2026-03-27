import 'dart:io';

import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../models/transaction_model.dart';

class ExportService {
  Future<File> exportToCSV(List<TransactionModel> transactions) async {
    try {
      final List<List<dynamic>> rows = [];

      rows.add(['Date', 'Type', 'Category', 'Description', 'Amount']);

      final dateFormat = DateFormat('yyyy-MM-dd');

      for (final transaction in transactions) {
        rows.add([
          dateFormat.format(transaction.date),
          transaction.type == TransactionType.income ? 'Income' : 'Expense',
          transaction.categoryName,
          transaction.description,
          transaction.amount.toStringAsFixed(2),
        ]);
      }

      final String csvData = const ListToCsvConverter().convert(rows);

      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filePath = '${directory.path}/finanzapp_export_$timestamp.csv';

      final file = File(filePath);
      await file.writeAsString(csvData);

      return file;
    } catch (e) {
      throw Exception('Error al exportar a CSV: $e');
    }
  }
}

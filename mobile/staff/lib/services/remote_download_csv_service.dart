import 'dart:typed_data';
import 'package:csv/csv.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:yaspo_staff/abstract/download_csv_service.dart';

class RemoteCsvDownloadService extends DownloadCsvService {
  @override
  String convertToCSV(List<List<dynamic>> data) {
    return const ListToCsvConverter().convert(data);
  }

  @override
  Future<void> downloadCSV({
    required String fileName,
    required List<List<dynamic>> rows,
  }) async {

    final csvData = convertToCSV(rows);
    final bytes = Uint8List.fromList(csvData.codeUnits);

    final params = SaveFileDialogParams(
      data: bytes,
      fileName: "$fileName.csv",
    );

    await FlutterFileDialog.saveFile(params: params);
  }
}

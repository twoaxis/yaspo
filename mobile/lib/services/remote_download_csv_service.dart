import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:yaspo_mobile/abstract/download_csv_service.dart';

class RemoteCsvDownloadService extends DownloadCsvService {
  @override
  String convertToCSV(List<List<dynamic>> data) {
    return const ListToCsvConverter().convert(data);
  }

  @override
  Future<void> downloadCSV(String fileName, List<List<dynamic>> rows) async {
    var csvData = convertToCSV(rows);
    var bytes = Uint8List.fromList(csvData.codeUnits);

    var params = SaveFileDialogParams(data: bytes, fileName: "$fileName.csv");

    await FlutterFileDialog.saveFile(params: params);
  }
}

abstract class DownloadCsvService {
  String convertToCSV(List<List<dynamic>> data);

  Future<void> downloadCSV({required String fileName, required List<List<dynamic>> rows});
}

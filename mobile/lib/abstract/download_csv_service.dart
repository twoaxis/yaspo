abstract class DownloadCsvService {
  String convertToCSV(List<List<dynamic>> data);

  Future<void> downloadCSV(String fileName, List<List<dynamic>> rows);
}

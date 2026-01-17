abstract class DownloadCsvService {
  String convertToCSV(List<List<dynamic>> data);

  Future<bool> downloadCSV(String fileName, List<List<dynamic>> rows);
}

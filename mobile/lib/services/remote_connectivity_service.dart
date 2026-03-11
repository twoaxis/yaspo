import 'dart:io';
import 'package:yaspo_mobile/abstract/connectivity_service.dart';

class RemoteConnectivityService extends ConnectivityBaseService {
  @override
  Future<bool> hasInternet() async {
    try {
      var result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }
}

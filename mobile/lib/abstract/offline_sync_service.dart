import 'package:yaspo_mobile/model/offline_sync/offline_sync_request.dart';

abstract class OfflineSyncService {
  Stream<void> get onSyncComplete;

  Future<void> enqueueRequest(OfflineSyncRequest request);

  void onInternetConnected();
}

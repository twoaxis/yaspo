import 'dart:async';
import 'package:mockito/mockito.dart';
import 'package:yaspo_mobile/abstract/offline_sync_service.dart';
import 'package:yaspo_mobile/model/offline_sync/offline_sync_request.dart';

class MockOfflineSyncService extends Mock implements OfflineSyncService {
  @override
  Stream<void> get onSyncComplete => StreamController<void>.broadcast().stream;

  @override
  Future<void> enqueueRequest(OfflineSyncRequest? request) async {
    return;
  }

  @override
  void onInternetConnected() {
    return;
  }
}

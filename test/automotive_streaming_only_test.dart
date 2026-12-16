import 'package:absorb/services/api_service.dart';
import 'package:absorb/services/download_service.dart';
import 'package:absorb/services/player_settings.dart';
import 'package:absorb/utils/app_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'restored download preferences cannot start RoadShelf transfers',
    () async {
      SharedPreferences.setMockInitialValues({});
      // BackupService writes these same settings. Seed only the two fields
      // needed by this test, without restoring accounts or contacting a server.
      await PlayerSettings.setQueueAutoDownload(true);
      await PlayerSettings.setAutoDownloadOnStream(true);
      expect(await PlayerSettings.getQueueAutoDownload(), isTrue);
      expect(await PlayerSettings.getAutoDownloadOnStream(), isTrue);

      final api = ApiService(
        baseUrl: 'https://offline.example',
        token: 'unused-test-token',
        httpClient: MockClient((_) => throw StateError('Unexpected HTTP call')),
      );
      final downloads = DownloadService();

      final result = await downloads.downloadItem(
        api: api,
        itemId: 'book',
        title: 'Book',
        automatic: true,
      );
      expect(result, 'New downloads are unavailable in RoadShelf.');
      await downloads.enqueueBackgroundDownload(
        api: api,
        itemId: 'episode',
        title: 'Episode',
      );

      expect(downloads.isDownloading('book'), isFalse);
      expect(downloads.isDownloading('episode'), isFalse);
    },
    skip: !AppPlatform.isAutomotive,
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:nipaplay/media_server/media_server_facade.dart';

void main() {
  test('MediaServerFacade 解析 jellyfin/emby 路径', () {
    expect(
      MediaServerFacade.kindForPath('jellyfin://abc-123'),
      MediaServerKind.jellyfin,
    );
    expect(
      MediaServerFacade.itemIdForPath('jellyfin://abc-123'),
      'abc-123',
    );
    expect(
      MediaServerFacade.kindForPath('emby://xyz'),
      MediaServerKind.emby,
    );
    expect(MediaServerFacade.isServerStreamingPath('/local/video.mkv'), isFalse);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:nipaplay/player_menu/player_menu_models.dart';
import 'package:nipaplay/player_menu/player_menu_pane_controllers.dart';

void main() {
  test('PlayerMenuPaneControllerFactory 覆盖全部 PaneId', () {
    for (final paneId in PlayerMenuPaneId.values) {
      expect(
        PlayerMenuPaneControllerFactory.supports(paneId),
        isTrue,
        reason: '缺少 $paneId 的 PaneController',
      );
    }
  });
}

using Toybox.WatchUi as Ui;
import Toybox.Lang;

class SettingsMenuController extends Ui.Menu2InputDelegate {

    private var _state as AppState;
    private var _overlay as LoadingOverlayController;
    
    function initialize(state as AppState) {
        Ui.Menu2InputDelegate.initialize();

        _state = state;
        _overlay = new LoadingOverlayController(
            new Ui.ProgressBar("Fetching configuration", null)
        );
    }

    function onSelect(item as Ui.MenuItem) as Void {
        var id = item.getId();

        if (id == :Playback) {
            // (speed, quality, autoplay)
        } else if (id == :Resources) {
            Ui.pushView(
                new ResourcesMenuView(_state),
                new ResourcesMenuController(_state.getTrackCount()),
                Ui.SLIDE_IMMEDIATE
            );
        } else if (id == :RefreshConfig) {
            _overlay.begin(:RemoteConfig, "Refreshing configuration");
            $.am().configuration().fetchRemoteConfig(method(:onRemoteConfigLoaded));
        } else if (id == :Donate) {
            // triggers browser to open to donation page
        }
    }

    function onRemoteConfigLoaded(
        snapshot as RemoteConfigSnapshot?,
        error as String?
    ) as Void {
        _overlay.end(:RemoteConfig);

        if (error != null) {
            $.am().logger().warn("[Settings] Remote config refresh failed", {
                "error" => error
            });
            MessageUtils.show("Refresh failed", error);
            return;
        }

        $.am().logger().info("[Settings] Remote config refreshed", {
            "configVersion" => snapshot == null ? null : snapshot.getConfigVersion()
        });
        var activeVersion = $.am().configuration().getActiveConfigVersion();
        var message = activeVersion == null
            ? "No active configuration"
            : "Active " + activeVersion;
        MessageUtils.show("Config refreshed", message);
    }
}
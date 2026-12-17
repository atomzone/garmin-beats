using Toybox.Application as App;
using Toybox.Media as Media;
using Toybox.WatchUi as Ui;
using Toybox.Communications as Comm;

import Toybox.Lang;

var _am as ApplicationManager?;

class AppEntry extends App.AudioContentProviderApp {

    private var _state as AppState;
    private var _syncDelegate as SyncManager?;

    function initialize() {
        App.AudioContentProviderApp.initialize();

        am();
        _state = new AppState();
    }

    function getContentDelegate(playlistId as App.PersistableType) as Media.ContentDelegate {

        var playerPlaylist = PlayerPlaylist.load(playlistId as String?);

        if (playerPlaylist == null) {
            // Can we relaunch the app in another mode o.O
            // https://developer.garmin.com/connect-iq/api-docs/Toybox/System/Intent.html
            return new EmptyContentDelegate();
        }

        $.am().logger().info("[AppEntry.getContentDelegate]", {
            "assets" => playerPlaylist.getAssetCount(),
            "playlist" => playerPlaylist.getPlaylistId(),
            "index" => playerPlaylist.getCurrentTrackIndex(),
            "position" => playerPlaylist.getCurrentTrackPosition()
        });

        var session = new PlaybackSession(playerPlaylist);

        return new PlaybackProvider(playerPlaylist, session);
    }

    // the system asks for the delegate per callback; onStopSync must reach the one running the sync
    function getSyncDelegate() as Comm.SyncDelegate? {
        if (_syncDelegate == null) {
            _syncDelegate = new SyncManager();
        }

        return _syncDelegate;
    }

    function getPlaybackConfigurationView() as [Ui.Views] or [Ui.Views, Ui.InputDelegates] {
        return getSyncConfigurationView();
    }

    function getSyncConfigurationView() as [Ui.Views] or [Ui.Views, Ui.InputDelegates] {
        return [ new MainMenuView(_state), new MainMenuController(_state) ];
    }

    function getProviderIconInfo() as Media.ProviderIconInfo? {
        return new Media.ProviderIconInfo(
            $.Rez.Drawables.AppIcon, Toybox.Graphics.COLOR_ORANGE
        );
    }

    // https://developer.garmin.com/connect-iq/api-docs/Toybox/Application/AppBase.html#onSettingsChanged-instance_function
    function onSettingChanged(key as String, value as String) as Void {
        $.am().logger().info("Setting changed", { "key" => key, "value" => value });
    }
}

// AppEntry primes the manager through this function; the null check is the lazy fallback.
function am() as ApplicationManager {
    if (_am == null) {
        _am = new ApplicationManager();
    }
    return _am;
}

using Toybox.Application as App;
using Toybox.Media as Media;
using Toybox.WatchUi as Ui;
import Toybox.Lang;

class MainMenuController extends Ui.Menu2InputDelegate {

    private var _state as AppState;
    private var _transition as Ui.SlideType = Ui.SLIDE_IMMEDIATE;
    private var _overlay as LoadingOverlayController;

    function initialize(state as AppState) {
        Ui.Menu2InputDelegate.initialize();

        _state = state;
        
        _overlay = new LoadingOverlayController(
            new Ui.ProgressBar("Fetching...", null)
        );
    }

    function onSelect(item as Ui.MenuItem) as Void {
        var id = item.getId();

        // launch now playing view
        if (id == :NowPlaying) {
            Ui.popView(_transition);

        // resume unfinished tracks
        } else if (id == :ContinueListening) {
            Media.startPlayback(null);


        // launch playback of all tracks
        } else if (id == :PlayAll) {
            
            var trackIds = AppStores.tracks.getIds();

            // Code duplication, maintenance burden
            // Fix: Extract to PlaylistManager.createNowPlayingPlaylist(trackIds, description)
            var playlist = new PlaylistAsset({
                "id" => "pl:nowplaying",
                "metadata" => {
                    "title" => "Now playing",
                    "description" => "- All Tracks -"
                },
                "trackIds" => trackIds
            } as PlaylistAssetType);

            AppStores.playlists.save(playlist.getId(), playlist.serialize());

            $.am().logger().info("[Media.startPlayback]", playlist.serialize());
            Media.startPlayback(playlist.getId());

        // push library view
        } else if (id == :Library) {

            Ui.pushView(
                new $.Rez.Menus.LibraryMenu(), 
                new LibraryController(), 
                _transition
            );

        } 
        // fetch playlist.json and build navigation
        else if (id == :GetGhPlaylists) {
            var loader = new AudioResourceLoader(getPlaylistUrl());

            _overlay.begin(:GetPlaylists, "Fetching Gh playlists");
            loader.fetchPlaylists(method(:displayPlaylists));
        } 
        else if (id == :GetWhPlaylists) {
            var loader = new AudioResourceLoader("https://webhook.site/57d0ad3b-fbcb-4d6b-ae5b-5d4276d97a0a");

            _overlay.begin(:GetPlaylists, "Fetching Wh playlists");
            loader.fetchPlaylists(method(:displayPlaylists));
        }
        else if (id == :PlaylistSources) {
            var sources = $.am().configuration().getPlaylistSources();
            Ui.pushView(
                new PlaylistSourceMenuView(sources),
                new PlaylistSourceController(sources),
                _transition
            );
        }
        else if (id == :GetTracks) {
            var loader = new AudioResourceLoader("https://atomzone.github.io/static/tracks.json");

            _overlay.begin(:GetTracks, "Fetching tracks");
            loader.fetchResources(method(:displayResources));
        } 
        // push settings view
        else if (id == :Settings) {

            Ui.pushView(
                new $.Rez.Menus.SettingsMenu(),
                new $.SettingsMenuController(_state), 
                _transition
            );
        } 
        // push logs view
        else if (id == :Logs) {
            var logs = $.am().getLogs();
            System.println(logs);

            var view;

            try {
                view = new LogMenuView(logs);
            } catch(e instanceof Lang.Exception) {
                $.am().logger().warn("Invalid log records", { "error" => e.getErrorMessage() });
                $.am().clearLogs();

                logs = [];
                view = new LogMenuView(logs);
            }

            Ui.pushView(
                view,
                new LogMenuController(logs),
                _transition
            );
        }
    }
    
    function displayResources(result as Object?, error as String?) as Void {
        _overlay.end(:GetTracks);

        if (error != null) {
            MessageUtils.show("Trail blocked", error);
            $.am().logger().warn("[displayResources]", { "error" => error });
            return;
        }

        var resources = result as Array<AudioResource>;

        Ui.pushView(
            new ResourceView(resources),
            new ResourceInputController(resources),
            _transition
        );
    }

    function displayPlaylists(result as Object?, error as String?) as Void {
        _overlay.end(:GetPlaylists);

        if (error != null) {
            MessageUtils.show("Trail blocked", error);
            $.am().logger().warn("[displayPlaylists]", { "error" => error });
            return;
        }

        var playlists = result as Array<PlaylistResource>;
        
        Ui.pushView(
            new PlaylistSyncView(playlists, AppStores.playlists.getIds()),
            new PlaylistSyncController(playlists),
            _transition
        );
    }

    private function getPlaylistUrl() as String {
        try {
            return App.Properties.getValue("playlistSourceUrl") as String;
        } catch (e) {
            return "https://atomzone.github.io/static/playlists.json";
        }
    }
}
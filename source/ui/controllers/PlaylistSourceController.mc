using Toybox.WatchUi as Ui;
import Toybox.Lang;

class PlaylistSourceController extends Ui.Menu2InputDelegate {

    private var _sources as Array<PlaylistSource>;
    private var _overlay as LoadingOverlayController;

    function initialize(sources as Array<PlaylistSource>) {
        Ui.Menu2InputDelegate.initialize();
        _sources = sources;
        _overlay = new LoadingOverlayController(
            new Ui.ProgressBar("Fetching playlists", null)
        );
    }

    function onSelect(item as Ui.MenuItem) as Void {
        var index = item.getId();
        if (!(index instanceof Number) || index < 0 || index >= _sources.size()) {
            $.am().logger().error("[PlaylistSourceController] Invalid source selection", {
                "id" => index
            });
            MessageUtils.show("Source unavailable", "Select a playlist source again");
            return;
        }

        fetchSource(_sources[index as Number]);
    }

    function fetchSource(source as PlaylistSource) as Void {
        _overlay.begin(:PlaylistSource, "Fetching " + source.getTitle());
        new AudioResourceLoader(source.getUrl()).fetchPlaylists(
            method(:onPlaylistsLoaded)
        );
    }

    function onPlaylistsLoaded(result as Object?, error as String?) as Void {
        _overlay.end(:PlaylistSource);

        if (error != null) {
            $.am().logger().warn("[PlaylistSourceController] Fetch failed", {
                "error" => error
            });
            MessageUtils.show("Trail blocked", error);
            return;
        }

        var playlists = result as Array<PlaylistResource>;
        Ui.pushView(
            new PlaylistSyncView(playlists, AppStores.playlists.getIds()),
            new PlaylistSyncController(playlists),
            Ui.SLIDE_IMMEDIATE
        );
    }
}

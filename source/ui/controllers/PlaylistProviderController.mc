using Toybox.WatchUi as Ui;
import Toybox.Lang;

class PlaylistProviderController extends Ui.Menu2InputDelegate {

    private var _providers as Array<PlaylistProvider>;
    private var _overlay as LoadingOverlayController;

    function initialize(providers as Array<PlaylistProvider>) {
        Ui.Menu2InputDelegate.initialize();
        _providers = providers;
        _overlay = new LoadingOverlayController(
            new Ui.ProgressBar("Fetching playlists", null)
        );
    }

    function onSelect(item as Ui.MenuItem) as Void {
        var index = item.getId();
        if (!(index instanceof Number) || index < 0 || index >= _providers.size()) {
            $.am().logger().error("[PlaylistProviderController] Invalid provider selection", {
                "id" => index
            });
            MessageUtils.show("Provider unavailable", "Select a playlist provider again");
            return;
        }

        fetchPlaylistsFromProvider(_providers[index as Number]);
    }

    function fetchPlaylistsFromProvider(provider as PlaylistProvider) as Void {
        _overlay.begin(:PlaylistProvider, "Fetching " + provider.getTitle());
        new AudioResourceLoader(provider.getUrl()).fetchPlaylists(
            method(:onPlaylistsLoaded)
        );
    }

    function onPlaylistsLoaded(result as Object?, error as String?) as Void {
        _overlay.end(:PlaylistProvider);

        if (error != null) {
            $.am().logger().warn("[PlaylistProviderController] Fetch failed", {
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

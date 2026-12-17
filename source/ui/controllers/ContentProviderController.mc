using Toybox.WatchUi as Ui;
import Toybox.Lang;

class ContentProviderController extends Ui.Menu2InputDelegate {

    private var _providers as Array<ContentProvider>;
    private var _overlay as LoadingOverlayController;

    function initialize(providers as Array<ContentProvider>) {
        Ui.Menu2InputDelegate.initialize();
        _providers = providers;
        _overlay = new LoadingOverlayController(
            new Ui.ProgressBar("Fetching content", null)
        );
    }

    function onSelect(item as Ui.MenuItem) as Void {
        var index = item.getId();
        var provider = _providers[index as Number];

        if (provider.getAction().equals(ContentProvider.FETCH_PLAYLISTS_ACTION)) {
            fetchPlaylists(provider);
        } else if (provider.getAction().equals(ContentProvider.FETCH_TRACKS_ACTION)) {
            fetchTracks(provider);
        } else {
            $.am().logger().error("[ContentProviderController] Unsupported provider action", {
                "providerId" => provider.getId(),
                "action" => provider.getAction()
            });
            MessageUtils.show("Provider unavailable", "This provider action is not supported");
        }
    }

    private function fetchPlaylists(provider as ContentProvider) as Void {
        _overlay.begin(:ContentProvider, "Fetching playlists");
        new AudioResourceLoader(provider.getUrl()).fetchPlaylists(
            method(:onPlaylistsLoaded)
        );
    }

    private function fetchTracks(provider as ContentProvider) as Void {
        _overlay.begin(:ContentProvider, "Fetching tracks");
        new AudioResourceLoader(provider.getUrl()).fetchResources(
            method(:onTracksLoaded)
        );
    }

    function onPlaylistsLoaded(result as Object?, error as String?) as Void {
        _overlay.end(:ContentProvider);

        if (error != null) {
            $.am().logger().warn("[ContentProviderController] Fetch failed", {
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

    function onTracksLoaded(result as Object?, error as String?) as Void {
        _overlay.end(:ContentProvider);

        if (error != null) {
            $.am().logger().warn("[ContentProviderController] Fetch failed", {
                "error" => error
            });
            MessageUtils.show("Trail blocked", error);
            return;
        }

        var resources = result as Array<AudioResource>;
        Ui.pushView(
            new ResourceView(resources),
            new ResourceInputController(resources),
            Ui.SLIDE_IMMEDIATE
        );
    }
}

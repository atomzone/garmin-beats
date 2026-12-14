using Toybox.WatchUi as Ui;
import Toybox.Lang;

class PlaylistSourceMenuView extends Ui.Menu2 {

    function initialize(sources as Array<PlaylistSource>) {
        Ui.Menu2.initialize({ :title => "Playlist Sources" });

        for (var index = 0; index < sources.size(); index++) {
            var source = sources[index];
            addItem(new Ui.MenuItem(
                source.getTitle(),
                source.getDescription(),
                index,
                {}
            ));
        }
    }
}

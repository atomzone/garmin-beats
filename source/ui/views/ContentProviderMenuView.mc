using Toybox.WatchUi as Ui;
import Toybox.Lang;

class ContentProviderMenuView extends Ui.Menu2 {

    function initialize(providers as Array<ContentProvider>) {
        Ui.Menu2.initialize({ :title => "Content Providers" });

        for (var index = 0, limit = providers.size(); index < limit; index++) {
            var provider = providers[index];
            addItem(new Ui.MenuItem(
                provider.getTitle(),
                provider.getDescription(),
                index,
                {}
            ));
        }
    }
}

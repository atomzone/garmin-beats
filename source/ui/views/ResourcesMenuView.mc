using Toybox.WatchUi as Ui;
import Toybox.Lang;

class ResourcesMenuView extends $.Rez.Menus.ResourcesMenu {

    private var _state as AppState;
    private var _deleteLabel as String;
    private var _capacityDescription as String;
    private var _deviceMemoryDescription as String;

    function initialize(state as AppState) {
        $.Rez.Menus.ResourcesMenu.initialize();

        _state = state;
        _deleteLabel = Ui.loadResource($.Rez.Strings.DeleteLabel) as String;
        _capacityDescription = Ui.loadResource($.Rez.Strings.CapacityDesc) as String;
        _deviceMemoryDescription = Ui.loadResource($.Rez.Strings.DeviceMemoryDesc) as String;
    }

    function onShow() as Void {
        var trackCount = _state.getTrackCount();

        if (trackCount == 0) {
            MenuUtils.deleteMenuItem(self, :Delete);
        } else {
            MenuUtils.setMenuItemLabel(
                self, :Delete, format(_deleteLabel, [trackCount])
            );
        } 

        var cacheUsage = _state.getMediaCacheUsage();
        MenuUtils.setMenuItemSubLabel(
            self,
            :Capacity,
            format(_capacityDescription, [
                cacheUsage[0],
                cacheUsage[1],
                cacheUsage[2]
            ])
        );

        var memoryUsage = _state.getDeviceMemoryUsageInKilobytes();
        MenuUtils.setMenuItemSubLabel(
            self,
            :DeviceMemory,
            format(_deviceMemoryDescription, [
                memoryUsage[0],
                memoryUsage[1]
            ])
        );
    }
}

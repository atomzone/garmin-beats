
using Toybox.Media as Media;
using Toybox.System as System;
import Toybox.Lang;

class AppState {
    
    public function getRevision() as String {
        return Lang.format(
            "$1$:$2$:$3$:$4$", [
                AppStores.playlists.getRevision(),
                AppStores.tracks.getRevision(),
                AppStores.media.getRevision(),
                AppStores.images.getRevision()
            ]
        );
    }

    public function getTrackCount() as Number {
        return AppStores.tracks.count();
    }

    public function getMediaCacheUsage() as Array<Number> {
        var stats = Media.getCacheStatistics();
        var spaceLeft = stats.capacity - stats.size;

        if (spaceLeft < 0) {
            spaceLeft = 0;
        }

        var spaceLeftInTenthsOfGigabytes =
            ((spaceLeft * 10 + 536870912) / 1073741824) as Long;

        return [
            (stats.size + 512) / 1024,
            spaceLeftInTenthsOfGigabytes / 10,
            spaceLeftInTenthsOfGigabytes % 10
        ] as Array<Number>;
    }

    public function getDeviceMemoryUsageInKilobytes() as Array<Number> {
        var stats = System.getSystemStats();
        return [
            (stats.usedMemory + 512) / 1024,
            (stats.freeMemory + 512) / 1024
        ] as Array<Number>;
    }

    public function hasMedia() as Boolean {
        return AppStores.playlists.count() > 0;
    }
}

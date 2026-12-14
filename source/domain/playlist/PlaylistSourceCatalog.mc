import Toybox.Lang;

class PlaylistSourceCatalog {

    private var _sources as Array<PlaylistSource>;

    function initialize(defaultSources as Array<PlaylistSource>) {
        _sources = defaultSources;
    }

    function merge(overrides as Array<PlaylistSource>) as Array<PlaylistSource> {
        var sources = _sources.slice(0, _sources.size());

        for (var overrideIndex = 0; overrideIndex < overrides.size(); overrideIndex++) {
            var override = overrides[overrideIndex];
            var matchIndex = findById(sources, override.getId());

            if (matchIndex < 0) {
                sources.add(override);
            } else {
                sources[matchIndex] = override;
            }
        }

        return sources;
    }

    private function findById(
        sources as Array<PlaylistSource>,
        id as String
    ) as Number {
        for (var index = 0; index < sources.size(); index++) {
            if (sources[index].getId().equals(id)) {
                return index;
            }
        }

        return -1;
    }
}

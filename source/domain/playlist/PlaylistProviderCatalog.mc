import Toybox.Lang;

class PlaylistProviderCatalog {

    private var _providers as Array<PlaylistProvider>;

    function initialize(defaultProviders as Array<PlaylistProvider>) {
        _providers = defaultProviders;
    }

    function mergeProviders(overrides as Array<PlaylistProvider>) as Array<PlaylistProvider> {
        var providers = _providers.slice(0, _providers.size());

        for (var overrideIndex = 0, limit = overrides.size(); overrideIndex < limit; overrideIndex++) {
            var override = overrides[overrideIndex];
            var matchIndex = findProviderById(providers, override.getId());

            if (matchIndex < 0) {
                providers.add(override);
            } else {
                providers[matchIndex] = override;
            }
        }

        return providers;
    }

    private function findProviderById(
        providers as Array<PlaylistProvider>,
        id as String
    ) as Number {
        for (var index = 0, limit = providers.size(); index < limit; index++) {
            if (providers[index].getId().equals(id)) {
                return index;
            }
        }

        return -1;
    }
}

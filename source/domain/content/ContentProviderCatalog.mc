import Toybox.Lang;

class ContentProviderCatalog {

    private var _providers as Array<ContentProvider>;

    function initialize(providers as Array<ContentProvider>) {
        _providers = providers;
    }

    function getProviders() as Array<ContentProvider> {
        return _providers.slice(0, _providers.size());
    }

    function getProviderById(id as String) as ContentProvider? {
        for (var index = 0, limit = _providers.size(); index < limit; index++) {
            if (_providers[index].getId().equals(id)) {
                return _providers[index];
            }
        }

        return null;
    }

    function serialize() as Array<ContentProviderType> {
        var serialized = [] as Array<ContentProviderType>;
        for (var index = 0, limit = _providers.size(); index < limit; index++) {
            serialized.add(_providers[index].serialize());
        }

        return serialized;
    }

    static function fromArray(raw as Array<ContentProviderType>) as ContentProviderCatalog {
        var providers = [] as Array<ContentProvider>;
        for (var index = 0, limit = raw.size(); index < limit; index++) {
            providers.add(new ContentProvider(raw[index]));
        }

        return new ContentProviderCatalog(providers);
    }
}

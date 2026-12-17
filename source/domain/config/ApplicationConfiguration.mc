import Toybox.Lang;

typedef ApplicationConfigurationType as {
    "configVersion" as String?,
    "logLevel" as Number,
    "contentProviders" as ContentProviderCatalog
};

typedef StoredApplicationConfigurationType as {
    "storageVersion" as Number,
    "configVersion" as String?,
    "logLevel" as Number?,
    "contentProviders" as Array<ContentProviderType>
};

class ApplicationConfiguration {

    static const STORAGE_VERSION as Number = 1;

    private var _data as ApplicationConfigurationType;

    function initialize(data as ApplicationConfigurationType) {
        _data = data;
    }

    static function fromDefaults(data as ApplicationConfigurationType) as ApplicationConfiguration {
        return new ApplicationConfiguration(data);
    }

    static function fromStorage(data as StoredApplicationConfigurationType) as ApplicationConfiguration {
        return new ApplicationConfiguration({
            "configVersion" => data["configVersion"],
            "logLevel" => data["logLevel"] as Number,
            "contentProviders" => ContentProviderCatalog.fromArray(
                data["contentProviders"] as Array<ContentProviderType>
            )
        } as ApplicationConfigurationType);
    }

    function applySnapshot(snapshot as RemoteConfigSnapshot) as ApplicationConfiguration {
        return new ApplicationConfiguration({
            "configVersion" => snapshot.getConfigVersion(),
            "logLevel" => snapshot.hasLogLevel()
                ? snapshot.getLogLevel() as Number
                : _data["logLevel"],
            "contentProviders" => new ContentProviderCatalog(
                snapshot.hasContentProviders()
                    ? snapshot.getContentProviders()
                    : getContentProviders()
            )
        } as ApplicationConfigurationType);
    }

    function getConfigVersion() as String? {
        return _data["configVersion"];
    }

    function getLogLevel() as Number {
        return _data["logLevel"] as Number;
    }

    function getContentProviders() as Array<ContentProvider> {
        var catalog = _data["contentProviders"] as ContentProviderCatalog;
        return catalog.getProviders();
    }

    function getContentProviderById(id as String) as ContentProvider? {
        var catalog = _data["contentProviders"] as ContentProviderCatalog;
        return catalog.getProviderById(id);
    }

    function serialize() as StoredApplicationConfigurationType {
        var catalog = _data["contentProviders"] as ContentProviderCatalog;

        return {
            "storageVersion" => STORAGE_VERSION,
            "configVersion" => _data["configVersion"],
            "logLevel" => _data["logLevel"],
            "contentProviders" => catalog.serialize()
        } as StoredApplicationConfigurationType;
    }

}

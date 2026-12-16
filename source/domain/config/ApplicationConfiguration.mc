import Toybox.Lang;

typedef ApplicationConfigurationType as {
    "configVersion" as String?,
    "logLevel" as Number,
    "playlistProviders" as Array<PlaylistProvider>
};

typedef StoredApplicationConfigurationType as {
    "storageVersion" as Number,
    "configVersion" as String?,
    "logLevel" as Number?,
    "playlistProviders" as Array<PlaylistProviderType>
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

    static function fromStorage(
        data as StoredApplicationConfigurationType,
        defaults as ApplicationConfiguration
    ) as ApplicationConfiguration {
        var storedProviders = data["playlistProviders"] as Array<PlaylistProviderType>;
        var providers = [] as Array<PlaylistProvider>;
        for (var index = 0, limit = storedProviders.size(); index < limit; index++) {
            providers.add(new PlaylistProvider(storedProviders[index]));
        }

        return new ApplicationConfiguration({
            "configVersion" => data["configVersion"],
            "logLevel" => data["logLevel"] as Number,
            "playlistProviders" => providers
        } as ApplicationConfigurationType);
    }

    function applySnapshot(snapshot as RemoteConfigSnapshot) as ApplicationConfiguration {
        return new ApplicationConfiguration({
            "configVersion" => snapshot.getConfigVersion(),
            "logLevel" => snapshot.hasLogLevel()
                ? snapshot.getLogLevel() as Number
                : _data["logLevel"],
            "playlistProviders" => snapshot.hasPlaylistProviders()
                ? snapshot.getPlaylistProviders()
                : getPlaylistProviders()
        } as ApplicationConfigurationType);
    }

    function getConfigVersion() as String? {
        return _data["configVersion"];
    }

    function getLogLevel() as Number {
        return _data["logLevel"] as Number;
    }

    function getPlaylistProviders() as Array<PlaylistProvider> {
        var providers = _data["playlistProviders"] as Array<PlaylistProvider>;
        return providers.slice(0, providers.size());
    }

    function serialize() as StoredApplicationConfigurationType {
        var providers = [] as Array<PlaylistProviderType>;
        var playlistProviders = _data["playlistProviders"] as Array<PlaylistProvider>;
        for (var index = 0, limit = playlistProviders.size(); index < limit; index++) {
            providers.add(playlistProviders[index].serialize());
        }

        return {
            "storageVersion" => STORAGE_VERSION,
            "configVersion" => _data["configVersion"],
            "logLevel" => _data["logLevel"],
            "playlistProviders" => providers
        } as StoredApplicationConfigurationType;
    }

}

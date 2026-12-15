import Toybox.Lang;

typedef ApplicationConfigurationType as {
    "configVersion" as String?,
    "logLevel" as Number,
    "playlistSources" as Array<PlaylistSource>
};

typedef StoredApplicationConfigurationType as {
    "storageVersion" as Number,
    "configVersion" as String?,
    "logLevel" as Number?,
    "playlistSources" as Array<PlaylistSourceType>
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
        var sources = [] as Array<PlaylistSource>;
        var storedSources = data["playlistSources"] as Array<PlaylistSourceType>;
        for (var index = 0; index < storedSources.size(); index++) {
            sources.add(new PlaylistSource(storedSources[index]));
        }

        var storedLogLevel = data["logLevel"];
        return new ApplicationConfiguration({
            "configVersion" => data["configVersion"],
            "logLevel" => storedLogLevel == null
                ? defaults.getLogLevel()
                : storedLogLevel as Number,
            "playlistSources" => sources
        } as ApplicationConfigurationType);
    }

    function applySnapshot(snapshot as RemoteConfigSnapshot) as ApplicationConfiguration {
        return new ApplicationConfiguration({
            "configVersion" => snapshot.getConfigVersion(),
            "logLevel" => snapshot.hasLogLevel()
                ? snapshot.getLogLevel() as Number
                : _data["logLevel"],
            "playlistSources" => snapshot.hasPlaylistSources()
                ? snapshot.getPlaylistSources()
                : getPlaylistSources()
        } as ApplicationConfigurationType);
    }

    function getConfigVersion() as String? {
        return _data["configVersion"];
    }

    function getLogLevel() as Number {
        return _data["logLevel"] as Number;
    }

    function getPlaylistSources() as Array<PlaylistSource> {
        var sources = _data["playlistSources"] as Array<PlaylistSource>;
        return sources.slice(0, sources.size());
    }

    function serialize() as StoredApplicationConfigurationType {
        var sources = [] as Array<PlaylistSourceType>;
        var playlistSources = _data["playlistSources"] as Array<PlaylistSource>;
        for (var index = 0; index < playlistSources.size(); index++) {
            sources.add(playlistSources[index].serialize());
        }

        return {
            "storageVersion" => STORAGE_VERSION,
            "configVersion" => _data["configVersion"],
            "logLevel" => _data["logLevel"],
            "playlistSources" => sources
        } as StoredApplicationConfigurationType;
    }

}

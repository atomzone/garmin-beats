import Toybox.Lang;

typedef ApplicationConfigurationType as {
    "storageVersion" as Number,
    "configVersion" as String?,
    "logLevel" as Number?,
    "playlistSources" as Array<PlaylistSourceType>
};

class ApplicationConfiguration {

    static const STORAGE_VERSION as Number = 1;

    private var _configVersion as String?;
    private var _logLevel as Number?;
    private var _playlistSources as Array<PlaylistSource>;

    function initialize(
        configVersion as String?,
        logLevel as Number?,
        playlistSources as Array<PlaylistSource>
    ) {
        _configVersion = configVersion;
        _logLevel = logLevel;
        _playlistSources = playlistSources;
    }

    static function fromDefaults(
        playlistSources as Array<PlaylistSource>
    ) as ApplicationConfiguration {
        return new ApplicationConfiguration(null, null, playlistSources);
    }

    static function fromStorage(data as ApplicationConfigurationType) as ApplicationConfiguration {
        var sources = [] as Array<PlaylistSource>;
        var storedSources = data["playlistSources"] as Array<PlaylistSourceType>;
        for (var index = 0; index < storedSources.size(); index++) {
            sources.add(new PlaylistSource(storedSources[index]));
        }

        return new ApplicationConfiguration(
            data["configVersion"],
            data["logLevel"],
            sources
        );
    }

    function applyRemote(snapshot as RemoteConfigSnapshot) as ApplicationConfiguration {
        var remoteLogLevel = snapshot.getLogLevel();
        var logLevel = remoteLogLevel == null ? _logLevel : remoteLogLevel;
        var sources = new PlaylistSourceCatalog(_playlistSources)
            .merge(snapshot.getPlaylistSources());

        return new ApplicationConfiguration(
            snapshot.getConfigVersion(),
            logLevel,
            sources
        );
    }

    function getConfigVersion() as String? {
        return _configVersion;
    }

    function getLogLevel() as Number? {
        return _logLevel;
    }

    function getPlaylistSources() as Array<PlaylistSource> {
        return _playlistSources.slice(0, _playlistSources.size());
    }

    function serialize() as ApplicationConfigurationType {
        var sources = [] as Array<PlaylistSourceType>;
        for (var index = 0; index < _playlistSources.size(); index++) {
            sources.add(_playlistSources[index].serialize());
        }

        return {
            "storageVersion" => STORAGE_VERSION,
            "configVersion" => _configVersion,
            "logLevel" => _logLevel,
            "playlistSources" => sources
        };
    }

}

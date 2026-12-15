import Toybox.Lang;

typedef RemoteConfigSettingsType as {
    "logLevel" as Number?,
    "playlistSources" as Array<PlaylistSourceType>?
};
typedef RemoteConfigPayloadType as {
    "schemaVersion" as Number, // Payload format version; currently 1.
    "configVersion" as String, // Server-assigned identity of the applied config, e.g. "2025-01".
    "settings" as RemoteConfigSettingsType
};

typedef RemoteConfigSnapshotType as {
    "configVersion" as String,
    "logLevel" as Number?,
    "playlistSources" as Array<PlaylistSource>?
};

typedef RemoteConfigParseResultType as {
    "snapshot" as RemoteConfigSnapshot?,
    "error" as String?
};

class RemoteConfigSnapshot {

    static const SCHEMA_VERSION as Number = 1;

    private var _data as RemoteConfigSnapshotType;

    function initialize(data as RemoteConfigSnapshotType) {
        _data = data;
    }

    static function parse(data as Object?) as RemoteConfigParseResultType {
        if (!(data instanceof Dictionary)) {
            return failure("payload must be an object");
        }

        var response = data as Dictionary;
        if (!(response.hasKey("schemaVersion") &&
            response["schemaVersion"] instanceof Number)) {
            return failure("schemaVersion must be a number");
        }

        if (response["schemaVersion"] != SCHEMA_VERSION) {
            return failure("unsupported schemaVersion");
        }

        if (!(response.hasKey("configVersion") &&
            response["configVersion"] instanceof String &&
            (response["configVersion"] as String).length() > 0)) {
            return failure("configVersion must be a non-empty string");
        }

        if (!(response.hasKey("settings") &&
            response["settings"] instanceof Dictionary)) {
            return failure("settings must be an object");
        }

        var settings = response["settings"] as Dictionary;
        var logLevel = null as Number?;
        if (settings.hasKey("logLevel")) {
            if (!(settings["logLevel"] instanceof Number)) {
                return failure("settings.logLevel must be an integer from 0 to 3");
            }

            logLevel = settings["logLevel"] as Number;
            if (logLevel != 0 && logLevel != 1 && logLevel != 2 && logLevel != 3) {
                return failure("settings.logLevel must be an integer from 0 to 3");
            }
        }

        var playlistSources = null as Array<PlaylistSource>?;
        if (settings.hasKey("playlistSources")) {
            var rawSources = settings["playlistSources"];
            if (!(rawSources instanceof Array)) {
                return failure("settings.playlistSources must be an array");
            }

            var sources = rawSources as Array;
            var parsedSources = [] as Array<PlaylistSource>;
            var sourceIds = {} as Dictionary<String, Boolean>;
            for (var index = 0; index < sources.size(); index++) {
                var source = PlaylistSource.parse(sources[index] as Object?);
                if (source == null) {
                    return failure("settings.playlistSources contains an invalid source");
                }

                var parsedSource = source as PlaylistSource;
                var sourceId = parsedSource.getId();
                if (sourceIds.hasKey(sourceId)) {
                    return failure("settings.playlistSources contains duplicate IDs");
                }
                sourceIds[sourceId] = true;
                parsedSources.add(parsedSource);
            }
            playlistSources = parsedSources;
        }

        var snapshot = new RemoteConfigSnapshot({
            "configVersion" => response["configVersion"] as String,
            "logLevel" => logLevel,
            "playlistSources" => playlistSources
        } as RemoteConfigSnapshotType);
        return {
            "snapshot" => snapshot,
            "error" => null
        } as RemoteConfigParseResultType;
    }

    private static function failure(error as String) as RemoteConfigParseResultType {
        return {
            "snapshot" => null,
            "error" => error
        } as RemoteConfigParseResultType;
    }

    function getConfigVersion() as String {
        return _data["configVersion"] as String;
    }

    function getLogLevel() as Number? {
        return _data["logLevel"];
    }

    function hasLogLevel() as Boolean {
        return getLogLevel() != null;
    }

    function hasPlaylistSources() as Boolean {
        return _data["playlistSources"] != null;
    }

    function getPlaylistSources() as Array<PlaylistSource> {
        var sources = _data["playlistSources"] as Array<PlaylistSource>?;
        if (sources == null) {
            return [] as Array<PlaylistSource>;
        }
        return sources.slice(0, sources.size());
    }

}

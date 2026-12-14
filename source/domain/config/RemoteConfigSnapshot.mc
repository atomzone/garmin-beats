import Toybox.Lang;

// The payload type documents the supported remote configuration contract.
// Optional settings are represented as nullable values and checked with hasKey
// while parsing the wire dictionary.
typedef RemoteConfigSettingsType as {
    "logLevel" as Number?, // 0=debug, 1=info, 2=warn, 3=error; omitted uses app default.
    "playlistSources" as Array<PlaylistSourceType>? // Extra or same-ID replacement playlist sources.
};
typedef RemoteConfigPayloadType as {
    "schemaVersion" as Number, // Payload format version; currently 1.
    "configVersion" as String, // Server-assigned identity of the applied config, e.g. "2025-01".
    "settings" as RemoteConfigSettingsType // Supported application settings.
};

class RemoteConfigSnapshot {

    static const SCHEMA_VERSION as Number = 1;

    private var _data as RemoteConfigPayloadType;

    function initialize(data as RemoteConfigPayloadType) {
        _data = data;
    }

    static function parse(data as Object?) as RemoteConfigSnapshot? {
        if (validationError(data) != null) {
            return null;
        }

        return new RemoteConfigSnapshot(data as RemoteConfigPayloadType);
    }

    static function validationError(data as Object?) as String? {
        if (!(data instanceof Dictionary)) {
            return "payload must be an object";
        }

        var response = data as Dictionary;
        if (!(response.hasKey("schemaVersion") &&
            response["schemaVersion"] instanceof Number)) {
            return "schemaVersion must be a number";
        }

        if (response["schemaVersion"] != SCHEMA_VERSION) {
            return "unsupported schemaVersion";
        }

        if (!(response.hasKey("configVersion") &&
            response["configVersion"] instanceof String &&
            (response["configVersion"] as String).length() > 0)) {
            return "configVersion must be a non-empty string";
        }

        if (!(response.hasKey("settings") &&
            response["settings"] instanceof Dictionary)) {
            return "settings must be an object";
        }

        var settings = response["settings"] as Dictionary;
        if (settings.hasKey("logLevel")) {
            if (!(settings["logLevel"] instanceof Number)) {
                return "settings.logLevel must be an integer from 0 to 3";
            }

            var logLevel = settings["logLevel"] as Number;
            if (logLevel != 0 && logLevel != 1 && logLevel != 2 && logLevel != 3) {
                return "settings.logLevel must be an integer from 0 to 3";
            }
        }

        if (settings.hasKey("playlistSources")) {
            if (!(settings["playlistSources"] instanceof Array)) {
                return "settings.playlistSources must be an array";
            }

            var sources = settings["playlistSources"] as Array;
            var sourceIds = {} as Dictionary<String, Boolean>;
            for (var index = 0; index < sources.size(); index++) {
                var source = PlaylistSource.parse(sources[index] as Object?);
                if (source == null) {
                    return "settings.playlistSources contains an invalid source";
                }

                var sourceId = source.getId();
                if (sourceIds.hasKey(sourceId)) {
                    return "settings.playlistSources contains duplicate IDs";
                }
                sourceIds[sourceId] = true;
            }
        }

        return null;
    }

    function getConfigVersion() as String {
        return _data["configVersion"] as String;
    }

    function getLogLevel() as Number? {
        var settings = _data["settings"] as Dictionary;
        return settings.hasKey("logLevel") ? settings["logLevel"] as Number : null;
    }

    function getPlaylistSources() as Array<PlaylistSource> {
        var settings = _data["settings"] as Dictionary;
        var result = [] as Array<PlaylistSource>;
        if (!settings.hasKey("playlistSources")) {
            return result;
        }

        var sources = settings["playlistSources"] as Array;
        for (var index = 0; index < sources.size(); index++) {
            var source = PlaylistSource.parse(sources[index] as Object?);
            if (source != null) {
                result.add(source);
            }
        }

        return result;
    }

    function serialize() as RemoteConfigPayloadType {
        return _data;
    }
}

import Toybox.Lang;

typedef RemoteConfigSettingsType as {
    "logLevel" as Number?,
    "playlistProviders" as Array<PlaylistProviderType>?
};
typedef RemoteConfigPayloadType as {
    "schemaVersion" as Number, // Payload format version; currently 2.
    "configVersion" as String, // Server-assigned identity of the applied config, e.g. "2025-01".
    "settings" as RemoteConfigSettingsType
};

typedef RemoteConfigSnapshotType as {
    "configVersion" as String,
    "logLevel" as Number?,
    "playlistProviders" as Array<PlaylistProvider>?
};

typedef RemoteConfigParseResultType as {
    "snapshot" as RemoteConfigSnapshot?,
    "error" as String?
};

class RemoteConfigSnapshot {

    static const SCHEMA_VERSION as Number = 2;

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

        var playlistProviders = null as Array<PlaylistProvider>?;
        if (settings.hasKey("playlistProviders")) {
            var rawProviders = settings["playlistProviders"];
            if (!(rawProviders instanceof Array)) {
                return failure("settings.playlistProviders must be an array");
            }

            var providers = rawProviders as Array;
            var parsedProviders = [] as Array<PlaylistProvider>;
            var providerIds = {} as Dictionary<String, Boolean>;
            for (var index = 0, limit = providers.size(); index < limit; index++) {
                var provider = PlaylistProvider.parse(providers[index] as Object?);
                if (provider == null) {
                    return failure("settings.playlistProviders contains an invalid provider");
                }

                var parsedProvider = provider as PlaylistProvider;
                var providerId = parsedProvider.getId();
                if (providerIds.hasKey(providerId)) {
                    return failure("settings.playlistProviders contains duplicate IDs");
                }
                providerIds[providerId] = true;
                parsedProviders.add(parsedProvider);
            }
            playlistProviders = parsedProviders;
        }

        var snapshot = new RemoteConfigSnapshot({
            "configVersion" => response["configVersion"] as String,
            "logLevel" => logLevel,
            "playlistProviders" => playlistProviders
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

    function hasPlaylistProviders() as Boolean {
        return _data["playlistProviders"] != null;
    }

    function getPlaylistProviders() as Array<PlaylistProvider> {
        var providers = _data["playlistProviders"] as Array<PlaylistProvider>?;
        if (providers == null) {
            return [] as Array<PlaylistProvider>;
        }
        return providers.slice(0, providers.size());
    }

}

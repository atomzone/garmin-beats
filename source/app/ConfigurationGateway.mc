using Toybox.Application as App;
import Toybox.Lang;

class ConfigurationGateway {

    private var _remoteConfig as RemoteConfigClient;
    private var _store as ApplicationConfigurationStore;
    private var _configuration as ApplicationConfiguration;
    private var _refreshCallback as RemoteConfigCallbackType?;
    private var _logger as Logger;

    function initialize(store as ApplicationConfigurationStore, logger as Logger) {
        _store = store;
        _logger = logger;
        _remoteConfig = new RemoteConfigClient(logger);
        _configuration = loadConfiguration();
    }

    function getRemoteLogLevel(defaultValue as Number) as Number {
        var logLevel = _configuration.getLogLevel();
        return logLevel != null
            ? logLevel
            : defaultValue;
    }

    function getPlaylistSources() as Array<PlaylistSource> {
        return _configuration.getPlaylistSources();
    }

    function getActiveConfigVersion() as String? {
        return _configuration.getConfigVersion();
    }

    function fetchRemoteConfig(callback as RemoteConfigCallbackType) as Void {
        if (_refreshCallback != null) {
            callback.invoke(null, "A configuration refresh is already in progress");
            return;
        }

        _refreshCallback = callback;
        _remoteConfig.fetch(method(:onRemoteConfigFetched));
    }

    function onRemoteConfigFetched(
        snapshot as RemoteConfigSnapshot?,
        error as String?
    ) as Void {
        var callback = _refreshCallback;
        _refreshCallback = null;

        if (error == null && snapshot != null) {
            var updatedConfiguration = _configuration.applyRemote(snapshot);
            if (!_store.save(updatedConfiguration)) {
                _logger.error("[ConfigurationGateway] Failed to save configuration", {
                    "configVersion" => snapshot.getConfigVersion()
                });
                if (callback != null) {
                    callback.invoke(null, "Unable to save remote configuration");
                }
                return;
            }

            _configuration = updatedConfiguration;
            _logger.info("[ConfigurationGateway] Configuration updated", {
                "configVersion" => snapshot.getConfigVersion()
            });
        }

        if (callback != null) {
            callback.invoke(snapshot, error);
        }
    }

    private function loadConfiguration() as ApplicationConfiguration {
        var storedValue = _store.load();
        if (storedValue instanceof Dictionary) {
            var storedDictionary = storedValue as Dictionary;
            if (storedDictionary.hasKey("storageVersion") &&
                storedDictionary["storageVersion"] == ApplicationConfiguration.STORAGE_VERSION) {
                return ApplicationConfiguration.fromStorage(
                    storedValue as ApplicationConfigurationType
                );
            }
        }

        var defaultConfiguration = ApplicationConfiguration.fromDefaults(
            loadDefaultPlaylistSources()
        );
        if (storedValue != null) {
            var legacySnapshot = RemoteConfigSnapshot.parse(storedValue);
            if (legacySnapshot != null) {
                defaultConfiguration = defaultConfiguration.applyRemote(legacySnapshot);
            } else {
                _logger.warn(
                    "[ConfigurationGateway] Ignoring invalid stored configuration",
                    null
                );
            }
        }

        if (!_store.save(defaultConfiguration)) {
            _logger.error(
                "[ConfigurationGateway] Failed to persist default configuration",
                null
            );
        }

        return defaultConfiguration;
    }

    private function loadDefaultPlaylistSources() as Array<PlaylistSource> {
        var resource = App.loadResource($.Rez.JsonData.DefaultPlaylistSources);
        var sources = [] as Array<PlaylistSource>;

        if (!(resource instanceof Array)) {
            _logger.error(
                "[ConfigurationGateway] Invalid default playlist source resource",
                null
            );
            return sources;
        }

        var rawSources = resource as Array;
        for (var index = 0; index < rawSources.size(); index++) {
            var source = PlaylistSource.parse(rawSources[index] as Object?);
            if (source == null) {
                _logger.error(
                    "[ConfigurationGateway] Invalid default playlist source",
                    { "index" => index }
                );
                return [] as Array<PlaylistSource>;
            }

            sources.add(source);
        }

        return sources;
    }
}

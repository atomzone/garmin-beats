using Toybox.Application as App;
import Toybox.Lang;

class ConfigurationGateway {

    private var _remoteConfig as RemoteConfigClient;
    private var _store as ApplicationConfigurationStore;
    private var _configuration as ApplicationConfiguration;
    private var _defaultConfiguration as ApplicationConfiguration;
    private var _refreshCallback as RemoteConfigCallbackType?;
    private var _logger as Logger;

    function initialize(store as ApplicationConfigurationStore, logger as Logger) {
        _store = store;
        _logger = logger;
        _remoteConfig = new RemoteConfigClient(logger);
        _defaultConfiguration = loadDefaultConfiguration();
        _configuration = loadConfiguration();
    }

    function getLogLevel() as Number {
        return _configuration.getLogLevel();
    }

    function getPlaylistProviders() as Array<PlaylistProvider> {
        return _configuration.getPlaylistProviders();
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
            var updatedConfiguration = _defaultConfiguration.applySnapshot(snapshot);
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
        if (storedValue == null) {
            return _defaultConfiguration;
        }

        return ApplicationConfiguration.fromStorage(
            storedValue as StoredApplicationConfigurationType,
            _defaultConfiguration
        );
    }

    private function loadDefaultConfiguration() as ApplicationConfiguration {
        var resource = App.loadResource($.Rez.JsonData.DefaultConfiguration);
        var defaults = resource as Dictionary;
        var logLevel = defaults["logLevel"] as Number;
        var rawProviders = defaults["playlistProviders"] as Array<PlaylistProviderType>;
        var providers = [] as Array<PlaylistProvider>;

        for (var index = 0, limit = rawProviders.size(); index < limit; index++) {
            providers.add(new PlaylistProvider(rawProviders[index]));
        }

        return ApplicationConfiguration.fromDefaults({
            "configVersion" => null,
            "logLevel" => logLevel,
            "playlistProviders" => providers
        } as ApplicationConfigurationType);
    }
}

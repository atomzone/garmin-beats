using Toybox.Application.Storage as Storage;
import Toybox.Lang;

class ApplicationConfigurationStore {

    private static const STORAGE_KEY as String = "CONTENT_CONFIG";

    function load() as Storage.ValueType? {
        return StorageManager.load(STORAGE_KEY);
    }

    function save(configuration as ApplicationConfiguration) as Boolean {
        return StorageManager.save(
            STORAGE_KEY,
            configuration.serialize() as Storage.ValueType
        );
    }

    function clear() as Void {
        StorageManager.remove(STORAGE_KEY);
    }
}

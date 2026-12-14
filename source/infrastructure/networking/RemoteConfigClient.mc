import Toybox.Lang;

typedef RemoteConfigCallbackType as Method(
    snapshot as RemoteConfigSnapshot?,
    error as String?
) as Void;

typedef MantleDbCallbackContextType as {
    :callback as RemoteConfigCallbackType
};

class RemoteConfigClient {

    static const MANTLE_NAMESPACE as String = "garmin-beats-remote-config";

    private var _mantleDb as MantleDb;
    private var _logger as Logger;

    function initialize(logger as Logger) {
        _mantleDb = new MantleDb(MANTLE_NAMESPACE);
        _logger = logger;
    }

    function fetch(callback as RemoteConfigCallbackType) as Void {
        _mantleDb.read(
            "config",
            method(:onConfigResponse),
            { :callback => callback }
        );
    }

    function onConfigResponse(
        response as ResponseType,
        context as Object?
    ) as Void {
        var callback = (context as MantleDbCallbackContextType)[:callback]
            as RemoteConfigCallbackType;
        if (response[:ok] != true) {
            callback.invoke(null, response[:error]);
            return;
        }

        var snapshot = RemoteConfigSnapshot.parse(response[:data]);
        if (snapshot == null) {
            var validationError = RemoteConfigSnapshot.validationError(response[:data]);
            _logger.warn("[RemoteConfigClient] Invalid response schema", {
                "error" => validationError
            });
            callback.invoke(null, validationError);
            return;
        }

        callback.invoke(snapshot, null);
    }
}

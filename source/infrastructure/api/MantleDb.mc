import Toybox.Lang;

class MantleDb {
    private var _namespace as String;

    function initialize(namespace as String) {
        _namespace = namespace;
    }

    public function write(
        path as String?,
        output as Dictionary<Object, Object>
    ) as Void {
        var request = new HttpRequest(getUrl(path), null, null);

        request.postJson(output);
    }

    public function read(
        path as String?,
        handler as HandlerType,
        context as Object?
    ) as Void {
        var request = new HttpRequest(
            getUrl(path),
            context,
            handler
        );

        request.getJson(null);
    }

    private function getUrl(path as String?) as String {
        var url = "https://mantledb.sh/v2/" + _namespace;
        return path == null || path.length() == 0
            ? url
            : url + "/" + path;
    }
}

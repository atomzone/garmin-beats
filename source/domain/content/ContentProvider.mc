import Toybox.Lang;

typedef ContentProviderArgumentsType as {
    "url" as String
};

typedef ContentProviderType as {
    "id" as String,
    "title" as String,
    "description" as String?,
    "action" as String,
    "arguments" as ContentProviderArgumentsType
};

class ContentProvider {

    static const FETCH_PLAYLISTS_ACTION as String = "fetchPlaylists";
    static const FETCH_TRACKS_ACTION as String = "fetchTracks";

    private var _id as String;
    private var _title as String;
    private var _description as String?;
    private var _action as String;
    private var _url as String;

    function initialize(data as ContentProviderType) {
        _id = data["id"] as String;
        _title = data["title"] as String;
        _description = data["description"] as String?;
        _action = data["action"] as String;
        var arguments = data["arguments"] as ContentProviderArgumentsType;
        _url = arguments["url"] as String;
    }

    static function parse(data as Object?) as ContentProvider? {
        if (!(data instanceof Dictionary)) {
            return null;
        }

        var provider = data as Dictionary;
        if (!(provider.hasKey("id") &&
            provider["id"] instanceof String &&
            (provider["id"] as String).length() > 0 &&
            provider.hasKey("title") &&
            provider["title"] instanceof String &&
            (provider["title"] as String).length() > 0 &&
            provider.hasKey("action") &&
            provider["action"] instanceof String &&
            provider.hasKey("arguments") &&
            provider["arguments"] instanceof Dictionary)) {
            return null;
        }

        var action = provider["action"] as String;
        if (!(action.equals(FETCH_PLAYLISTS_ACTION) ||
            action.equals(FETCH_TRACKS_ACTION))) {
            return null;
        }

        var arguments = provider["arguments"] as Dictionary;
        if (!(arguments.size() == 1 &&
            arguments.hasKey("url") &&
            arguments["url"] instanceof String)) {
            return null;
        }

        var url = arguments["url"] as String;
        if (provider.hasKey("description") &&
            provider["description"] != null &&
            !(provider["description"] instanceof String)) {
            return null;
        }

        return new ContentProvider({
            "id" => provider["id"],
            "title" => provider["title"],
            "description" => provider["description"],
            "action" => action,
            "arguments" => { "url" => url }
        } as ContentProviderType);
    }

    function getId() as String {
        return _id;
    }

    function getTitle() as String {
        return _title;
    }

    function getDescription() as String? {
        return _description;
    }

    function getAction() as String {
        return _action;
    }

    function getUrl() as String {
        return _url;
    }

    function serialize() as ContentProviderType {
        return {
            "id" => _id,
            "title" => _title,
            "description" => _description,
            "action" => _action,
            "arguments" => { "url" => _url }
        };
    }
}

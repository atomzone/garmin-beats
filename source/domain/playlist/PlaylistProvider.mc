import Toybox.Lang;

typedef PlaylistProviderType as {
    "id" as String,
    "title" as String,
    "description" as String?,
    "url" as String
};

class PlaylistProvider {

    private var _id as String;
    private var _title as String;
    private var _description as String?;
    private var _url as String;

    function initialize(data as PlaylistProviderType) {
        _id = data["id"] as String;
        _title = data["title"] as String;
        _description = data["description"];
        _url = data["url"] as String;
    }

    static function parse(data as Object?) as PlaylistProvider? {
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
            provider.hasKey("url") &&
            provider["url"] instanceof String)) {
            return null;
        }

        var url = provider["url"] as String;
        if (!isHttpUrl(url)) {
            return null;
        }

        if (provider.hasKey("description") &&
            provider["description"] != null &&
            !(provider["description"] instanceof String)) {
            return null;
        }

        return new PlaylistProvider({
            "id" => provider["id"],
            "title" => provider["title"],
            "description" => provider["description"],
            "url" => url
        } as PlaylistProviderType);
    }

    private static function isHttpUrl(url as String) as Boolean {
        var schemeLength = 0;
        if (url.find("https://") == 0) {
            schemeLength = 8;
        } else if (url.find("http://") == 0) {
            schemeLength = 7;
        } else {
            return false;
        }

        if (url.length() <= schemeLength) {
            return false;
        }

        var firstHostCharacter = url.substring(schemeLength, schemeLength + 1);
        return firstHostCharacter != "/" &&
            firstHostCharacter != "?" &&
            firstHostCharacter != "#" &&
            firstHostCharacter != " ";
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

    function getUrl() as String {
        return _url;
    }

    function serialize() as PlaylistProviderType {
        return {
            "id" => _id,
            "title" => _title,
            "description" => _description,
            "url" => _url
        };
    }
}

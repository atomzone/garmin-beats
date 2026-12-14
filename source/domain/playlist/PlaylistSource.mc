import Toybox.Lang;

typedef PlaylistSourceType as {
    "id" as String,
    "title" as String,
    "description" as String?,
    "url" as String
};

class PlaylistSource {

    private var _id as String;
    private var _title as String;
    private var _description as String?;
    private var _url as String;

    function initialize(data as PlaylistSourceType) {
        _id = data["id"] as String;
        _title = data["title"] as String;
        _description = data["description"];
        _url = data["url"] as String;
    }

    static function parse(data as Object?) as PlaylistSource? {
        if (!(data instanceof Dictionary)) {
            return null;
        }

        var source = data as Dictionary;
        if (!(source.hasKey("id") &&
            source["id"] instanceof String &&
            (source["id"] as String).length() > 0 &&
            source.hasKey("title") &&
            source["title"] instanceof String &&
            (source["title"] as String).length() > 0 &&
            source.hasKey("url") &&
            source["url"] instanceof String)) {
            return null;
        }

        var url = source["url"] as String;
        if (!isHttpUrl(url)) {
            return null;
        }

        if (source.hasKey("description") &&
            source["description"] != null &&
            !(source["description"] instanceof String)) {
            return null;
        }

        return new PlaylistSource({
            "id" => source["id"],
            "title" => source["title"],
            "description" => source["description"],
            "url" => url
        } as PlaylistSourceType);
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

    function serialize() as PlaylistSourceType {
        return {
            "id" => _id,
            "title" => _title,
            "description" => _description,
            "url" => _url
        };
    }
}

import Toybox.Lang;

typedef PlaylistResourceType as {
    "id" as String,
    "title" as String,
    "artwork" as String?,
    "description" as String?,
    "tracks" as Array<AudioResourceType>
};

class PlaylistResource {

    enum ResourceState {
        MISSING,
        CURRENT,
        UPDATE_AVAILABLE
    }

    private var _id as String;
    private var _checksum as String?;
    private var _tracks as Array<AudioResource> = [];
    private var _trackIds as Array<String> = [];
    private var _metadata as PlaylistMetadata;

    function initialize(raw as PlaylistResourceType) {
        _id = raw["id"] as String;

        var artwork = (raw["artwork"] == null) ? null : { "url" => raw["artwork"] } as MediaSourceType;
        _metadata = new PlaylistMetadata({
            "title" => raw["title"] as String,
            "artwork" => artwork,
            "description" => raw["description"]
        });
        
        var tracks = raw["tracks"] as Array<AudioResourceType>;
        for (var i = 0, limit = tracks.size(); i < limit; i++) {
            _tracks.add(new AudioResource(tracks[i]));
            _trackIds.add(_tracks[i].getChecksum());
        }
    }

    public function getId() as String {
        return _id;
    }

    public function getTitle() as String {
        return _metadata.getTitle();
    }

    public function getDescription() as String? {
        return _metadata.getDescription();
    }

    public function getTracks() as Array<AudioResource> {
        return _tracks;
    }

    public function getTrackIds() as Array<String> {
        return _trackIds;
    }

    public function getMetadata() as PlaylistMetadata {
        return _metadata;
    }

    public function getChecksum() as String {
        if (_checksum != null) {
            return _checksum;
        }

        _checksum = StringUtils.checksum(canonicalize());
        return _checksum;
    }

    public function getResourceState() as ResourceState {
        var localAsset = AppStores.playlists.load(getId()) as PlaylistAssetType?;
        if (localAsset == null) {
            return MISSING;
        }

        var localChecksum = new PlaylistAsset(localAsset).getChecksum();
        if (getChecksum().equals(localChecksum) == false) {
            return UPDATE_AVAILABLE;
        }

        return CURRENT;
    }

    public function canonicalize() as String {
        var canonical = getMetadata().canonicalize();

        for (var i = 0, limit = _trackIds.size(); i < limit; i++) {
            canonical += "|" + _trackIds[i];
        }
        
        return canonical;
    }

    public function serialize() as PlaylistResourceType {
        var tracks = [];
        var artwork = getMetadata().getArtwork();

        for (var i = 0, limit = _tracks.size(); i < limit; i++) {
            tracks.add(_tracks[i].serialize());
        }

        return {
            "id" => _id,
            "title" => getTitle(),
            "description" => getDescription(),
            "artwork" => (artwork == null) ? null : artwork.getUrl(),
            "tracks" => tracks
        };
    }

    static function fromArray(raw as Array<PlaylistResourceType>) as Array<PlaylistResource> {
        var playlists = [];

        for (var index = 0, limit = raw.size(); index < limit; index++) {
            playlists.add(new PlaylistResource(raw[index]));
        }

        return playlists;
    }
}

using Toybox.Application as App;
using Toybox.Communications as Comm;
using Toybox.Media as Media;
using Toybox.System as System;
import Toybox.Lang;

class HttpRequestOptions {
    public var options as { :headers as Dictionary } = {};

    function initialize() {
        self.options[:headers] = {
            "x-atom" => generateUserAgent()
        };
    }

    function get() as HttpRequestOptions {
        self.options[:method] = Comm.HTTP_REQUEST_METHOD_GET;
        return self;
    }

    function post() as HttpRequestOptions {
        self.options[:method] = Comm.HTTP_REQUEST_METHOD_POST;
        return self;
    }

    // Configures the format of the outgoing request data.
    function sendJson() as HttpRequestOptions {
        self.setHeader("Content-Type", Comm.REQUEST_CONTENT_TYPE_JSON);
        return self;
    }

    // Configures how the response is parsed.
    function expectJson() as HttpRequestOptions {
        self.options[:responseType] = Comm.HTTP_RESPONSE_CONTENT_TYPE_JSON;
        return self;
    }

    function audio() as HttpRequestOptions {
        self.options[:responseType] = Comm.HTTP_RESPONSE_CONTENT_TYPE_AUDIO;
        return self;
    }

    function m4a() as HttpRequestOptions {
        self.options[:mediaEncoding] = Media.ENCODING_M4A;
        return self.audio();
    }

    function mp3() as HttpRequestOptions {
        self.options[:mediaEncoding] = Media.ENCODING_MP3;
        return self.audio();
    }

    private function generateUserAgent() as String {
        var settings = System.getDeviceSettings();

        return Lang.format(
            "$1$/$2$ (device=$3$; firmware=$4$; runtime=$5$; language=$6$; screen=$7$:$8$x$9$)",
            [
                App.loadResource($.Rez.Strings.AppName) as String,
                "1.0",
                settings.partNumber,
                Lang.format("$1$.$2$", settings.firmwareVersion),
                Lang.format("$1$.$2$.$3$", settings.monkeyVersion),
                settings.systemLanguage.toString(),
                settings.screenShape.toString(),
                settings.screenWidth,
                settings.screenHeight
            ]
        );
    }

    private function setHeader(key as String, value as Number or String) as Void {
        var headers = self.options[:headers] as Dictionary;
        headers[key] = value;
    }
}

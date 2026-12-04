using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.Communications as Comm;
using Toybox.StringUtil;
using Toybox.Time;
using Toybox.Lang;

class EstudioView extends Ui.View {

    // Area de texto pensada para la pantalla redonda de 280 px del Fenix 6X.
    hidden var TOP = 42;
    hidden var BOTTOM = 242;
    hidden var MARGIN_X = 46;
    hidden var FONTS = [Gfx.FONT_XTINY, Gfx.FONT_TINY, Gfx.FONT_SMALL];

    hidden var _fontIdx = 0;
    hidden var _raw = null;        // texto descargado
    hidden var _lines = null;      // [[texto, esTitulo], ...] ya ajustado al ancho
    hidden var _first = 0;         // primera linea visible
    hidden var _perScreen = 1;
    hidden var _status = "Cargando...";
    hidden var _loading = false;

    function initialize() {
        View.initialize();
    }

    function onShow() {
        if (_raw == null && !_loading) {
            load();
        }
    }

    // ---------- Red ----------

    function load() {
        if (_loading) {
            return;
        }
        _loading = true;
        _status = "Cargando...";
        Ui.requestUpdate();

        var headers = { "Accept" => "application/vnd.github+json" };
        if (Config.TOKEN.length() > 0) {
            headers["Authorization"] = "Bearer " + Config.TOKEN;
        }
        // El parametro t evita que alguna cache devuelva una version antigua.
        var url = Config.URL + "?ref=main&t=" + Time.now().value();
        Comm.makeWebRequest(url, null, {
            :method => Comm.HTTP_REQUEST_METHOD_GET,
            :headers => headers,
            :responseType => Comm.HTTP_RESPONSE_CONTENT_TYPE_JSON
        }, method(:onReceive));
    }

    function onReceive(code as Lang.Number, data as Null or Lang.ByteArray or Lang.Dictionary or Lang.String or Toybox.PersistedContent.Iterator) as Void {
        _loading = false;
        if (code == 200 && data instanceof Lang.Dictionary && data["content"] != null) {
            _raw = decode(data["content"]);
            _lines = null;
            _first = 0;
            _status = "";
        } else {
            _status = errorText(code);
        }
        Ui.requestUpdate();
    }

    // GitHub entrega el archivo en base64, en lineas de 60 caracteres.
    // Cada linea se decodifica por separado y luego se arma el texto UTF-8.
    hidden function decode(b64) {
        var bytes = []b;
        var rest = b64;
        while (rest != null) {
            var nl = rest.find("\n");
            var chunk;
            if (nl == null) {
                chunk = rest;
                rest = null;
            } else {
                chunk = rest.substring(0, nl);
                rest = rest.substring(nl + 1, rest.length());
            }
            if (chunk.length() > 0) {
                var part = StringUtil.convertEncodedString(chunk, {
                    :fromRepresentation => StringUtil.REPRESENTATION_STRING_BASE64,
                    :toRepresentation => StringUtil.REPRESENTATION_BYTE_ARRAY
                }) as Lang.ByteArray;
                bytes = bytes.addAll(part);
            }
        }
        return StringUtil.convertEncodedString(bytes, {
            :fromRepresentation => StringUtil.REPRESENTATION_BYTE_ARRAY,
            :toRepresentation => StringUtil.REPRESENTATION_STRING_PLAIN_TEXT
        });
    }

    hidden function errorText(code) {
        if (code == Comm.BLE_CONNECTION_UNAVAILABLE) {
            return "Sin conexion\ncon el telefono";
        }
        if (code == 404) {
            return "Archivo no\nencontrado (404)";
        }
        if (code == 403) {
            return "Limite de GitHub\nespera un rato";
        }
        if (code == 401) {
            return "Token invalido\n(401)";
        }
        return "Error " + code + "\nSTART: reintentar";
    }

    // ---------- Navegacion ----------

    function scroll(dir) {
        if (_lines == null) {
            return;
        }
        var nf = _first + dir * _perScreen;
        if (nf < 0) {
            nf = 0;
        }
        if (nf >= _lines.size()) {
            return;
        }
        _first = nf;
        Ui.requestUpdate();
    }

    function cycleFont() {
        _fontIdx = (_fontIdx + 1) % FONTS.size();
        _lines = null;
        _first = 0;
        Ui.requestUpdate();
    }

    // ---------- Dibujo ----------

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_BLACK);
        dc.clear();

        if (_raw == null) {
            dc.drawText(w / 2, h / 2, Gfx.FONT_TINY, _status,
                Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
            return;
        }

        var font = FONTS[_fontIdx];
        if (_lines == null) {
            _lines = wrap(dc, _raw, font, w - 2 * MARGIN_X);
        }
        var lh = Gfx.getFontHeight(font);
        _perScreen = (BOTTOM - TOP) / lh;
        if (_perScreen < 1) {
            _perScreen = 1;
        }

        var y = TOP;
        var last = _first + _perScreen;
        if (last > _lines.size()) {
            last = _lines.size();
        }
        for (var i = _first; i < last; i++) {
            var line = _lines[i];
            dc.setColor(line[1] ? Gfx.COLOR_YELLOW : Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
            dc.drawText(MARGIN_X, y, font, line[0], Gfx.TEXT_JUSTIFY_LEFT);
            y += lh;
        }

        // Encabezado: pagina actual o estado (cargando / error).
        var header;
        if (!_status.equals("")) {
            header = _status;
        } else if (_lines.size() == 0) {
            header = "(vacio)";
        } else {
            var pages = (_lines.size() + _perScreen - 1) / _perScreen;
            header = (_first / _perScreen + 1) + "/" + pages;
        }
        // En el encabezado solo cabe una linea.
        var nl = header.find("\n");
        if (nl != null) {
            header = header.substring(0, nl);
        }
        dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
        dc.drawText(w / 2, 10, Gfx.FONT_XTINY, header, Gfx.TEXT_JUSTIFY_CENTER);
    }

    // Divide el texto en lineas que caben en maxW pixeles.
    // Una linea que empieza con "# " es un titulo y se dibuja en amarillo.
    hidden function wrap(dc, text, font, maxW) {
        var out = [];
        var rest = text;
        while (rest != null) {
            var nl = rest.find("\n");
            var para;
            if (nl == null) {
                para = rest;
                rest = null;
            } else {
                para = rest.substring(0, nl);
                rest = rest.substring(nl + 1, rest.length());
            }
            if (para.length() > 0 && para.substring(para.length() - 1, para.length()).equals("\r")) {
                para = para.substring(0, para.length() - 1);
            }
            var title = false;
            if (para.length() >= 2 && para.substring(0, 2).equals("# ")) {
                title = true;
                para = para.substring(2, para.length());
            }
            if (para.length() == 0) {
                out.add(["", false]);
            } else {
                wrapParagraph(dc, para, font, maxW, title, out);
            }
        }
        return out;
    }

    hidden function wrapParagraph(dc, para, font, maxW, title, out) {
        var line = "";
        var rest = para;
        while (rest != null) {
            var sp = rest.find(" ");
            var word;
            if (sp == null) {
                word = rest;
                rest = null;
            } else {
                word = rest.substring(0, sp);
                rest = rest.substring(sp + 1, rest.length());
            }
            var cand = (line.length() == 0) ? word : line + " " + word;
            if (dc.getTextWidthInPixels(cand, font) <= maxW) {
                line = cand;
            } else {
                if (line.length() > 0) {
                    out.add([line, title]);
                }
                // Palabra mas ancha que la pantalla: se corta.
                while (word.length() > 1 && dc.getTextWidthInPixels(word, font) > maxW) {
                    var n = word.length() - 1;
                    while (n > 1 && dc.getTextWidthInPixels(word.substring(0, n), font) > maxW) {
                        n--;
                    }
                    out.add([word.substring(0, n), title]);
                    word = word.substring(n, word.length());
                }
                line = word;
            }
        }
        if (line.length() > 0) {
            out.add([line, title]);
        }
    }
}

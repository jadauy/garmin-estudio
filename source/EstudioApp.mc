using Toybox.Application as App;
using Toybox.WatchUi as Ui;

class EstudioApp extends App.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        var view = new EstudioView();
        return [view, new EstudioDelegate(view)];
    }
}

// Botones del Fenix 6X:
//   DOWN  -> pantalla siguiente
//   UP    -> pantalla anterior
//   START -> recargar desde GitHub
//   mantener UP (MENU) -> cambiar tamano de letra
//   BACK  -> salir
class EstudioDelegate extends Ui.BehaviorDelegate {

    hidden var _view;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() {
        _view.scroll(1);
        return true;
    }

    function onPreviousPage() {
        _view.scroll(-1);
        return true;
    }

    function onSelect() {
        _view.load();
        return true;
    }

    function onMenu() {
        _view.cycleFont();
        return true;
    }
}

/*
 *	Author: [DMCL] Keystone
 *	Routes a phone dialog mouse press to the wind-sharing drawer, roster, scrollbar, or action buttons.
 *
 *	Arguments:
 *		0: MSS Smartphone display <DISPLAY>
 *		1: Mouse button index <NUMBER>
 *
 *	Return Value: None
 *
 *	Example:
 *		[_display, 0] call MSS_Wind_fnc_drawerClick
 */

params ["_display", "_button"];
if (_button != 0) exitWith {};

getMousePosition params ["_mouseX", "_mouseY"];
private _containsCursor = {
    params ["_left", "_top", "_width", "_height"];
    _mouseX >= _left && {_mouseX < _left + _width} &&
    {_mouseY >= _top} && {_mouseY < _top + _height}
};
private _playClick = {playSoundUI ["a3\ui_f\data\sound\rscbutton\soundclick.wss", 0.25]};

ctrlPosition (_display displayCtrl 8082) params ["_x", "_y", "_w", "_h"];
private _hamburger = [_x + 0.236 * _w, _y + 0.186 * _h, 0.047 * _w, 0.072 * _h];
if (_hamburger call _containsCursor) exitWith {
    call _playClick;
    [_display] call MSS_Wind_fnc_toggleDrawer;
};

private _ui = _display getVariable "MSS_Wind_ui";
_ui set ["scrollGrab", -1];
if ((ctrlPosition (_ui get "send")) call _containsCursor) exitWith {
    [_display] call MSS_Wind_fnc_send;
};

private _drawer = _ui get "drawer";
if (!ctrlShown _drawer) exitWith {};

private _track = _ui get "scrollTrack";
if (ctrlShown _track && {(ctrlPosition _track) call _containsCursor}) exitWith {
    private _thumbBounds = ctrlPosition (_ui get "scrollThumb");
    private _grab = if (_thumbBounds call _containsCursor) then {
        _mouseY - (_thumbBounds # 1)
    } else {
        (_thumbBounds # 3) / 2
    };
    _ui set ["scrollGrab", _grab];
    [_display, _mouseY] call MSS_Wind_fnc_dragRoster;
};

private _rows = _ui get "rows";
private _row = _rows findIf {(ctrlPosition _x) call _containsCursor};
if (_row >= 0) exitWith {
    private _offset = _ui get "offset";
    private _source = (_ui get "players") param [_offset + _row, objNull];
    if (!isNull _source) then {
        call _playClick;
        _ui set ["selected", _source];
        [_display, _offset] call MSS_Wind_fnc_renderRoster;
        [_display] call MSS_Wind_fnc_updateStatus;
    };
};

if ((ctrlPosition (_ui get "link")) call _containsCursor) exitWith {
    [_display] call MSS_Wind_fnc_requestLink;
};
if ((ctrlPosition (_ui get "unlink")) call _containsCursor) exitWith {
    private _link = localNamespace getVariable ["MSS_Wind_link", []];
    if (_link isNotEqualTo []) then {
        call _playClick;
        [true] call MSS_Wind_fnc_clearLink;
    };
};

if ((ctrlPosition _drawer) call _containsCursor) exitWith {};
[_display] call MSS_Wind_fnc_toggleDrawer;

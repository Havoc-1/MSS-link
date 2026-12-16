/*
 *	Author: [DMCL] Keystone
 *	Runs stock phone setup, then attaches the wind-sharing controls and dialog mouse handlers.
 *
 *	Arguments:
 *		0: MSS Smartphone display <DISPLAY>
 *
 *	Return Value: None
 *
 *	Example:
 *		[_display] call MSS_Wind_fnc_phoneOnLoad
 */

params ["_display"];
[_display, false] call MSS_LRF_fnc_ballistics_mouseDown;
_this call MSS_Wind_fnc_originalPhoneOnLoad;
if (!hasInterface || {focusOn != player}) exitWith {};

ctrlPosition (_display displayCtrl 8082) params ["_x", "_y", "_w", "_h"];
private _drawerX = _x + 0.229 * _w;
private _drawerY = _y + 0.262 * _h;

private _drawer = _display ctrlCreate ["ctrlControlsGroupNoScrollbars", -1];
_drawer ctrlSetPosition [_drawerX, _drawerY, 0.235 * _w, 0.438 * _h];
_drawer ctrlCommit 0;

private _addControl = {
    params ["_class", "_label", "_left", "_top", "_width", "_height", ["_fontSize", 0.033]];
    private _control = _display ctrlCreate [_class, -1, _drawer];
    _control ctrlSetPosition [_left * _w, _top * _h, _width * _w, _height * _h];
    _control ctrlSetFont "RobotoCondensed";
    _control ctrlSetFontHeight (_fontSize * _h);
    if (_label != "") then {_control ctrlSetText _label};
    _control ctrlCommit 0;
    _control ctrlEnable false;
    _control
};

["MSS_Wind_DrawerBackground", "", 0, 0, 0.235, 0.438] call _addControl;
private _title = ["RscText", "Wind Sharing", 0.012, 0.019, 0.211, 0.056, 0.043] call _addControl;
_title ctrlSetTextColor [0.38, 0.85, 0.87, 1];
private _status = ["RscText", "", 0.012, 0.083, 0.211, 0.050] call _addControl;
private _reading = ["RscText", "", 0.012, 0.130, 0.211, 0.044] call _addControl;
_drawer ctrlShow false;

private _rows = [];
private _rowHeight = 0.157 * _h / 4;
private _rosterY = _drawerY + 0.184 * _h;
for "_i" from 0 to 3 do {
    private _row = _display ctrlCreate ["MSS_Wind_RosterRow", -1];
    _row ctrlSetPosition [_drawerX + 0.012 * _w, _rosterY + _i * _rowHeight, 0.194 * _w, _rowHeight];
    _row ctrlSetFont "RobotoCondensed";
    _row ctrlSetFontHeight (0.031 * _h);
    _row ctrlCommit 0;
    _row ctrlEnable false;
    _row ctrlShow false;
    _rows pushBack _row;
};

// Use the same passive controls and dialog-level hit testing as the roster rows.
private _actions = [["Link", 0.012], ["Unlink", 0.120]] apply {
    _x params ["_label", "_left"];
    private _action = _display ctrlCreate ["MSS_Wind_DrawerAction", -1];
    _action ctrlSetPosition [_drawerX + _left * _w, _drawerY + 0.353 * _h, 0.103 * _w, 0.067 * _h];
    _action ctrlSetFont "RobotoCondensed";
    _action ctrlSetFontHeight (0.033 * _h);
    _action ctrlSetText _label;
    _action ctrlCommit 0;
    _action ctrlEnable false;
    _action ctrlShow false;
    _action
};
_actions params ["_linkButton", "_unlink"];

private _scrollTrack = _display ctrlCreate ["RscText", -1];
_scrollTrack ctrlSetPosition [_drawerX + 0.208 * _w, _rosterY, 0.015 * _w, 0.157 * _h];
_scrollTrack ctrlSetBackgroundColor [0.10, 0.17, 0.18, 1];
_scrollTrack ctrlCommit 0;
_scrollTrack ctrlEnable false;
_scrollTrack ctrlShow false;

private _scrollThumb = _display ctrlCreate ["RscText", -1];
_scrollThumb ctrlSetBackgroundColor [0.38, 0.85, 0.87, 1];
_scrollThumb ctrlEnable false;
_scrollThumb ctrlShow false;

// Draw over the clear right end of the original Bluetooth footer.
private _send = _display ctrlCreate ["MSS_Wind_DrawerAction", -1];
_send ctrlSetPosition [_x + 0.646 * _w, _y + 0.704 * _h, 0.114 * _w, 0.043 * _h];
_send ctrlSetFont "RobotoCondensed";
_send ctrlSetFontHeight (0.033 * _h);
_send ctrlSetText "Send Wind";
_send ctrlCommit 0;
_send ctrlEnable false;

_display setVariable ["MSS_Wind_ui", createHashMapFromArray [
    ["drawer", _drawer], ["status", _status], ["reading", _reading],
    ["rows", _rows], ["scrollTrack", _scrollTrack], ["scrollThumb", _scrollThumb],
    ["scrollGrab", -1], ["players", []], ["offset", 0], ["selected", objNull],
    ["link", _linkButton], ["unlink", _unlink], ["send", _send]
]];

_display displayAddEventHandler ["MouseButtonDown", { _this call MSS_Wind_fnc_drawerClick }];
_display displayAddEventHandler ["MouseButtonUp", {
    params ["_display", "_button"];
    // Release the stock wind dial as well as the companion scrollbar.
    [_display, false] call MSS_LRF_fnc_ballistics_mouseDown;
    if (_button == 0) then {(_display getVariable "MSS_Wind_ui") set ["scrollGrab", -1]};
}];
_display displayAddEventHandler ["MouseMoving", {
    params ["_display"];
    [_display, (getMousePosition) # 1] call MSS_Wind_fnc_dragRoster;
}];
_display displayAddEventHandler ["MouseZChanged", {
    params ["_display", "_change"];
    private _ui = _display getVariable "MSS_Wind_ui";
    private _track = _ui get "scrollTrack";
    if (!ctrlShown _track || {_change == 0}) exitWith {};

    private _rows = _ui get "rows";
    private _left = ctrlPosition (_rows # 0) # 0;
    ctrlPosition _track params ["_trackX", "_top", "_width", "_height"];
    getMousePosition params ["_mouseX", "_mouseY"];
    if (_mouseX < _left || {_mouseX >= _trackX + _width} || {_mouseY < _top} ||
        {_mouseY >= _top + _height}) exitWith {};

    private _offset = (_ui get "offset") + ([1, -1] select (_change > 0));
    [_display, _offset] call MSS_Wind_fnc_renderRoster;
}];
[_display] call MSS_Wind_fnc_updateStatus;

/*
 *	Author: [DMCL] Keystone
 *	Opens or closes Wind Sharing and refreshes the eligible player roster when opening.
 *
 *	Arguments:
 *		0: MSS Smartphone display <DISPLAY>
 *
 *	Return Value: None
 *
 *	Example:
 *		[_display] call MSS_Wind_fnc_toggleDrawer
 */

params ["_display"];
[_display, false] call MSS_LRF_fnc_ballistics_mouseDown;
private _ui = _display getVariable "MSS_Wind_ui";
private _drawer = _ui get "drawer";
private _rows = _ui get "rows";
private _drawerControls = _rows + [_ui get "link", _ui get "unlink"];
private _scrollTrack = _ui get "scrollTrack";
private _scrollThumb = _ui get "scrollThumb";
_ui set ["scrollGrab", -1];
if (ctrlShown _drawer) exitWith {
    {_x ctrlShow false} forEach _drawerControls;
    _scrollTrack ctrlShow false;
    _scrollThumb ctrlShow false;
    _drawer ctrlShow false;
    {if (!isNull _x) then {_x ctrlShow true}} forEach (_ui getOrDefault ["hiddenWindControls", []]);
    _ui deleteAt "hiddenWindControls";
};

// Populate the chooser when the drawer opens, including for late joiners.
private _players = call MSS_Wind_fnc_eligiblePlayers;
_ui set ["players", _players];
_ui set ["selected", objNull];
[_display, 0] call MSS_Wind_fnc_renderRoster;
[_display] call MSS_Wind_fnc_updateStatus;

// MSS draws parts of its wind dial above the drawer. Suspend the dial and its drag zone
// while the chooser is open, then restore only controls that were visible beforehand.
private _dragZone = localNamespace getVariable ["MSSLRF_ballistics_dragZone", controlNull];
private _windControls = (allControls _display) select {
    ctrlShown _x && {_x isEqualTo _dragZone ||
        {toLowerANSI (ctrlClassName _x) in ["wind_clock", "indicator_wind", "indicator_dragzone"]}}
};
{_x ctrlShow false} forEach _windControls;
_ui set ["hiddenWindControls", _windControls];
_drawer ctrlShow true;
{_x ctrlShow true} forEach _drawerControls;
private _scrollable = count _players > count _rows;
_scrollTrack ctrlShow _scrollable;
_scrollThumb ctrlShow _scrollable;

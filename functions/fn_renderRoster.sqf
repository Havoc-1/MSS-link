/*
 *	Author: [DMCL] Keystone
 *	Draws roster rows and the scrollbar thumb at the requested offset.
 *
 *	Arguments:
 *		0: MSS Smartphone display <DISPLAY>
 *		1: Requested row offset <NUMBER>
 *
 *	Return Value: None
 *
 *	Example:
 *		[_display, 0] call MSS_Wind_fnc_renderRoster
 */

params ["_display", "_requestedOffset"];
private _ui = _display getVariable "MSS_Wind_ui";
private _rows = _ui get "rows";
private _players = _ui get "players";
private _selected = _ui get "selected";
private _maxOffset = (count _players - count _rows) max 0;
private _offset = ((round _requestedOffset) max 0) min _maxOffset;
_ui set ["offset", _offset];

{
    private _unit = _players param [_offset + _forEachIndex, objNull];
    private _highlight = !isNull _unit && {_unit isEqualTo _selected};
    _x ctrlSetText (if (isNull _unit) then {""} else {name _unit});
    _x ctrlSetBackgroundColor ([[0.04, 0.05, 0.06, 1], [0.13, 0.40, 0.43, 1]] select _highlight);
} forEach _rows;

if (_maxOffset > 0) then {
    ctrlPosition (_ui get "scrollTrack") params ["_left", "_top", "_width", "_height"];
    private _thumbHeight = _height * ((count _rows / count _players) max 0.18);
    private _thumbTop = _top + (_height - _thumbHeight) * (_offset / _maxOffset);
    private _thumb = _ui get "scrollThumb";
    _thumb ctrlSetPosition [_left, _thumbTop, _width, _thumbHeight];
    _thumb ctrlCommit 0;
};

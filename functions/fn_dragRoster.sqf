/*
 *	Author: [DMCL] Keystone
 *	Converts a scrollbar drag into a player roster offset while the thumb is grabbed.
 *
 *	Arguments:
 *		0: MSS Smartphone display <DISPLAY>
 *		1: Cursor Y position in UI coordinates <NUMBER>
 *
 *	Return Value: None
 *
 *	Example:
 *		[_display, (getMousePosition) # 1] call MSS_Wind_fnc_dragRoster
 */

params ["_display", "_mouseY"];
private _ui = _display getVariable "MSS_Wind_ui";
private _grab = _ui get "scrollGrab";
if (_grab < 0) exitWith {};

ctrlPosition (_ui get "scrollTrack") params ["_left", "_top", "_width", "_height"];
private _travel = _height - (ctrlPosition (_ui get "scrollThumb") # 3);
private _maxOffset = count (_ui get "players") - count (_ui get "rows");
if (_travel <= 0 || {_maxOffset <= 0}) exitWith {};

private _offset = (_mouseY - _top - _grab) / _travel * _maxOffset;
[_display, _offset] call MSS_Wind_fnc_renderRoster;

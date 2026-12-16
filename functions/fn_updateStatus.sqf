/*
 *	Author: [DMCL] Keystone
 *	Refreshes the pairing status, shared reading, and action button colors on the phone.
 *
 *	Arguments:
 *		0: MSS Smartphone display <DISPLAY>
 *
 *	Return Value: None
 *
 *	Example:
 *		[_display] call MSS_Wind_fnc_updateStatus
 */

params ["_display"];
if (isNull _display) exitWith {};

private _ui = _display getVariable ["MSS_Wind_ui", createHashMap];
if (count _ui == 0) exitWith {};

private _status = _ui get "status";
private _reading = _ui get "reading";
private _link = localNamespace getVariable ["MSS_Wind_link", []];
private _linked = _link isNotEqualTo [];
private _canChoose = isMultiplayer && {player call MSS_Wind_fnc_hasPhone};

private _actionColors = [[0.10, 0.11, 0.12, 1], [0.13, 0.28, 0.30, 1]];
(_ui get "link") ctrlSetBackgroundColor (_actionColors select _canChoose);
(_ui get "unlink") ctrlSetBackgroundColor (_actionColors select _linked);
(_ui get "send") ctrlSetBackgroundColor (_actionColors # 0);
_reading ctrlSetText "";

if (!_canChoose && {!_linked}) exitWith {
    _status ctrlSetText (["Multiplayer only", "MSS Smartphone required"] select isMultiplayer);
};
if (!_linked) exitWith {
    _status ctrlSetText "Using manual wind";
    private _selected = _ui get "selected";
    if (!isNull _selected) then {_reading ctrlSetText format ["Selected: %1", name _selected]};
};

_link params ["_id", "_receiver", "_sender"];
if !([_receiver, _sender] call MSS_Wind_fnc_canLink) exitWith {_status ctrlSetText "Linked player unavailable"};
if (localNamespace getVariable ["MSS_Wind_paused", false]) exitWith {
    private _peer = [_sender, _receiver] select (player == _sender);
    _status ctrlSetText format ["Out of range: %1", name _peer];
    if (player == _sender) then {
        (_ui get "send") ctrlSetBackgroundColor (_actionColors # 1);
        _reading ctrlSetText "Press Send Wind within 20 m";
    } else {
        _reading ctrlSetText "Using manual wind";
    };
};
if (_sender == player) exitWith {
    (_ui get "send") ctrlSetBackgroundColor (_actionColors # 1);
    _status ctrlSetText format ["Sending to %1", name _receiver];
};

_status ctrlSetText format ["Receiving from %1", name _sender];
private _sample = call MSS_Wind_fnc_activeSample;
if (_sample isEqualTo []) exitWith {_reading ctrlSetText "Waiting for wind"};

_sample params ["_bearing", "_speed1"];
private _unit = "m/s";
if !(missionNamespace getVariable ["MSSLRF_windMetric", true]) then {
    _unit = "mph";
    _speed1 = _speed1 / 0.44704;
};
_reading ctrlSetText format ["%1°  |  Wind 1: %2 %3", (round _bearing) mod 360, _speed1 toFixed 1, _unit];

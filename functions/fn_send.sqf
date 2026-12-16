/*
 *	Author: [DMCL] Keystone
 *	Sends a Wind 1 reading to the paired shooter, or holds it for retry after a range failure or timeout.
 *
 *	Arguments:
 *		0: MSS Smartphone display <DISPLAY>
 *
 *	Return Value: None
 *
 *	Example:
 *		[_display] call MSS_Wind_fnc_send
 */

params ["_display"];
if (isRemoteExecuted || {!alive player} || {focusOn != player} || {!(player call MSS_LRF_fnc_ballistics_canShow)}) exitWith {};

private _link = localNamespace getVariable ["MSS_Wind_link", []];
if (_link isEqualTo []) exitWith {};
_link params ["_token", "_receiver", "_sender"];
if (_sender != player || {!([_receiver, _sender] call MSS_Wind_fnc_canLink)}) exitWith {};

private _held = localNamespace getVariable ["MSS_Wind_held", []];
private _sample = if (_held isEqualTo []) then {
    [_display] call MSS_Wind_fnc_readPhoneWind
} else {
    _held # 0
};
if (_sample isEqualTo []) exitWith {};

playSoundUI ["a3\ui_f\data\sound\rscbutton\soundclick.wss", 0.25];
private _attempt = (localNamespace getVariable ["MSS_Wind_attempt", 0]) + 1;
localNamespace setVariable ["MSS_Wind_attempt", _attempt];
if (_receiver distance _sender > 20) exitWith {
    localNamespace setVariable ["MSS_Wind_held", [_sample, _attempt, -2]];
    localNamespace setVariable ["MSS_Wind_paused", true];
    [findDisplay 8080] call MSS_Wind_fnc_updateStatus;
    ["Out of Range - Unable to send data"] call MSS_Wind_fnc_showNotice;
    [_receiver, "cut", _token, [_attempt]] call MSS_Wind_fnc_peerEvent;
};

localNamespace setVariable ["MSS_Wind_held", [_sample, _attempt, diag_tickTime + 6]];
[_receiver, "reading", _token, [_attempt, _sample]] call MSS_Wind_fnc_peerEvent;

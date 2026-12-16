/*
 *	Author: [DMCL] Keystone
 *	Asks the selected player to pair as the local shooter's spotter.
 *
 *	Arguments:
 *		0: MSS Smartphone display <DISPLAY>
 *
 *	Return Value: None
 *
 *	Example:
 *		[_display] call MSS_Wind_fnc_requestLink
 */

params ["_display"];
if (!isMultiplayer || {!(player call MSS_Wind_fnc_hasPhone)}) exitWith {};

private _link = localNamespace getVariable ["MSS_Wind_link", []];
if (_link isNotEqualTo []) exitWith {
    _link params ["_id", "_receiver", "_sender"];
    private _peer = [_receiver, _sender] select (player == _receiver);
    [format ["Already linked to %1", name _peer]] call MSS_Wind_fnc_showNotice;
};

private _ui = _display getVariable "MSS_Wind_ui";
private _source = _ui get "selected";
if (isNull _source) exitWith {["Choose a teammate to link."] call MSS_Wind_fnc_showNotice};
if !([player, _source] call MSS_Wind_fnc_canLink) exitWith {
    ["Player unavailable. Reopen Wind Sharing to refresh."] call MSS_Wind_fnc_showNotice;
};
if ((localNamespace getVariable ["MSS_Wind_pendingLink", []]) isNotEqualTo []) exitWith {};

private _offer = [] call MSS_Wind_fnc_newNonce;
localNamespace setVariable ["MSS_Wind_pendingLink", ["seeking", player, _source, [_offer], diag_tickTime + 6]];
[format ["Requesting a wind link to %1…", name _source]] call MSS_Wind_fnc_showNotice;
[_source, "offer", [_offer]] call MSS_Wind_fnc_peerEvent;

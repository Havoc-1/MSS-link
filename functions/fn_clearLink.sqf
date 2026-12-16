/*
 *	Author: [DMCL] Keystone
 *	Clears local pairing, pending requests, and wind readings. Can notify the paired player.
 *
 *	Arguments:
 *		0: Notify the paired player <BOOLEAN> (default: false)
 *		1: Show the local unlink notice <BOOLEAN> (default: true)
 *
 *	Return Value: None
 *
 *	Example:
 *		[true] call MSS_Wind_fnc_clearLink
 */

params [["_tellPeer", false], ["_showNotice", true]];
private _link = localNamespace getVariable ["MSS_Wind_link", []];
localNamespace setVariable ["MSS_Wind_link", []];
localNamespace setVariable ["MSS_Wind_pendingLink", []];
localNamespace setVariable ["MSS_Wind_sample", []];
localNamespace setVariable ["MSS_Wind_paused", false];
localNamespace setVariable ["MSS_Wind_attempt", 0];
localNamespace setVariable ["MSS_Wind_held", []];

if (_link isEqualTo []) exitWith {};
_link params ["_token", "_shooter", "_spotter"];
private _peer = [_shooter, _spotter] select (player == _shooter);
if (_tellPeer && {player in [_shooter, _spotter]} && {_peer in allPlayers}) then {
    [_peer, "unlink", _token] call MSS_Wind_fnc_peerEvent;
};
[findDisplay 8080] call MSS_Wind_fnc_updateStatus;
if (_showNotice) then {["Wind link ended."] call MSS_Wind_fnc_showNotice};

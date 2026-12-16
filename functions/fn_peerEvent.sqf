/*
 *	Author: [DMCL] Keystone
 *	Sends a versioned wind-sharing message to the client that controls the target player.
 *
 *	Arguments:
 *		0: Target player <OBJECT>
 *		1: Peer action <STRING>
 *		2: Offer or link token <ARRAY>
 *		3: Action payload <ARRAY> (default: [])
 *
 *	Return Value: None
 *
 *	Example:
 *		[_partner, "unlink", _token] call MSS_Wind_fnc_peerEvent
 */

params ["_target", "_action", "_token", ["_payload", []]];
if (isNull _target) exitWith {};
["MSS_Wind_Peer_v2", [_action, player, _target, _token, _payload], _target] call CBA_fnc_targetEvent;

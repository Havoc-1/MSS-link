/*
 *	Author: [DMCL] Keystone
 *	Checks whether two distinct, connected players are alive, on the same side, and carrying MSS Smartphones.
 *
 *	Arguments:
 *		0: First player <OBJECT>
 *		1: Second player <OBJECT>
 *
 *	Return Value: Whether the two players are eligible <BOOLEAN>
 *
 *	Example:
 *		[player, _spotter] call MSS_Wind_fnc_canLink
 */

params ["_first", "_second"];
_first != _second && {_first in allPlayers} && {_second in allPlayers} &&
{_first call MSS_Wind_fnc_hasPhone} &&
{_second call MSS_Wind_fnc_hasPhone} && {side group _first == side group _second}

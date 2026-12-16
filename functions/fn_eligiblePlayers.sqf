/*
 *	Author: [DMCL] Keystone
 *	Lists the connected players eligible to pair with the local player in multiplayer.
 *
 *	Arguments:
 *		None
 *
 *	Return Value: Eligible player units <ARRAY>
 *
 *	Example:
 *		call MSS_Wind_fnc_eligiblePlayers
 */

if (!isMultiplayer) exitWith {[]};
allPlayers select {[_x, player] call MSS_Wind_fnc_canLink}

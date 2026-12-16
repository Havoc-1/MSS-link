/*
 *	Author: [DMCL] Keystone
 *	Registers the server-controlled range hint and the local notice sounds in CBA Addon Options.
 *
 *	Arguments:
 *		None
 *
 *	Return Value: None
 *
 *	Example:
 *		call MSS_Wind_fnc_initSettings
 */

[
    "MSS_Wind_showSpotterOutOfRange",
    "CHECKBOX",
    ["Show spotter out-of-range hint", "Show the shooter a text notice when a wind send fails beyond 20 m."],
    "MSS Smartphone Wind Sharing",
    true,
    1
] call CBA_fnc_addSetting;

[
    "MSS_Wind_playNoticeSounds",
    "CHECKBOX",
    ["Play notice sounds", "Play wind-sharing notice sounds on this client."],
    "MSS Smartphone Wind Sharing",
    true,
    2
] call CBA_fnc_addSetting;

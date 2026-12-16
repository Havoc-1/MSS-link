/*
 *	Author: [DMCL] Keystone
 *	Displays a local ACE structured-text notice and plays the configured notice sound.
 *
 *	Arguments:
 *		0: Notice text <STRING>
 *		1: Use the confirmation sound <BOOLEAN> (default: false)
 *		2: Show the text <BOOLEAN> (default: true)
 *
 *	Return Value: None
 *
 *	Example:
 *		["Wind sent.", true] call MSS_Wind_fnc_showNotice
 */

params ["_message", ["_confirmed", false, [true]], ["_showText", true, [true]]];
if (!hasInterface || {_message isEqualTo ""}) exitWith {};
if (_showText) then {
    [composeText [_message]] call ace_common_fnc_displayTextStructured;
};

if !(missionNamespace getVariable ["MSS_Wind_playNoticeSounds", true]) exitWith {};
private _sound = ["a3\ui_f\data\sound\cfgingameui\hint.wss", "a3\sounds_f\sfx\blip1.wss"] select _confirmed;
playSoundUI [_sound, [0.35, 0.55] select _confirmed];

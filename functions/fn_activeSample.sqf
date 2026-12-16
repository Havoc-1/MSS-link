/*
 *	Author: [DMCL] Keystone
 *	Returns the accepted wind reading while the local shooter has a valid, active link.
 *
 *	Arguments:
 *		None
 *
 *	Return Value: [Compass bearing in degrees, Wind 1 in m/s] <ARRAY>, or [] if unavailable
 *
 *	Example:
 *		call MSS_Wind_fnc_activeSample
 */

private _sample = localNamespace getVariable ["MSS_Wind_sample", []];
if (_sample isEqualTo [] || {localNamespace getVariable ["MSS_Wind_paused", false]}) exitWith {[]};
if (!alive player || {focusOn != player} || {!(player call MSS_LRF_fnc_ballistics_canShow)}) exitWith {[]};

private _link = localNamespace getVariable ["MSS_Wind_link", []];
if (_link isEqualTo []) exitWith {[]};
_link params ["_id", "_receiver", "_sender"];
if (_receiver != player || {!([_receiver, _sender] call MSS_Wind_fnc_canLink)}) exitWith {[]};
_sample

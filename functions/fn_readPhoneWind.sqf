/*
 *	Author: [DMCL] Keystone
 *	Reads the phone's current wind direction and Wind 1, converting them to compass degrees and m/s.
 *
 *	Arguments:
 *		0: MSS Smartphone display <DISPLAY>
 *
 *	Return Value: [Compass bearing in degrees, Wind 1 in m/s] <ARRAY>, or [] if invalid
 *
 *	Example:
 *		[_display] call MSS_Wind_fnc_readPhoneWind
 */

params ["_display"];

private _speedControl1 = localNamespace getVariable ["MSSLRF_ballistics_windSpeed1", controlNull];
private _compassControl = localNamespace getVariable ["MSSLRF_ballistics_direction", controlNull];
private _speedText1 = ctrlText _speedControl1;
if ((_speedText1 splitString ".") isEqualTo []) exitWith {
    ["Enter a wind speed before sending."] call MSS_Wind_fnc_showNotice;
    []
};

private _bearing = (MSSLRF_Computer_data getOrDefault ["windDirection", 3]) * 30;
private _usesCompass = !isNull _compassControl && {ctrlParent _compassControl == _display};
if (!_usesCompass) then {_bearing = _bearing + getDir player};
_bearing = (_bearing + 360) mod 360;

private _speed1 = parseNumber _speedText1;
if !(missionNamespace getVariable ["MSSLRF_windMetric", true]) then {
    _speed1 = _speed1 * 0.44704;
};

if (!finite _bearing || {!finite _speed1} || {_speed1 < 0}) exitWith {
    ["Enter a valid wind speed before sending."] call MSS_Wind_fnc_showNotice;
    []
};
[_bearing, _speed1]

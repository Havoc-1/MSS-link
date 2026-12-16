/*
 *	Author: [DMCL] Keystone
 *	Runs the stock RAPTAR range handler and displays shared Wind 1 in the WS field when available.
 *
 *	Arguments:
 *		0: Append the stock range unit symbol <BOOLEAN> (default: false)
 *
 *	Return Value: Stock handler result, if any
 *
 *	Example:
 *		[false] call MSS_Wind_fnc_raptarLaserKey
 */

private _sample = call MSS_Wind_fnc_activeSample;
if (_sample isEqualTo [] || {!(localNamespace getVariable ["MSSLRF_AceCheck", false])} ||
    {!(focusOn call MSS_LRF_fnc_ballistics_allowed)}) exitWith {
    _this call MSS_Wind_fnc_originalRaptarLaserKey
};

private _result = _this call MSS_Wind_fnc_originalRaptarLaserKey;
private _property = localNamespace getVariable ["MSSLRF_Rsc_prop", controlNull];
if (ctrlText _property == "WS") then {
    private _speed = _sample # 1;
    if !(missionNamespace getVariable ["MSSLRF_windMetric", true]) then {
        _speed = _speed / 0.44704;
    };
    private _display = localNamespace getVariable ["MSSLRF_Rsc_distance", controlNull];
    _display ctrlSetText (_speed toFixed 1);
};
if (isNil "_result") exitWith {};
_result

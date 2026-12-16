/*
 *	Author: [DMCL] Keystone
 *	Overrides wind direction and Wind 1 with the active shared reading before calling the stock MSS solver.
 *
 *	Arguments:
 *		0: Target range in meters <NUMBER>
 *		1: Direction of fire in degrees <NUMBER>
 *		2: Inclination angle in degrees <NUMBER>
 *		3: Weapon bank <NUMBER>
 *		4: Wind direction on a 12-hour clock <NUMBER> (optional)
 *		5: Wind 1 in m/s <NUMBER> (optional)
 *		6: Wind 2 in m/s <NUMBER> (optional)
 *
 *	Return Value: Stock MSS ballistic solution <ARRAY>
 *
 *	Example:
 *		[_range, _heading, _inclination, _bank] call MSS_Wind_fnc_solution
 */

private _sample = call MSS_Wind_fnc_activeSample;
if (_sample isEqualTo []) exitWith {_this call MSS_Wind_fnc_originalSolution};

_sample params ["_bearing", "_speed1"];
private _heading = _this param [1, 0];
// The SPEAR supplies its own wind clock based on the weapon bearing.
if (count _this == 5) then {
    private _weaponVector = player weaponDirection (currentWeapon player);
    _heading = (_weaponVector # 0) atan2 (_weaponVector # 1);
};

private _arguments = +_this;
_arguments set [4, ((_bearing - _heading + 720) mod 360) / 30];
_arguments set [5, _speed1];
_arguments call MSS_Wind_fnc_originalSolution

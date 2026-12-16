/*
 *	Author: [DMCL] Keystone
 *	Checks whether a living player carries an MSS Smartphone in inventory or an assigned slot.
 *
 *	Arguments:
 *		0: Unit to check <OBJECT> (passed directly)
 *
 *	Return Value: Whether the unit is a living player with an MSS Smartphone <BOOLEAN>
 *
 *	Example:
 *		player call MSS_Wind_fnc_hasPhone
 */

!isNull _this && {isPlayer _this} && {alive _this} &&
{"MSS_Smartphone" in items _this || {"MSS_Smartphone" in assignedItems _this}}

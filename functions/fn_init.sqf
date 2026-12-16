/*
 *	Author: [DMCL] Keystone
 *	Registers the multiplayer client event and starts checking for stale requests, readings, and partners.
 *
 *	Arguments:
 *		None
 *
 *	Return Value: None
 *
 *	Example:
 *		call MSS_Wind_fnc_init
 */

if (!isMultiplayer || {!hasInterface} || {isRemoteExecuted}) exitWith {};

["MSS_Wind_Peer_v2", MSS_Wind_fnc_clientEvent] call CBA_fnc_addEventHandler;

[{
    private _link = localNamespace getVariable ["MSS_Wind_link", []];
    if (_link isNotEqualTo [] && {!(player in (_link select [1, 2])) ||
        {!([_link # 1, _link # 2] call MSS_Wind_fnc_canLink)}}) exitWith {
        [true] call MSS_Wind_fnc_clearLink;
    };

    private _pending = localNamespace getVariable ["MSS_Wind_pendingLink", []];
    if (_pending isNotEqualTo []) then {
        _pending params ["_state", "_shooter", "_spotter", "_token", "_deadline"];
        private _ownUnit = [_shooter, _spotter] select (_state == "challenging");
        private _eligible = player == _ownUnit && {[_shooter, _spotter] call MSS_Wind_fnc_canLink};
        if (!_eligible || {diag_tickTime >= _deadline}) then {
            localNamespace setVariable ["MSS_Wind_pendingLink", []];
            if (_state == "confirming" && {player == _shooter} && {_spotter in allPlayers}) then {
                [_spotter, "unlink", _token] call MSS_Wind_fnc_peerEvent;
            };
            if (_state != "challenging") then {
                private _message = ["Wind source unavailable.", "No wind link reply. Check the spotter's companion build."] select _eligible;
                [_message] call MSS_Wind_fnc_showNotice;
            };
        };
    };

    private _held = localNamespace getVariable ["MSS_Wind_held", []];
    if (_held isNotEqualTo [] && {(_held # 2) >= 0} && {diag_tickTime >= (_held # 2)}) then {
        localNamespace setVariable ["MSS_Wind_held", [_held # 0, _held # 1, -1]];
        ["No wind reply. Press Send Wind to retry."] call MSS_Wind_fnc_showNotice;
    };
}, 1] call CBA_fnc_addPerFrameHandler;

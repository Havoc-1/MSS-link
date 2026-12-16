/*
 *	Author: [DMCL] Keystone
 *	Handles pairing, wind transfer, range failures, acknowledgements, and unlinking on the receiving client.
 *
 *	Arguments:
 *		0: Peer action <STRING>
 *		1: Sending player <OBJECT>
 *		2: Target player <OBJECT>
 *		3: Offer or link token <ARRAY>
 *		4: Action payload <ARRAY>
 *
 *	Return Value: None
 *
 *	Example:
 *		["reading", _spotter, player, _token, [_attempt, _sample]] call MSS_Wind_fnc_clientEvent
 */

params [
    ["_action", "", [""]], ["_from", objNull, [objNull]],
    ["_to", objNull, [objNull]], ["_token", [], [[]]], ["_payload", [], [[]]]
];
if (isNull player || {_to != player} || {!local _to} || {isNull _from} || {_from == _to}) exitWith {};

private _pending = localNamespace getVariable ["MSS_Wind_pendingLink", []];
private _link = localNamespace getVariable ["MSS_Wind_link", []];
private _eligible = [_from, _to] call MSS_Wind_fnc_canLink;
private _isNonce = {_this isEqualTypeArray [0, 0, 0, 0]};
private _activate = {
    params ["_shooter", "_spotter"];
    [false, false] call MSS_Wind_fnc_clearLink;
    localNamespace setVariable ["MSS_Wind_link", [_token, _shooter, _spotter]];
    [findDisplay 8080] call MSS_Wind_fnc_updateStatus;
    private _message = if (player == _shooter) then {
        format ["Now receiving wind from %1.", name _spotter]
    } else {
        format ["Now spotting for %1.", name _shooter]
    };
    [_message, true] call MSS_Wind_fnc_showNotice;
};

// An offer is only a request. Both units must return a privately delivered nonce
// before either side can use the resulting token for a reading or unlink.
switch _action do {
    case "offer": {
        if (!_eligible || {count _token != 1} || {!((_token # 0) call _isNonce)}) exitWith {};
        if (_link isNotEqualTo [] || {_pending isNotEqualTo []}) exitWith {
            [_from, "busy", _token] call MSS_Wind_fnc_peerEvent;
        };
        private _challenge = _token + [[] call MSS_Wind_fnc_newNonce];
        localNamespace setVariable ["MSS_Wind_pendingLink", ["challenging", _from, _to, _challenge, diag_tickTime + 6]];
        [_from, "challenge", _challenge] call MSS_Wind_fnc_peerEvent;
    };
    case "busy";
    case "challenge": {
        if !(_eligible && {_pending isNotEqualTo []} && {(_pending # 0) == "seeking"} &&
            {(_pending # 1) == _to} && {(_pending # 2) == _from} &&
            {(_token param [0, []]) isEqualTo (_pending # 3 # 0)}) exitWith {};
        if (_action == "busy") exitWith {
            localNamespace setVariable ["MSS_Wind_pendingLink", []];
            [format ["%1 already has a wind link or request.", name _from]] call MSS_Wind_fnc_showNotice;
        };
        if (count _token != 2 || {!((_token # 1) call _isNonce)}) exitWith {};
        localNamespace setVariable ["MSS_Wind_pendingLink", ["confirming", _to, _from, _token, diag_tickTime + 6]];
        [_from, "proof", _token] call MSS_Wind_fnc_peerEvent;
    };
    case "proof";
    case "linked": {
        if (!_eligible || {_pending isEqualTo []} || {_token isNotEqualTo (_pending # 3)}) exitWith {};
        _pending params ["_state", "_shooter", "_spotter"];
        if ([_state, _shooter, _spotter] isEqualTo ["challenging", _from, _to] && {_action == "proof"}) exitWith {
            [_shooter, _spotter] call _activate;
            [_shooter, "linked", _token] call MSS_Wind_fnc_peerEvent;
        };
        if ([_state, _shooter, _spotter] isEqualTo ["confirming", _to, _from] && {_action == "linked"}) then {
            [_shooter, _spotter] call _activate;
        };
    };
    case "unlink": {
        if (_pending isNotEqualTo [] && {count _token == 2} && {_token isEqualTo (_pending # 3)} &&
            {[_to, _from] isEqualTo (_pending select [1, 2]) ||
                {[_from, _to] isEqualTo (_pending select [1, 2])}}) then {
            localNamespace setVariable ["MSS_Wind_pendingLink", []];
        };
        if (_link isNotEqualTo [] && {_token isEqualTo (_link # 0)} &&
            {_from in (_link select [1, 2])} && {_to in (_link select [1, 2])}) then {
            [] call MSS_Wind_fnc_clearLink;
        };
    };
    case "reading";
    case "cut";
    case "accepted";
    case "range": {
        if (!_eligible || {_link isEqualTo []} || {_token isNotEqualTo (_link # 0)}) exitWith {};
        _link params ["", "_shooter", "_spotter"];
        _payload params [["_attempt", 0, [0]], ["_sample", [], [[]]]];
        if (!finite _attempt || {_attempt <= 0} || {_attempt != floor _attempt}) exitWith {};

        if (_action in ["reading", "cut"]) exitWith {
            if (_to != _shooter || {_from != _spotter} ||
                {_attempt <= (localNamespace getVariable ["MSS_Wind_attempt", 0])}) exitWith {};
            if (_action == "reading" && {!(_sample isEqualTypeArray [0, 0]) ||
                {_sample findIf {!finite _x || {_x < 0}} >= 0} || {_sample # 0 >= 360}}) exitWith {};
            localNamespace setVariable ["MSS_Wind_attempt", _attempt];

            if (_action == "cut" || {_shooter distance _spotter > 20}) exitWith {
                localNamespace setVariable ["MSS_Wind_paused", true];
                localNamespace setVariable ["MSS_Wind_sample", []];
                [findDisplay 8080] call MSS_Wind_fnc_updateStatus;
                private _showHint = missionNamespace getVariable ["MSS_Wind_showSpotterOutOfRange", true];
                ["Spotter out of Range", false, _showHint] call MSS_Wind_fnc_showNotice;
                if (_action == "reading") then {
                    [_spotter, "range", _token, [_attempt]] call MSS_Wind_fnc_peerEvent;
                };
            };
            localNamespace setVariable ["MSS_Wind_paused", false];
            localNamespace setVariable ["MSS_Wind_sample", _sample];
            [findDisplay 8080] call MSS_Wind_fnc_updateStatus;
            [format ["Wind received from %1.", name _spotter], true] call MSS_Wind_fnc_showNotice;
            [_spotter, "accepted", _token, [_attempt]] call MSS_Wind_fnc_peerEvent;
        };

        if (_to != _spotter || {_from != _shooter}) exitWith {};
        private _held = localNamespace getVariable ["MSS_Wind_held", []];
        if (_held isEqualTo [] || {(_held # 1) != _attempt} || {(_held # 2) == -2}) exitWith {};
        if (_action == "range") exitWith {
            // A late range rejection still pauses the current pair; it cannot affect a newer send.
            localNamespace setVariable ["MSS_Wind_held", [_held # 0, _attempt, -2]];
            localNamespace setVariable ["MSS_Wind_paused", true];
            [findDisplay 8080] call MSS_Wind_fnc_updateStatus;
            ["Out of Range - Unable to send data"] call MSS_Wind_fnc_showNotice;
        };
        if ((_held # 2) <= diag_tickTime) exitWith {};
        localNamespace setVariable ["MSS_Wind_held", []];
        localNamespace setVariable ["MSS_Wind_paused", false];
        [findDisplay 8080] call MSS_Wind_fnc_updateStatus;
        [format ["Wind sent to %1.", name _shooter], true] call MSS_Wind_fnc_showNotice;
    };
};

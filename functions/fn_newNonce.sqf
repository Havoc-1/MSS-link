/*
 *	Author: [DMCL] Keystone
 *	Generates a nonce for a targeted pairing offer or challenge.
 *
 *	Arguments:
 *		None
 *
 *	Return Value: Four random integers <ARRAY>
 *
 *	Example:
 *		call MSS_Wind_fnc_newNonce
 */

// Keep these values in targeted messages. They prove the peer received the challenge.
[floor random 16777216, floor random 16777216, floor random 16777216, floor random 16777216]

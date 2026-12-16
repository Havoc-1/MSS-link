# MSS Smartphone Wind Sharing

An Arma 3 companion addon that lets a spotter send wind direction and **Wind Speed 1** from their MSS Smartphone to a shooter's MSS laser rangefinder (LRF / Ballistic Computer). The shooter chooses their spotter from the phone.

## Requirements

- Arma 3 **2.16 or later**
- [CBA_A3](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997)
- [ACE3](https://steamcommunity.com/sharedfiles/filedetails/?id=463939057)
- [Modern Sniper Systems](https://steamcommunity.com/sharedfiles/filedetails/?id=3564392635)

## Features

- One active pair per player. Either player can unlink from the phone.
- Scrollable roster of living teammates carrying an MSS Smartphone. Reopen the drawer to pick up newly eligible players, JIP compatible.
- Works across the stock MARS-L, RAPTAR S, SPEAR, Impact 4000, and Maztech X4; the shooter keeps their local Wind 2.
- A 20 m range limit for sending and recieving data.
- ACE notifications with a server option for the shooter's out-of-range hint for sending data and a client option for notification sounds

## How to use

1. **Shooter** — Open the phone with the MSS **Open Smartphone** binding or **ACE Self-Interaction → Equipment → Open MSS Smartphone**. Select **☰ → Wind Sharing**, choose the spotter, and press **Link**.
2. **Spotter** — Close the drawer to use the stock wind dial. Set the direction and **Wind 1**, then press **Send Wind** in the bottom-right corner. The shooter's client acknowledges the reading and both players get feedback via hint and sound (if enabled).
3. **Shooter** — Press your range key. The MSS solver uses the shared direction and Wind 1 for that range. The drawer shows the last accepted reading in your configured units.
4. **Either player** — Press **Unlink** in the drawer to clear the pair and discard any held reading.

A send beyond **20 m** pauses the link. The spotter gets **Out of Range - Unable to send data**. The shooter returns to manual wind and sees **Spotter out of Range** when the server option is enabled. Move within range and press **Send Wind** again to deliver the held reading. Once that reading is acknowledged, the next press sends the spotter's current settings.

## Addon options

Open **Addon Options → MSS Smartphone Wind Sharing**. Both options default to on.

| Option | Scope | Effect |
| --- | --- | --- |
| **Show spotter out-of-range hint** | Server | Shows the shooter's out-of-range text. The cutoff and spotter warning still apply when disabled. |
| **Play notice sounds** | Client | Plays wind-sharing notice sounds for that player. Phone button clicks still play. |


## How it works

```text
SHOOTER CLIENT                                    SPOTTER CLIENT
Choose spotter           -- offer / proof ------> Verify and reserve pair
Confirm link             <-- challenge / linked -- Confirm pair
Check range, accept wind <-- reading / cut ------ Snapshot bearing and Wind 1
Acknowledge or reject    -- accepted / range ---> Clear or hold snapshot
Range with shared wind                            Retry from Send Wind
```

Both clients keep their own link state. [Peer events](addons/smartphone/functions/fn_peerEvent.sqf) use `CBA_fnc_targetEvent` to address the paired player. The game server relays those messages through CBA. The companion registers no server-side wind handler.

1. **Pair** — [Request Link](addons/smartphone/functions/fn_requestLink.sqf) starts the handshake. [The peer event handler](addons/smartphone/functions/fn_clientEvent.sqf) checks eligibility, pairing tokens, and send attempt numbers. Each client reserves one slot.
2. **Send and receive** — [Send Wind](addons/smartphone/functions/fn_send.sqf) holds a snapshot of the compass bearing and Wind 1. Both clients check the 20 m limit. The shooter stores an accepted sample locally and the spotter clears the held sample after acknowledgement.
3. **Range and clean up** — [The solver wrapper](addons/smartphone/functions/fn_solution.sqf) converts the bearing to the shooter's wind clock and calls the original MSS solver. New pairs start with manual wind. Unlinking, death, disconnect, unit or side changes, and loss of the phone clear the pairing.

## Troubleshooting

| What you see | What to check |
| --- | --- |
| Player missing from the roster | Both players must be alive, on the same side, and carry an MSS Smartphone. Reopen the drawer to refresh it. |
| **No wind link reply** | Check that both players loaded the same companion build and that the dedicated server has CBA. |
| **Send Wind** looks inactive | The shooter must link to the spotter first. Only the spotter can send. |
| **No wind reply** | The reading is held locally. Press **Send Wind** again to retry. |

## License

MIT

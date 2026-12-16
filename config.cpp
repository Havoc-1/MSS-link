class CfgPatches {
    class mss_wind_smartphone {
        name = "MSS Smartphone Wind Sharing";
        requiredVersion = 2.16;
        requiredAddons[] = {"MSS_LRF_ace", "ace_common", "cba_common", "cba_events", "cba_settings", "cba_xeh"};
        units[] = {};
        weapons[] = {};
    };
};

class Extended_PreInit_EventHandlers {
    class MSS_Wind {
        init = "call MSS_Wind_fnc_initSettings";
    };
};

class RscText;

class MSS_Wind_DrawerBackground: RscText {
    colorBackground[] = {0.06, 0.075, 0.085, 1};
};

class MSS_Wind_RosterRow: RscText {
    colorDisabled[] = {1, 1, 1, 1};
};

class MSS_Wind_DrawerAction: MSS_Wind_RosterRow {
    style = 2;
};

class CfgFunctions {
    class MSS_LRF {
        class Ballistics {
            class ballistics_onLoad {
                file = "\mss_wind\addons\smartphone\functions\fn_phoneOnLoad.sqf";
            };
            class ballistics_solution {
                file = "\mss_wind\addons\smartphone\functions\fn_solution.sqf";
            };
        };
        class Raptar {
            class Raptar_laserKey {
                file = "\mss_wind\addons\smartphone\functions\fn_raptarLaserKey.sqf";
            };
        };
    };

    class MSS_Wind {
        class Smartphone {
            file = "\mss_wind\addons\smartphone\functions";
            class init {postInit = 1;};
            class initSettings {};
            class clientEvent {};
            class peerEvent {};
            class clearLink {};
            class newNonce {};
            class eligiblePlayers {};
            class canLink {};
            class hasPhone {};
            class activeSample {};
            class send {};
            class readPhoneWind {};
            class toggleDrawer {};
            class drawerClick {};
            class dragRoster {};
            class renderRoster {};
            class requestLink {};
            class updateStatus {};
            class showNotice {};
            class originalPhoneOnLoad {
                file = "\MSS\MSS_LRF\Ballistics\fn_ballistics_onLoad.sqf";
            };
            class originalSolution {
                file = "\MSS\MSS_LRF\Ballistics\fn_ballistics_solution.sqf";
            };
            class originalRaptarLaserKey {
                file = "\MSS\MSS_LRF\Raptar\fn_Raptar_laserKey.sqf";
            };
        };
    };
};

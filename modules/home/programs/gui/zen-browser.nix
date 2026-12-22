{ inputs, ... }:
let
  mkExtension = addonName: addonId: {
    name = addonId;
    value = {
      install_url = "https://addons.mozilla.org/en-US/firefox/downloads/latest/${addonName}/latest.xpi";
      installation_mode = "normal_installed";
      private_browsing = true;
    };
  };
  extensions = [
    (mkExtension "ublock-origin" "uBlock0@raymondhill.net")
    (mkExtension "consent-o-matic" "gdpr@cavi.au.dk")
    (mkExtension "proton-pass" "78272b6fa58f4a1abaac99321d503a20@proton.me")
    (mkExtension "proton-vpn-firefox-extension" "vpn@proton.ch")
    (mkExtension "darkreader" "addon@darkreader.org")
    (mkExtension "absolute-enable-right-click" "{9350bc42-47fb-4598-ae0f-825e3dd9ceba}")
    (mkExtension "youtube-no-translation" "{9a3104a2-02c2-464c-b069-82344e5ed4ec}")
  ];
in
{
  imports = [ inputs.zen-browser.homeModules.default ];

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
    policies = {
      DisableAppUpdate = true;
      DisableTelemetry = true;
      DisablePocket = true;
      DisableFeedbackCommands = true;
      DisableFirefoxStudies = true;
      NoDefaultBookmarks = true;
      OfferToSaveLogins = false;
      PasswordManagerEnabled = false;
      HardwareAcceleration = true;
      SearchSuggestEnabled = false;
      HttpsOnlyMode = "enabled";
      EnableTrackingProtection = {
        Value = true;
        Locked = true;
        Category = "strict";
      };
      DNSOverHTTPS = {
        Enabled = true;
        Locked = true;
        ProviderURL = "https://dns.quad9.net/dns-query";
      };
      ExtensionSettings = builtins.listToAttrs extensions;
      "3rdparty".Extensions = {
        "uBlock0@raymondhill.net" = {
          toOverwrite = {
            filterLists = [
              "user-filters"
              "ublock-filters"
              "ublock-badware"
              "ublock-privacy"
              "ublock-unbreak"
              "ublock-quick-fixes"
              "easylist"
              "easyprivacy"
              "urlhaus-1"
              "plowe-0"
              "fanboy-cookiemonster"
              "easylist-annoyances"
              "ublock-annoyances"
              "adguard-cookies"
              "adguard-spyware-url"
            ];
          };
        };
      };
      SearchEngines = {
        Default = "DuckDuckGo";
        PreventInstalls = true;
        Remove = [
          "Bing"
          "Google"
          "Perplexity"
          "Wikipedia (en)"
        ];
        Add = [
          {
            Name = "YouTube";
            URLTemplate = "https://www.youtube.com/results?search_query={searchTerms}";
            Method = "GET";
            IconURL = "https://www.google.com/s2/favicons?domain=youtube.com&sz=128";
            Alias = "yt";
          }
          {
            Name = "Wikipedia";
            URLTemplate = "https://en.wikipedia.org/wiki/Special:Search?search={searchTerms}";
            Method = "GET";
            IconURL = "https://www.google.com/s2/favicons?domain=wikipedia.org&sz=128";
            Alias = "wk";
          }
          {
            Name = "Nix Packages";
            URLTemplate = "https://search.nixos.org/packages?query={searchTerms}";
            Method = "GET";
            IconURL = "https://raw.githubusercontent.com/NixOS/nixos-artwork/refs/heads/master/logo/nix-snowflake-colours.svg";
            Alias = "nxp";
          }
          {
            Name = "Nix Options";
            URLTemplate = "https://search.nixos.org/options?query={searchTerms}";
            Method = "GET";
            IconURL = "https://raw.githubusercontent.com/NixOS/nixos-artwork/refs/heads/master/logo/nix-snowflake-colours.svg";
            Alias = "nxo";
          }
        ];
      };
    };
    profiles.default = {
      isDefault = true;
      spacesForce = true;
      pinsForce = true;
      settings = {
        "zen.welcome-screen.seen" = true;
        "zen.workspaces.continue-where-left-off" = true;
        "zen.view.compact.enable-at-startup" = true;
        "zen.view.compact.hide-tabbar" = true;
        "zen.view.experimental-no-window-controls" = true;
        "zen.urlbar.behavior" = "float";
        # Open script-created popup windows, such as Google OAuth, in tabs.
        "browser.link.open_newwindow" = 3;
        "browser.link.open_newwindow.restriction" = 0;
      };
      mods = [
        "e122b5d9-d385-4bf8-9971-e137809097d0" # No Top Sites
        "4ab93b88-151c-451b-a1b7-a1e0e28fa7f8" # No Sidebar Scrollbar
        "7190e4e9-bead-4b40-8f57-95d852ddc941" # Tab title fixes
        "803c7895-b39b-458e-84f8-a521f4d7a064" # Hide Inactive Workspaces
        "906c6915-5677-48ff-9bfc-096a02a72379" # Floating Status Bar
      ];
      pins = {
        "YouTube" = {
          url = "https://youtube.com";
          isEssential = true;
          position = 101;
        };
        "Proton Mail" = {
          url = "https://mail.proton.me";
          isEssential = true;
          position = 102;
        };
        "Whatsapp" = {
          url = "https://web.whatsapp.com/";
          isEssential = true;
          position = 103;
        };
        "GitHub" = {
          url = "https://github.com";
          isEssential = true;
          position = 104;
        };
        "ChatGPT" = {
          url = "https://chatgpt.com";
          isEssential = true;
          position = 105;
        };
        "Reddit" = {
          url = "https://reddit.com";
          isEssential = true;
          position = 106;
        };
      };
      spaces = {
        "Personal" = {
          position = 1000;
          icon = "🏠";
        };
        "Dev" = {
          position = 2000;
          icon = "💻";
        };
        "Study" = {
          position = 3000;
          icon = "📚";
        };
        "Work" = {
          position = 4000;
          icon = "💼";
        };
        "Shopping" = {
          position = 5000;
          icon = "🛒";
        };
      };
    };
  };
}

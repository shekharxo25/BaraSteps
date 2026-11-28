# Building the iPhone app on Codemagic

Windows can't build iOS apps, so the iPhone build runs on Codemagic's Macs. Config: `codemagic.yaml` at the repo root
(github.com/shekharxo25/BaraSteps), one level above `barasteps/`; its paths are prefixed with `barasteps/`.

| Workflow | When | What it proves |
|---|---|---|
| `ios-unsigned` | Every push and pull request | Flutter analyze and tests, the Swift widget-core tests, and an unsigned iOS build of the app with its widgets (dev flavor) |
| `ios-testflight` | Start it by hand | A signed prod IPA, uploaded to TestFlight |

## One-time setup
1. **The code is on GitHub** at `shekharxo25/BaraSteps` (repo root holds `codemagic.yaml`, `barasteps/` and `brand/`).
2. **Add the app in Codemagic.** codemagic.io › Add application › GitHub › `shekharxo25/BaraSteps` › choose
   "codemagic.yaml" as the configuration. Run `ios-unsigned` once; it needs no Apple setup.
3. **For TestFlight**, in addition:
   - App Store Connect › Users and Access › Integrations › create an API key with **App Manager** access.
   - Codemagic › Team settings › Team integrations › Developer Portal › Manage keys › add it, named
     **`BaraSteps ASC key`** (or change `integrations.app_store_connect` in `codemagic.yaml` to your name).
   - Codemagic › Code signing identities: add or let Codemagic fetch an **App Store distribution certificate** and
     **App Store profiles for both** `com.barasteps.barasteps` and `com.barasteps.barasteps.widgets`
     (the extension needs its own profile; Codemagic matches it from the main bundle id).
   - The app record exists; its **Apple ID** (6840391516) is set as `APP_STORE_APPLE_ID` in `codemagic.yaml`.
   - If you change the bundle-ID prefix (`app/ios/Flavors/*.xcconfig`), change `bundle_identifier` here too.

## Notes
- Both workflows run `barasteps/tool/ios/add_widget_target.rb` first. It adds the BaraWidgets extension, the flavors and the
  local Swift package to the Xcode project on the build machine, so the project in Git stays as it is.
- Flutter is pinned to 3.41.4, the version the app is tested with locally.
- TestFlight upload counts no build minutes; Codemagic does it after the build.

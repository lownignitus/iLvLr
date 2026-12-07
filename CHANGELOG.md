# iLvLr Changelog

## Unreleased

### Documentation

- Add a README ([183eb99](https://github.com/lownignitus/iLvLr/commit/183eb99a54ef4cd863a7546c40f5137c00e142aa))

## [3.4.0] - December 07, 2026

### Bug Fixes

- Keep other windows from covering the inspect side panel ([2f37635](https://github.com/lownignitus/iLvLr/commit/2f376353c07620143aec7d04b52909e65fe1f68d))

### New Features

- Show the inspected player's average in a side panel ([b5431a5](https://github.com/lownignitus/iLvLr/commit/b5431a5e7a04cba286493e65b5428f2f03e2a5da))
- Add the inspect side panel template ([a509c69](https://github.com/lownignitus/iLvLr/commit/a509c6942547c5b597f8c619287cd46030c8be1a))

## [3.3.0] - December 06, 2026

### New Features

- Show item levels and enchant/gem markers on the inspect frame ([2e620e2](https://github.com/lownignitus/iLvLr/commit/2e620e251cd4b36c16565a20fc791d3e3eb1d4bc))

### Refactored

- Draw per pane, with slot buttons looked up by name ([6335e09](https://github.com/lownignitus/iLvLr/commit/6335e09c65cff4e034b14327309ad72a8a1c14c2))
- Pass the unit to the socket, gem and enchant readers ([6d8f653](https://github.com/lownignitus/iLvLr/commit/6d8f653224a988293b25376bdc1d078197f98a80))

## [3.2.0] - December 05, 2026

### New Features

- Put About first and markers last in the options page ([2ed365a](https://github.com/lownignitus/iLvLr/commit/2ed365afbf50c825a12baf17c681224565bd7877))
- Explain the markers in the options page ([2d40562](https://github.com/lownignitus/iLvLr/commit/2d405620c5c4db51235ee8013b86255f46d9999d))
- Open the options page from /ilvlr ([9a25a08](https://github.com/lownignitus/iLvLr/commit/9a25a08005d943d9399a710750a861348a16a115))
- Show slash commands, version and authors in the options page ([fd3a624](https://github.com/lownignitus/iLvLr/commit/fd3a62477688f52ba9e8c7ca6bbba8009fd0ce2c))
- Add an iLvLr page to the game's AddOns options ([bb6b2d0](https://github.com/lownignitus/iLvLr/commit/bb6b2d0a48f04c83ebefcc7efafb8bba389fc013))

## [3.1.0] - December 05, 2026

### New Features

- Redraw when an enchant is applied ([5553b4f](https://github.com/lownignitus/iLvLr/commit/5553b4f11ff78aa90b05ae964c11aa5dae2affce))
- Use the Midnight enchant slots, only at max level ([df49fe8](https://github.com/lownignitus/iLvLr/commit/df49fe84310205cb6b29b6faddc7c6ac8236507c))

### Refactored

- Remove commented-out debug prints ([e9392bf](https://github.com/lownignitus/iLvLr/commit/e9392bfc2d484fbef96e5abe6a33d05a593a0522))
- Store settings in one iLvLrDB table ([0fc42c5](https://github.com/lownignitus/iLvLr/commit/0fc42c55a62632a34b69e9b75988c88302f4e433))
- Remove the unused iLvLrSettings and iRelicState ([4ce14b2](https://github.com/lownignitus/iLvLr/commit/4ce14b2fb28de477595929b709ba7f05d0380f19))

## [3.0.0] - December 05, 2026

### Bug Fixes

- Queue one redraw per frame for gear changes ([03f5eca](https://github.com/lownignitus/iLvLr/commit/03f5eca29e1149e4afb983fde87d4dfa0d7a120d))
- Compare against the average shown on the character pane ([b32e22e](https://github.com/lownignitus/iLvLr/commit/b32e22e92faeaec8eb892ec6168a3b9b12c920e4))
- Match slash command options case-insensitively ([876266a](https://github.com/lownignitus/iLvLr/commit/876266a15f0a471d65044277e7cab35b36f9e60a))
- Redraw item levels after toggling color ([8e2ede6](https://github.com/lownignitus/iLvLr/commit/8e2ede6890d52ed6b9c1e18f95d498dfe7d21247))
- Handle ADDON_LOADED only for iLvLr, then unregister ([f857da4](https://github.com/lownignitus/iLvLr/commit/f857da47f1465d3114709bf60616b487941312c1))
- Hide new durability frames when the toggle is off ([eda137c](https://github.com/lownignitus/iLvLr/commit/eda137ca787b613e4cf0a5702619d107fad43d75))
- Show low durability in yellow instead of cyan ([c147551](https://github.com/lownignitus/iLvLr/commit/c1475511b702b73a8cfbf336c6dc04827e2376fd))
- Cache durability frames when they are created ([32fab11](https://github.com/lownignitus/iLvLr/commit/32fab1135f0196c38277b13b45e0224bf2d3ddf1))
- Read enchant ID with LinkUtil.ExtractLink ([2ee3ef3](https://github.com/lownignitus/iLvLr/commit/2ee3ef33e78bc560841f581ba32d1ffbfb649e42))
- Count sockets and gems with C_Item instead of link parsing ([63cb919](https://github.com/lownignitus/iLvLr/commit/63cb91944a6b46f6e7e23002494ae93171aeb101))
- Stop relying on deprecation fallbacks for slot and spec info ([0cf75f7](https://github.com/lownignitus/iLvLr/commit/0cf75f793cffec7b72ff39752a8ebc610bff94bd))
- Use C_Item namespace for item info functions ([79f3daa](https://github.com/lownignitus/iLvLr/commit/79f3daa19c5f289fdd4e435299b1128bafa89c07))

### Documentation

- Match file header authors to the TOC format ([c353c70](https://github.com/lownignitus/iLvLr/commit/c353c70c595c1b51058480ac2565ade7b47e05ce))

### Maintenance

- Remove color codes and stale metadata, credit both authors ([52b5656](https://github.com/lownignitus/iLvLr/commit/52b5656a3d9897d76f156b7cdf71a401089eb751))
- Bump interface to 120107 for patch 12.1.7 ([fb36839](https://github.com/lownignitus/iLvLr/commit/fb36839adced7167bab7d49adcb1eecbd9c5af41))

### New Features

- Rename colour option to color, keep colour as alias ([dc69547](https://github.com/lownignitus/iLvLr/commit/dc695476d05c93d75b21ff86878f1b8d985fc379))

### Refactored

- Read the average and each item level once per pass ([fdfc725](https://github.com/lownignitus/iLvLr/commit/fdfc725c13c4c2c1d3bbd507d4ca3d071826cca4))
- Replace the four update passes with updateAll ([97069cd](https://github.com/lownignitus/iLvLr/commit/97069cd7bacf71180e1cd23e810d23299be86ee3))
- Use one slot table and an anchor lookup ([04457d4](https://github.com/lownignitus/iLvLr/commit/04457d41aa3d8ab8b23550b19685b04c998e4a69))
- Rename iLvLr.lua to Core.lua, load it last ([eb4ac37](https://github.com/lownignitus/iLvLr/commit/eb4ac377b51ccb09e9025ae490b72d340b4b917c))
- Move drawing and update passes into Display.lua ([698f472](https://github.com/lownignitus/iLvLr/commit/698f4726a3d63b7ceffe5c69ad5eac21352c5d48))
- Extract enchant rules into Enchants.lua ([56d5b79](https://github.com/lownignitus/iLvLr/commit/56d5b796acf5b93238427c53c2a74f51c94ab6c7))
- Move item data readers into ItemInfo.lua ([9fcec93](https://github.com/lownignitus/iLvLr/commit/9fcec930bf5227065e3dd93f808348892bb75be5))
- Move saved settings and /ilvlr into Settings.lua ([407621a](https://github.com/lownignitus/iLvLr/commit/407621a518de03f0ff2e7950565e7ec77be92430))
- Move slot and spec tables into Data.lua ([c8ebec1](https://github.com/lownignitus/iLvLr/commit/c8ebec1516d196b65b4be6f9f8b14c51ea8570bb))
- Read the authors from the TOC for /ilvlr ([79c6d77](https://github.com/lownignitus/iLvLr/commit/79c6d7781fabbd764a225eb655d4716439b46b08))
- Stop leaking durability values and the pane frame name ([cb12a11](https://github.com/lownignitus/iLvLr/commit/cb12a11d9fbed5052103fa3760e90db172fb0a7f))
- Remove dead code and the globals it created ([90961db](https://github.com/lownignitus/iLvLr/commit/90961db28e161779f1db0218cb44fdbb40222779))
- Move event handling and settings functions onto ns ([31ffed9](https://github.com/lownignitus/iLvLr/commit/31ffed9374a760ae6c63391dc59390255379ee85))
- Move drawing and update functions onto ns ([08cd75e](https://github.com/lownignitus/iLvLr/commit/08cd75e40373969a0922c11a871b0c57b1626b0f))
- Move data-reading functions onto ns, drop dead helpers ([eea9ee7](https://github.com/lownignitus/iLvLr/commit/eea9ee7ceef41dea3147945a9ea6c9211a14dca8))
- Use the addon namespace passed by the client ([1655693](https://github.com/lownignitus/iLvLr/commit/1655693a6931b0bd73234594dd7c51a8d7011624))
- Read the version from the TOC at runtime ([d1b6fd4](https://github.com/lownignitus/iLvLr/commit/d1b6fd4018775581a41503e733d953b84c7a0d70))
- Drop shirt and tabard from the slot tables ([633a69f](https://github.com/lownignitus/iLvLr/commit/633a69f6ba5109cefb3e47ecabfb8b26942a584d))
- Remove belt buckle tooltip scanner ([24ff92f](https://github.com/lownignitus/iLvLr/commit/24ff92fb91c167f3fff4a7f10c0c1cfdba29db32))

---
*Generated by git-cliff*

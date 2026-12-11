# Release setup (one-time) and how releases work

Release = push a tag: `git tag v0.2.0 && git push --tags`.
`.github/workflows/release.yml` then tests → builds `Poputnyk.exe` (Nuitka) → packages the
zip → signs (if configured) → GitHub Release → Nexus Mods → Steam Workshop (if enabled).
Each publishing job is skipped automatically until its settings exist, so you can turn them on
one at a time.

## 1. Nexus Mods (automated upload)
Nexus's official GitHub Action (`Nexus-Mods/upload-action`) uses their v3 API, which Nexus
labels as still in evaluation — expect occasional changes; the workflow pins a tag.

1. Create the mod page manually on Nexus and upload a first version of the main file by hand
   (the API can only add *new versions* to an existing file).
2. Find the **file ID** (and mod ID) as described in the upload-action README.
3. Nexus → Site preferences → API Keys → copy your personal API key.
4. GitHub repo → Settings → Secrets and variables → Actions:
   - Secret `NEXUSMODS_API_KEY`
   - Variable `NEXUSMODS_FILE_ID`
5. Tick the AI-content tags on the mod page (AI-generated voices, AI-assisted code).

## 2. Steam Workshop — read this first
Important limits, verify before enabling:
- Officially, Stalker 2 Workshop items are created and updated from **Zone Kit's
  "Steam Workshop Upload" button**, which packages Zone Kit mods (paks/game features).
- UE4SS mods (our Lua/C++ bridge) live in `Stalker2\Binaries\Win64\ue4ss\Mods` and an
  external app is needed for the AI. **Neither can be delivered or run from a Workshop folder.**
  So a Workshop item can only carry the pak part (if we ever have one) plus a pointer to the
  full download. Treat Nexus/GitHub as the main channel.
- Whether a Workshop item updated via SteamCMD (instead of Zone Kit) is loaded correctly by
  the game is **unverified**. Test with a private (hidden) item first.

If we still want it automated:
1. Create the item once with Zone Kit (visibility: hidden). Note its `publishedfileid`.
2. Use a dedicated Steam account that owns Stalker 2, with Steam Guard enabled.
3. Run `steamcmd +login <user>` once locally, enter the Guard code, then base64-encode
   `steamcmd/config/config.vdf` (buildalon/upload-steam explains this) — that is `STEAM_CONFIG`.
4. Secrets: `STEAM_USERNAME`, `STEAM_CONFIG`. Variables: `STEAM_WORKSHOP_ITEM_ID`,
   `STEAM_WORKSHOP_ENABLED=true`.
5. The config.vdf login token expires occasionally — re-create it when the job fails on login.

## 3. Free code signing (SignPath Foundation)
Free for open-source projects: public repo, OSI licence, builds on GitHub Actions, so the
signature proves the exe was built from the published source.
1. Apply at signpath.org (Foundation programme) with the repo URL.
2. After approval add secret `SIGNPATH_API_TOKEN` and variables `SIGNPATH_ORGANIZATION_ID`,
   `SIGNPATH_PROJECT_SLUG`, `SIGNPATH_POLICY_SLUG`.
3. Check the input names against the current `signpath/github-action-submit-signing-request`
   docs when setting it up.
Even signed, new files may show SmartScreen warnings until reputation builds. Unsigned
alternative: publish a VirusTotal link with every release and report false positives to
Microsoft (Defender submission portal) and AV vendors.

## 4. UE4SS C++ build in CI (Phase 2.2+)
Secret `UEPSEUDO_TOKEN`: fine-grained token of a GitHub account linked to Epic Games
(needed for the UEPseudo submodule). Without it CI ships only the Lua bridge.

## 5. Release checklist (manual)
- [ ] Tested in-game on current patch, UE4SS version noted in changelog
- [ ] `CHANGELOG.md` updated
- [ ] Tag pushed, all jobs green
- [ ] VirusTotal scan link added to the Nexus description
- [ ] Nexus page: requirements (UE4SS) and installation steps up to date
- [ ] If the release contains parts of Danyo123's Zone Companion: Donation Points **off** for it,
      credit + link to his mod page in README and on the Nexus page (docs/outreach/danyo123.md)

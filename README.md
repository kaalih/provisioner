# Provisioner

A World of Warcraft addon for the Forever client. It tells you what to buy,
pick up or train where you stand, because something later in your leveling
needs it.

## Installing

1. Open the [Releases](https://github.com/kaalih/provisioner/releases) page and
   download `Provisioner-<version>.zip` from the newest release (not the
   "Source code" archives).
2. Unzip it into your client's `Interface\AddOns` folder, so that you end up
   with `Interface\AddOns\Provisioner\Provisioner.toc`.
3. Restart the game, or `/reload` if it was already running, and check that
   Provisioner is ticked in the AddOns list on the character screen.

TomTom is optional: Provisioner uses it for waypoints when it is installed.

To update, delete the old `Interface\AddOns\Provisioner` folder and unzip the
new release in its place. Your settings and Plan are kept, since they live in
`WTF`, not in the addon folder.

### Running from a clone

For development, point `Interface\AddOns\Provisioner` at the repo's
`Provisioner/` folder with a junction (`mklink /J`). The TOC's version then
shows as `@project-version@`, which the release build replaces.

## Releasing

Releases are built by `.github/workflows/release.yml` when a version tag is
pushed. Nothing is published to CurseForge or Wago.

1. In `CHANGELOG.md`, rename `## [Unreleased]` to `## [X.Y.Z] - YYYY-MM-DD`
   and add a fresh, empty `## [Unreleased]` above it. Merge that to `main`.
2. Tag the merge commit and push the tag:

   ```sh
   git checkout main && git pull
   git tag vX.Y.Z
   git push origin vX.Y.Z
   ```

3. The workflow runs the tests, builds `Provisioner-X.Y.Z.zip` with
   `Provisioner/` as the addon root (no specs or docs), replaces
   `@project-version@` in the TOC with `X.Y.Z`, and creates the GitHub Release
   with that zip attached and the matching CHANGELOG section as its notes.
   A tag with a hyphen, such as `v0.2.0-beta1`, makes a prerelease.

To build a zip without releasing, run the **Release** workflow by hand from
the Actions tab; the zip appears as a workflow artifact. Locally (Linux,
macOS or Git Bash), `scripts/package.sh 0.1.0` writes `dist/Provisioner-0.1.0.zip`.

## Development

See `AGENTS.md` for the layout and how tests run, and `tools/data/README.md`
for how the curated data is generated.

## Licence

Provisioner is free software under the GNU General Public License v3.0 (see
`LICENSE`). Its curated data is generated from
[ForeverDB](https://github.com/foreverfraddons/forever-db), which is GPL-3.0 too.

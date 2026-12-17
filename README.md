# TV Time releases

[Downloads and release notes](https://github.com/tv-time-app/tv-time/releases) · [Source](https://github.com/tv-time-app/tv-time) · [Native builder](https://github.com/tv-time-app/tv-time-builder)

1. Run Prepare desktop preview with the complete reviewed app commit ID. The pinned builder tests and builds macOS arm64, Windows x86_64 and Linux x86_64.
2. Download the workflow artifacts to a clean directory with `gh run download RUN_ID --dir DIRECTORY --pattern "tv-time-*" --pattern archive-checksums` and check SHA256SUMS. Flatten the artifact directories before signing. Verify the workflow result, inspect archive contents and test the applications before signing.
3. With the app checked out in the sibling directory named app, run `./sign.sh v0.4.0 FULL_APP_SHA /absolute/path/to/archives` using OpenSSL 3 or newer. Set TV_TIME_SIGNING_KEY to an absolute path outside the repository. Keep an offline backup of this key. The script checks the version, source and builder IDs and public key, then signs each versioned archive digest with Ed25519.
4. Create a prerelease on tv-time-app/tv-time at the corresponding vX.Y.Z tag with the three archives, their .sig files and SHA256SUMS. Keep the previous release marked as latest while packaging installers. Check the uploaded hashes. List OS signing status and any untested behavior in the release notes.

The app validates each update using the embedded public key. Its signature covers the UTF-8 bytes of the tag, filename and lowercase SHA-256 hex digest separated by single spaces with no trailing newline. This signature is independent of platform code signing.

## Native installers

After publishing signed update archives, dispatch the [installer workflow](https://github.com/tv-time-app/tv-time-builder/actions/workflows/installers.yml) for the same tag. Download the three installer artifacts into a clean folder, inspect the packages and fetch the corresponding app tag locally. Run `./sign-installers.sh v0.4.0 /absolute/path/to/installers` and attach the installers, detached signatures and INSTALLER-SHA256SUMS to the existing release. Preserve the original archives and signatures for automatic updates. AppImage users through 0.7.1 should replace the AppImage manually once. Starting with 0.8.0, the Linux updater needs the AppImage and its signature to be available at promotion.


## Promote and verify

Check all six payloads, their six signatures and both manifests against the uploaded bytes before marking the release stable and latest. Confirm that the public [update endpoint](https://api.github.com/repositories/1499400851/releases/latest) returns the expected tag. Run [Verify live desktop updates](https://github.com/tv-time-app/tv-time-builder/actions/workflows/verify-update.yml) with the previous and latest tags to exercise actual installation and restart. The [AppImage check](https://github.com/tv-time-app/tv-time-builder/actions/workflows/verify-appimage.yml) uses a disposable build of the specified revision so the new updater can be tested immediately against the published image.

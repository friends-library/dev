# Swift CI image

The Swift workflows use `ghcr.io/friends-library/swift-ci:6.3.1`, built from
`.github/docker/swift-ci/Dockerfile`. It contains Ubuntu 24.04, Swift 6.3.1, SwiftFormat
0.58.5, and compiler/system dependencies. No application source or prewarmed application
builds are included. API jobs retain their existing Actions build caches.

The `swift-docker-image` workflow publishes Linux amd64 images when the Dockerfile or
publisher changes on master, or when manually dispatched from master. It tags images with
the Swift version and source commit, checks the installed tools, and verifies that the
published image can be pulled without credentials.

## First publication

Publish the image before expecting the updated Swift jobs to pass:

1. Merge the Dockerfile and publisher first, or merge the complete migration and expect
   the first consumer run to fail until publication finishes.
2. Wait for the publisher to create `friends-library/swift-ci`. GitHub packages default to
   private on first publication, even when the source repository is public.
3. In <https://github.com/orgs/friends-library/packages/container/swift-ci/settings>,
   change the package visibility to Public. No repository credentials are needed by
   consumers after that. The publisher's anonymous-pull check fails until this is done;
   rerun it afterward.
4. Rerun Swift CI and verify library builds/tests, API tests, API build/upload, and lint.
   The publisher's toolchain check does not replace those checks.

Do not restore the deleted Gertrude image or substitute its private images: those contain
Gertrude source and application-specific caches that FLP does not use.

## Updates

Update the pinned Swift or SwiftFormat version in the Dockerfile and publish the image.
For a Swift version change, update `.swift-version` and all five image tags in
`.github/workflows/ci-swift.yml` after the new tag is available. Keep the Ubuntu base
compatible with the API server; the API binary statically links the Swift standard library
but still depends on system libraries.

To build locally on a Linux amd64 Docker host:

```sh
docker build --platform linux/amd64 -t flp-swift-ci:6.3.1 .github/docker/swift-ci
docker run --rm flp-swift-ci:6.3.1 bash -e -c 'swift --version; swiftformat --version'
```

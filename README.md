<p align="center">
  <img alt="Plone Logo" width="200" src="https://raw.githubusercontent.com/plone/plone-frontend/15.x/docs/logo.png">
</p>

<h1 align="center">plone/aurora</h1>

<div align="center">

[![Docker Image Version](https://img.shields.io/docker/v/plone/aurora?sort=semver)](https://hub.docker.com/r/plone/aurora)
[![Docker Image Size](https://img.shields.io/docker/image-size/plone/aurora?sort=semver)](https://hub.docker.com/r/plone/aurora)
[![GitHub stars](https://img.shields.io/github/stars/plone/container-aurora?style=flat-square)](https://github.com/plone/container-aurora)
[![License](https://img.shields.io/github/license/plone/container-aurora)](./LICENSE.txt)

</div>

Official container images for the [Plone Aurora](https://github.com/plone/aurora) frontend.
This repository contains only the image build and release machinery; Aurora development
happens in `plone/aurora`.

The builder creates a clean frontend project with Cookieplone's `sub/aurora_project`
template: a React Router app that installs `@plone/aurora` from npm, at the version in
[`version.txt`](./version.txt), and takes the versions of its other dependencies from the
pnpm catalog of `@plone/aurora`. It installs the project, and keeps the pnpm store in the
image, so a project built on it downloads only what it adds. `Dockerfile.builder` pins both
the Cookieplone version (`COOKIEPLONE_VERSION`) and the
[cookieplone-templates](https://github.com/plone/cookieplone-templates) ref
(`COOKIEPLONE_REPOSITORY_TAG`, a release tag or commit); bump them deliberately.

## Images

Each release publishes four images, tagged with the Aurora version in
[`version.txt`](./version.txt) (shown here as `<version>`):

- `plone/aurora:<version>` — production application
- `plone/aurora-builder:<version>` — generated project, its dependencies and their pnpm store, to build projects on
- `plone/aurora-dev:<version>` — development entrypoint
- `plone/aurora-prod-config:<version>` — production runtime base: runs `node server.js ./build/server/index.js` on port 3000

The workflow also creates compatible major, minor, and `latest` tags. See the
[tags on Docker Hub](https://hub.docker.com/r/plone/aurora/tags) for the versions available.

## Usage

Run Aurora against a Plone site at `http://localhost:8080/Plone`:

```shell
docker run --rm -p 3000:3000 \
  -e PLONE_API_PATH=http://host.docker.internal:8080/Plone \
  plone/aurora:latest
```

Build all images locally:

```shell
make build-images
```

Use `make help` for the individual builder, development, runtime, and main-image targets.

## Contributing

- [Issue tracker](https://github.com/plone/container-aurora/issues)
- [Source code](https://github.com/plone/container-aurora)

Do not commit directly to release branches. Open a pull request and have another
maintainer merge it.

## License

This project is licensed under GPLv2.

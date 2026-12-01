# syntax=docker/dockerfile:1
FROM node:26-bookworm-slim

ARG AURORA_VERSION
# Pinned to a cookieplone-templates commit rather than to `main` so a given
# commit here always scaffolds the same project -- bump it deliberately.
# It must generate the thin app, which installs `@plone/aurora` from npm and
# takes its versions from the pnpm catalog of `@plone/aurora`, and installs
# `@plone/*` releases right away, despite pnpm's `minimumReleaseAge`: the
# `main` of cookieplone-templates after #513 and #517. Switch back to a release
# tag once one includes them.
ARG COOKIEPLONE_REPOSITORY_TAG=b04351899ba5de14714b724d40e4a2e8f4765bc7
# 2.0.2 handles template names with `/` (plone/cookieplone#216); 2.0.0 exits
# with an error after generating `sub/aurora_project`.
ARG COOKIEPLONE_VERSION=2.0.2

ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"
ENV COOKIEPLONE_REPOSITORY_TAG=${COOKIEPLONE_REPOSITORY_TAG}

LABEL maintainer="Plone Community <dev@plone.org>" \
      org.label-schema.name="aurora-builder" \
      org.label-schema.description="Plone Aurora builder image" \
      org.label-schema.vendor="Plone Foundation"

RUN <<EOT
    set -e
    apt-get update
    apt-get upgrade -y
    apt-get install -y --no-install-recommends python3 python3-pip build-essential git ca-certificates pipx
    # The Debian base image automatically cleans downloaded apt packages.
    rm -rf /var/lib/apt/lists/*
EOT

RUN <<EOT
    set -e
    cd /
    # A workspace with no add-on: projects built on this image copy in their own.
    pipx run --no-cache --spec cookieplone==$COOKIEPLONE_VERSION cookieplone sub/aurora_project --no-input \
      title="Plone Aurora" \
      author="Plone Community" \
      aurora_version=$AURORA_VERSION
    chown -R node:node /app
EOT

RUN npm i -g corepack@latest && corepack enable
USER node

WORKDIR /app

# The pnpm store is part of the image, not a build cache: a project built on
# this image installs `@plone/aurora` and its dependencies from it, and
# downloads only what the project adds. Keep it out of `/app`, so the images
# built on this one don't copy it into the runtime image.
ENV pnpm_config_store_dir=/home/node/.pnpm-store

# The thin app installs the released `@plone/aurora` and the other `@plone/*`
# packages from npm: there's nothing of Plone Aurora left to build.
RUN pnpm install

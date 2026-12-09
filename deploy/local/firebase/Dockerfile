# syntax=docker/dockerfile:1
# Firebase Auth emulator for the local stack. The Auth emulator is pure
# Node.js (no Java), so a slim Node base is enough.
FROM node:22-slim
RUN corepack enable && corepack prepare yarn@4.12.0 --activate
WORKDIR /opt/firebase
COPY package.json .yarnrc.yml ./
# Standalone install, outside the monorepo's workspaces: an empty lockfile
# marks this directory as its own Yarn project.
RUN touch yarn.lock && yarn install && test -x node_modules/.bin/firebase
COPY firebase.json ./
# The CLI writes firebase-debug.log to its working directory, so the node
# user needs that directory (not the installed packages) to be writable.
RUN mkdir -p /data && chown node:node /data /opt/firebase
USER node
ENV FIREBASE_PROJECT=demo-tucaken
EXPOSE 9099 4000
CMD ["sh", "-c", "exec node_modules/.bin/firebase emulators:start --only auth --project \"$FIREBASE_PROJECT\" --import /data --export-on-exit /data"]

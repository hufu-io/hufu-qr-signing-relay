FROM node:16-alpine AS build-stage

WORKDIR /app

# install build dependencies
RUN apk add --no-cache \
    bash \
    build-base \
    make \
    python3

# Use the node-gyp version bundled with this Node image.
RUN ln -sf /usr/local/lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js /usr/local/bin/node-gyp

# install application dependencies
COPY package.json yarn.lock ./
RUN JOBS=max yarn install --non-interactive --frozen-lockfile

# copy in application source
COPY . .

# compile sources
ARG BUILD_REVISION=unknown
RUN make lib BUILD_REVISION="$BUILD_REVISION"

# prune modules
RUN yarn install --non-interactive --frozen-lockfile --production

# copy built application to runtime image
FROM node:16-alpine
WORKDIR /app
COPY --from=build-stage /app/config config
COPY --from=build-stage /app/lib lib
COPY --from=build-stage /app/node_modules node_modules

# setup default env
ENV NODE_ENV production

# app entrypoint
CMD [ "node", "lib/app.js" ]

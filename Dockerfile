FROM node:26.14.0-alpine3.25 AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY tsconfig.json ./
COPY src ./src
RUN npm run build

FROM node:26.14.0-alpine3.25
WORKDIR /app
ENV NODE_ENV=production
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --from=build /app/dist ./dist
# Font used to draw the progress bar image (the Alpine image has none).
COPY assets ./assets
USER node
CMD ["node", "dist/index.js"]

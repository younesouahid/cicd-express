FROM node:22-alpine

WORKDIR /app

COPY package*.json ./

RUN npm ci --omit=dev

COPY app.js server.js version.json ./

ARG APP_VERSION=dev
ARG GIT_SHA=local

RUN node -e 'require("fs").writeFileSync("version.json", JSON.stringify({version: process.env.APP_VERSION, commit: process.env.GIT_SHA}))'

USER node

EXPOSE 3000

CMD ["npm", "start"]
const express = require("express");

const app = express();

const versionInfo = require("./version.json");

app.use(express.json());

app.get("/", (req, res) => {
    res.json({
        message: "Welcome to the CI/CD application"
    });
});

app.get("/api/health", (req, res) => {
    res.status(200).json({
        status: "UP"
    });
});

app.get("/api/message", (req, res) => {
    res.json({
        message: "Hello from version 1"
    });
});


app.get("/api/version", (req, res) => {
    res.status(200).json(versionInfo);
});

module.exports = app;
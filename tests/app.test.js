const { test } = require("node:test");
const request = require("supertest");
const app = require("../app");

test("GET / should return a welcome message", async () => {
    await request(app)
        .get("/")
        .expect(200)
        .expect({
            message: "Welcome to the CI/CD application"
        });
});

test("GET /api/health should return status UP", async () => {
    await request(app)
        .get("/api/health")
        .expect(200)
        .expect({
            status: "UP"
        });
});

test("GET /api/message should return a message", async () => {
    await request(app)
        .get("/api/message")
        .expect(200)
        .expect({
            message: "Intentional test failure"
        });
});

test("An unknown endpoint should return 404", async () => {
    await request(app)
        .get("/unknown")
        .expect(404);
});


test("GET /api/version should return version information", async () => {
    const versionInfo = require("../version.json");

    await request(app)
        .get("/api/version")
        .expect(200)
        .expect(versionInfo);
});
import { onRequest } from "firebase-functions/v2/https";

export * from "./notifications.js";

/** Local-only readiness endpoint; it does not ingest or expose user data. */
export const health = onRequest({ region: "us-central1" }, (_request, response) => {
  response.status(200).json({ service: "astravela-functions", status: "demo-ready" });
});

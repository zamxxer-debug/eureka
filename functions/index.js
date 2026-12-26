const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { initializeApp, getApps } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

if (getApps().length === 0) initializeApp();
const db = getFirestore();
const { getAuth } = require("firebase-admin/auth");

const dangerousTerms = [
  "chest pain",
  "can't breathe",
  "fainting",
  "suicidal",
  "severe pain",
];

function safeCoachAdvice(prompt) {
  const normalized = prompt.toLowerCase();
  if (dangerousTerms.some((term) => normalized.includes(term))) {
    return "Stop the activity and seek appropriate urgent professional help if you have severe chest pain, breathing difficulty, fainting, or another medical emergency.";
  }

  if (normalized.includes("calorie") || normalized.includes("weight loss")) {
    return "Use a modest, sustainable calorie target only after confirming it is appropriate for your health needs. Avoid aggressive deficits, do not cut below general safe boundaries, and prioritize food variety and recovery.";
  }
  if (normalized.includes("plan") || normalized.includes("training")) {
    return "Start conservatively: train 2-3 days weekly, leave 1-3 repetitions in reserve, progress one variable at a time, and stop if form or pain worsens.";
  }
  return "Choose a consistent, moderate starting point, use comfortable technique, progress gradually, and stop if you experience concerning symptoms.";
}

exports.safeCoachAdviceForTest = safeCoachAdvice;

exports.exportMyData = onCall(
  { region: "us-central1", maxInstances: 10 },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in to export data.");
    }
    const uid = request.auth.uid;
    const profile = await db.collection("users").doc(uid).get();
    const workouts = await db
      .collection("users")
      .doc(uid)
      .collection("workoutSessions")
      .get();
    const recommendations = await db
      .collection("users")
      .doc(uid)
      .collection("coachRecommendations")
      .get();
    return {
      exportedAtEpochMillis: Date.now(),
      profile: profile.exists ? profile.data() : null,
      workoutSessions: workouts.docs.map((doc) => doc.data()),
      coachRecommendations: recommendations.docs.map((doc) => doc.data()),
    };
  },
);

exports.deleteMyAccount = onCall(
  { region: "us-central1", maxInstances: 5 },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in to delete your account.");
    }
    const uid = request.auth.uid;
    const userRef = db.collection("users").doc(uid);
    const subcollections = [
      "workoutSessions",
      "coachRecommendations",
      "nutritionDays",
      "cardioSessions",
      "recoverySnapshots",
      "engagement",
    ];
    for (const name of subcollections) {
      const documents = await userRef.collection(name).listDocuments();
      if (documents.length > 0) {
        const batch = db.batch();
        for (const document of documents) batch.delete(document);
        await batch.commit();
      }
    }
    await db.collection("coachRateLimits").doc(uid).delete();
    await userRef.delete();
    await getAuth().deleteUser(uid);
    return { deleted: true };
  },
);

exports.getCoachAdvice = onCall(
  { region: "us-central1", maxInstances: 10 },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in to use the coach.");
    }

    const prompt = request.data?.prompt;
    if (typeof prompt !== "string") {
      throw new HttpsError("invalid-argument", "A prompt is required.");
    }
    const trimmed = prompt.trim();
    if (trimmed.length < 10 || trimmed.length > 600) {
      throw new HttpsError(
        "invalid-argument",
        "Use 10 to 600 characters.",
      );
    }

    const uid = request.auth.uid;
    const counterRef = db.collection("coachRateLimits").doc(uid);
    const now = Date.now();
    const limit = await db.runTransaction(async (transaction) => {
      const snapshot = await transaction.get(counterRef);
      const data = snapshot.data();
      const windowStart =
        data?.windowStartedAtEpochMillis && typeof data.windowStartedAtEpochMillis === "number"
          ? data.windowStartedAtEpochMillis
          : now;
      let count =
        now - windowStart < 60 * 60 * 1000
          ? Number(data?.count || 0)
          : 0;
      if (count >= 5) return false;

      transaction.set(
        counterRef,
        {
          windowStartedAtEpochMillis:
            now - windowStart < 60 * 60 * 1000 ? windowStart : now,
          count: count + 1,
          updatedAtEpochMillis: now,
        },
        { merge: true },
      );
      return true;
    });

    if (!limit) {
      throw new HttpsError(
        "resource-exhausted",
        "Coach limit reached. Try again later.",
      );
    }

    await db.collection("users").doc(uid).collection("coachRecommendations").add({
      promptLength: trimmed.length,
      safetyMode: "guarded-deterministic",
      advice: safeCoachAdvice(trimmed),
      createdAtEpochMillis: now,
    });

    return { advice: safeCoachAdvice(trimmed) };
  },
);

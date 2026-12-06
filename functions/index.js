// Notificaciones push de PawMatch.
// Se ejecutan en los servidores de Firebase (plan Blaze) cuando pasa algo en Firestore.
const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { setGlobalOptions } = require("firebase-functions/v2");
const admin = require("firebase-admin");

admin.initializeApp();

// Límite de seguridad para que el costo no se dispare por error.
setGlobalOptions({ maxInstances: 3 });

const db = admin.firestore();

/** Nombre de la mascota de un usuario. */
async function petName(uid) {
  const doc = await db.collection("pets").doc(uid).get();
  return (doc.exists && doc.data().name) || "Una mascota";
}

/** Manda una notificación a todos los teléfonos de un usuario. */
async function notify(uid, title, body, data) {
  const userDoc = await db.collection("users").doc(uid).get();
  const tokens = (userDoc.exists && userDoc.data().fcmTokens) || [];
  if (!tokens.length) return;

  const res = await admin.messaging().sendEachForMulticast({
    tokens,
    notification: { title, body },
    data: data || {},
    android: { priority: "high", notification: { channelId: "pawmatch_main" } },
    apns: { payload: { aps: { sound: "default" } } },
  });

  // Se limpian los teléfonos que ya no existen.
  const dead = [];
  res.responses.forEach((r, i) => {
    const code = r.error && r.error.code;
    if (
      code === "messaging/registration-token-not-registered" ||
      code === "messaging/invalid-registration-token"
    ) {
      dead.push(tokens[i]);
    }
  });
  if (dead.length) {
    await db
      .collection("users")
      .doc(uid)
      .update({ fcmTokens: admin.firestore.FieldValue.arrayRemove(...dead) });
  }
}

/** Mensaje nuevo → aviso a la otra persona. */
exports.onNewMessage = onDocumentCreated(
  "chats/{chatId}/messages/{messageId}",
  async (event) => {
    const msg = event.data && event.data.data();
    if (!msg || !msg.senderId) return;

    const parts = event.params.chatId.split("_");
    const to = parts.find((p) => p !== msg.senderId);
    if (!to) return;

    const name = await petName(msg.senderId);
    let body = msg.text || "";
    if (msg.type === "image") body = "📷 Foto";
    else if (msg.type === "video") body = "🎥 Video";
    else if (msg.type === "audio") body = "🎤 Nota de voz";

    await notify(to, name, body, { type: "message", petId: msg.senderId });
  }
);

/** Like nuevo → aviso a quien lo recibe (si ya era mutuo, avisa el match). */
exports.onNewLike = onDocumentCreated("swipes/{swipeId}", async (event) => {
  const s = event.data && event.data.data();
  if (!s || s.liked !== true || !s.from || !s.to) return;

  const back = await db.collection("swipes").doc(`${s.to}_${s.from}`).get();
  if (back.exists && back.data().liked === true) return; // lo avisa onNewMatch

  const name = await petName(s.from);
  await notify(s.to, "Nuevo like 💗", `A ${name} le gustó tu perfil`, {
    type: "like",
  });
});

/** Match nuevo → aviso a los dos. */
exports.onNewMatch = onDocumentCreated("matches/{matchId}", async (event) => {
  const m = event.data && event.data.data();
  if (!m || !Array.isArray(m.participants) || m.participants.length !== 2) {
    return;
  }
  const [a, b] = m.participants;
  const [nameA, nameB] = await Promise.all([petName(a), petName(b)]);

  await Promise.all([
    notify(a, "¡Nuevo match! 🐾", `Tú y ${nameB} hicieron match`, {
      type: "match",
      petId: b,
    }),
    notify(b, "¡Nuevo match! 🐾", `Tú y ${nameA} hicieron match`, {
      type: "match",
      petId: a,
    }),
  ]);
});

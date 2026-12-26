import assert from 'node:assert/strict';
import { after, test } from 'node:test';

import { deleteApp, initializeApp } from 'firebase/app';
import {
  connectAuthEmulator,
  createUserWithEmailAndPassword,
  deleteUser,
  getAuth,
  sendPasswordResetEmail,
  signInWithEmailAndPassword,
  signOut,
} from 'firebase/auth';

const app = initializeApp(
  {
    apiKey: 'demo-api-key',
    authDomain: 'demo-eureka.firebaseapp.com',
    projectId: 'demo-eureka',
  },
  `eureka-auth-test-${Date.now()}`,
);
const auth = getAuth(app);
connectAuthEmulator(auth, 'http://127.0.0.1:9099', {
  disableWarnings: true,
});

after(async () => {
  await deleteApp(app);
});

test('email accounts can register, sign out, and sign back in', async () => {
  const email = `member-${Date.now()}@example.com`;
  const password = 'test-password-123';
  const created = await createUserWithEmailAndPassword(auth, email, password);
  const originalUid = created.user.uid;
  await sendPasswordResetEmail(auth, email);

  await signOut(auth);
  await assert.rejects(
    signInWithEmailAndPassword(auth, email, 'incorrect-password'),
    (error) =>
      error.code === 'auth/invalid-credential' ||
      error.code === 'auth/wrong-password',
  );

  const signedIn = await signInWithEmailAndPassword(auth, email, password);
  assert.equal(signedIn.user.uid, originalUid);
  await deleteUser(signedIn.user);
});

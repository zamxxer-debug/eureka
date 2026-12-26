import { readFile } from 'node:fs/promises';
import { after, before, beforeEach, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc } from 'firebase/firestore';

let testEnvironment;

before(async () => {
  testEnvironment = await initializeTestEnvironment({
    projectId: 'demo-eureka',
    firestore: {
      rules: await readFile(new URL('../../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});

beforeEach(async () => {
  await testEnvironment.clearFirestore();
});

after(async () => {
  await testEnvironment.cleanup();
});

function validProfile(uid = 'member-1', email = 'member@example.com') {
  return {
    uid,
    email,
    onboardingCompleted: true,
    onboardingAnswers: {
      goal: 'strength',
      experience: 'beginner',
      trainingDaysPerWeek: 3,
      equipment: 'fullGym',
    },
    createdAtEpochMillis: 100,
    updatedAtEpochMillis: 100,
  };
}

test('an account can create its own well-formed onboarding profile', async () => {
  const db = testEnvironment
    .authenticatedContext('member-1', { email: 'member@example.com' })
    .firestore();

  await assertSucceeds(
    setDoc(doc(db, 'users/member-1'), validProfile()),
  );
});

test('an account cannot read or write another account profile', async () => {
  const db = testEnvironment
    .authenticatedContext('member-1', { email: 'member@example.com' })
    .firestore();

  await assertFails(getDoc(doc(db, 'users/member-2')));
  await assertFails(
    setDoc(doc(db, 'users/member-2'), validProfile('member-2')),
  );
});

test('profiles reject unrecognized fields and unsafe training frequency', async () => {
  const db = testEnvironment
    .authenticatedContext('member-1', { email: 'member@example.com' })
    .firestore();
  const extraField = { ...validProfile(), isAdmin: true };
  const excessiveTrainingDays = validProfile();
  excessiveTrainingDays.onboardingAnswers.trainingDaysPerWeek = 7;

  await assertFails(setDoc(doc(db, 'users/member-1'), extraField));
  await assertFails(
    setDoc(doc(db, 'users/member-1'), excessiveTrainingDays),
  );
});

test('an account cannot change its stored creation time', async () => {
  const db = testEnvironment
    .authenticatedContext('member-1', { email: 'member@example.com' })
    .firestore();
  const profile = validProfile();
  await assertSucceeds(setDoc(doc(db, 'users/member-1'), profile));

  await assertFails(
    setDoc(doc(db, 'users/member-1'), {
      ...profile,
      createdAtEpochMillis: 0,
      updatedAtEpochMillis: 101,
    }),
  );
});

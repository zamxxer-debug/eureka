const test = require("node:test");
const assert = require("node:assert/strict");

const { safeCoachAdviceForTest } = require("./index");

test("danger symptoms receive urgent professional guidance", () => {
  const advice = safeCoachAdviceForTest("I have chest pain while running");
  assert.match(advice, /stop the activity/i);
  assert.match(advice, /urgent professional/i);
});

test("calorie guidance avoids aggressive targets", () => {
  const advice = safeCoachAdviceForTest("Can you give me a calorie deficit plan?");
  assert.match(advice, /modest/i);
  assert.match(advice, /safe boundaries/i);
});

test("general training advice stays conservative", () => {
  const advice = safeCoachAdviceForTest("I want to start a training plan");
  assert.match(advice, /2-3 days/i);
  assert.match(advice, /1-3 repetitions/i);
});

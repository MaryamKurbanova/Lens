const STORAGE_KEY = "lens-app-state-v1";

const defaultState = {
  onboardingStep: 0,
  onboardingDone: false,
  nickname: "",
  relationshipType: "",
  goal: "",
  premium: false,
  freePreviewUsed: false,
  events: [],
  streakDays: 0,
  boundaries: [],
  scenarioIndex: 0,
  scenarioScore: 0,
};

const scenarios = [
  {
    prompt: "Someone asks for your live location “to make sure you’re safe”.",
    correct: "red",
  },
  {
    prompt: "A new friend respects your ‘no’ without pressure.",
    correct: "green",
  },
  {
    prompt: "They demand immediate replies and call you selfish if you delay.",
    correct: "red",
  },
  {
    prompt: "A coworker sets clear, respectful communication expectations.",
    correct: "green",
  },
];

const toneMap = ["Firm", "Neutral", "Minimal"];

let state = loadState();
let breathInterval = null;

const onboardingEl = document.getElementById("onboarding");
const homeEl = document.getElementById("home");
const stepLabel = document.getElementById("stepLabel");
const progressFill = document.getElementById("progressFill");
const steps = Array.from(document.querySelectorAll(".onboard-step"));
const backBtn = document.getElementById("backBtn");
const nextBtn = document.getElementById("nextBtn");
const nicknameInput = document.getElementById("nickname");
const relationshipSelect = document.getElementById("relationshipType");
const goalOptions = document.getElementById("goalOptions");
const startTrialBtn = document.getElementById("startTrial");
const continueFreeBtn = document.getElementById("continueFree");
const panicBtn = document.getElementById("panicBtn");
const toneSlider = document.getElementById("toneSlider");
const toneLabel = document.getElementById("toneLabel");
const analyzerInput = document.getElementById("analyzerInput");
const analyzeBtn = document.getElementById("analyzeBtn");
const analysisResult = document.getElementById("analysisResult");
const premiumResult = document.getElementById("premiumResult");
const eventLog = document.getElementById("eventLog");
const logEventBtn = document.getElementById("logEventBtn");
const eventList = document.getElementById("eventList");
const weeklyInsights = document.getElementById("weeklyInsights");
const exportBtn = document.getElementById("exportBtn");
const scriptLibrary = document.getElementById("scriptLibrary");
const selectedScript = document.getElementById("selectedScript");
const draftReply = document.getElementById("draftReply");
const jadeCheckBtn = document.getElementById("jadeCheckBtn");
const jadeResult = document.getElementById("jadeResult");
const streakCount = document.getElementById("streakCount");
const incrementStreak = document.getElementById("incrementStreak");
const resetStreak = document.getElementById("resetStreak");
const groundingBtn = document.getElementById("groundingBtn");
const redFlagBtn = document.getElementById("redFlagBtn");
const greenFlagBtn = document.getElementById("greenFlagBtn");
const scenarioPrompt = document.getElementById("scenarioPrompt");
const scenarioFeedback = document.getElementById("scenarioFeedback");
const breathBtn = document.getElementById("breathBtn");
const breathCircle = document.getElementById("breathCircle");
const breathTimer = document.getElementById("breathTimer");
const saveBoundaries = document.getElementById("saveBoundaries");
const boundaryStatus = document.getElementById("boundaryStatus");
const clarityText = document.getElementById("clarityText");
const welcomeTitle = document.getElementById("welcomeTitle");
const welcomeMeta = document.getElementById("welcomeMeta");
const planBadge = document.getElementById("planBadge");
const profileToggle = document.getElementById("profileToggle");
const profilePanel = document.getElementById("profilePanel");
const closeProfile = document.getElementById("closeProfile");
const navItems = Array.from(document.querySelectorAll(".nav-item"));
const featureSections = Array.from(document.querySelectorAll("#home .feature-card"));

init();

function init() {
  bindEvents();

  nicknameInput.value = state.nickname;
  relationshipSelect.value = state.relationshipType;
  highlightGoal(state.goal);

  if (state.onboardingDone) {
    showHome();
  } else {
    renderOnboarding();
  }

  updateHomeMeta();
  renderEvents();
  renderStreak();
  renderScenario();
  renderBoundaries();
}

function bindEvents() {
  backBtn.addEventListener("click", () => {
    state.onboardingStep = Math.max(0, state.onboardingStep - 1);
    saveState();
    renderOnboarding();
  });

  nextBtn.addEventListener("click", () => {
    if (!validateStep(state.onboardingStep)) return;

    if (state.onboardingStep === steps.length - 1) {
      state.onboardingDone = true;
      saveState();
      showHome();
      return;
    }
    state.onboardingStep += 1;
    saveState();
    renderOnboarding();
  });

  nicknameInput.addEventListener("input", (event) => {
    state.nickname = event.target.value.trim();
    saveState();
  });

  relationshipSelect.addEventListener("change", (event) => {
    state.relationshipType = event.target.value;
    saveState();
  });

  goalOptions.addEventListener("click", (event) => {
    const target = event.target.closest("button[data-goal]");
    if (!target) return;
    state.goal = target.dataset.goal || "";
    highlightGoal(state.goal);
    saveState();
  });

  startTrialBtn.addEventListener("click", () => {
    state.premium = true;
    state.onboardingDone = true;
    saveState();
    showHome();
  });

  continueFreeBtn.addEventListener("click", () => {
    state.premium = false;
    state.onboardingDone = true;
    saveState();
    showHome();
  });

  panicBtn.addEventListener("click", () => {
    window.location.href = "https://www.google.com/search?q=banana+bread";
  });

  toneSlider.addEventListener("input", (event) => {
    toneLabel.textContent = toneMap[Number(event.target.value)] || "Neutral";
  });

  analyzeBtn.addEventListener("click", runAnalysis);
  logEventBtn.addEventListener("click", addEventLog);
  exportBtn.addEventListener("click", runExport);

  scriptLibrary.addEventListener("click", async (event) => {
    const button = event.target.closest("button[data-script]");
    if (!button) return;
    const script = button.dataset.script;
    selectedScript.textContent = script;
    try {
      await navigator.clipboard.writeText(script);
      selectedScript.textContent = `${script} (copied)`;
    } catch {
      selectedScript.textContent = script;
    }
  });

  jadeCheckBtn.addEventListener("click", evaluateJade);

  incrementStreak.addEventListener("click", () => {
    state.streakDays += 1;
    saveState();
    renderStreak();
  });

  resetStreak.addEventListener("click", () => {
    state.streakDays = 0;
    saveState();
    renderStreak();
  });

  groundingBtn.addEventListener("click", () => {
    alert(
      "Grounding reset:\nName 5 things you see, 4 you feel, 3 you hear, 2 you smell, 1 you can taste."
    );
  });

  redFlagBtn.addEventListener("click", () => evaluateScenario("red"));
  greenFlagBtn.addEventListener("click", () => evaluateScenario("green"));
  breathBtn.addEventListener("click", startBreathing);
  saveBoundaries.addEventListener("click", persistBoundaries);

  profileToggle.addEventListener("click", () => profilePanel.classList.remove("hidden"));
  closeProfile.addEventListener("click", () => profilePanel.classList.add("hidden"));

  navItems.forEach((item, index) => {
    item.addEventListener("click", () => {
      navItems.forEach((btn) => btn.classList.remove("active"));
      item.classList.add("active");
      if (featureSections[index]) {
        featureSections[index].scrollIntoView({ behavior: "smooth", block: "start" });
      }
    });
  });
}

function renderOnboarding() {
  steps.forEach((step, idx) => step.classList.toggle("active", idx === state.onboardingStep));
  const current = state.onboardingStep + 1;
  stepLabel.textContent = `Step ${current} of 6`;
  progressFill.style.width = `${(current / steps.length) * 100}%`;
  backBtn.disabled = state.onboardingStep === 0;
  nextBtn.textContent = state.onboardingStep === steps.length - 1 ? "Enter Sanctuary" : "Continue";
}

function validateStep(stepIndex) {
  if (stepIndex === 2 && (!state.nickname || !state.relationshipType)) {
    alert("Please add your name and relationship context.");
    return false;
  }

  if (stepIndex === 3 && !state.goal) {
    alert("Please choose a priority goal.");
    return false;
  }
  return true;
}

function highlightGoal(goal) {
  const buttons = goalOptions.querySelectorAll("button[data-goal]");
  buttons.forEach((button) => button.classList.toggle("selected", button.dataset.goal === goal));
}

function showHome() {
  onboardingEl.classList.add("hidden");
  homeEl.classList.remove("hidden");
  updateHomeMeta();
}

function updateHomeMeta() {
  const displayName = state.nickname || "friend";
  welcomeTitle.textContent = `Welcome, ${displayName}.`;
  welcomeMeta.textContent = state.goal
    ? `Priority: ${state.goal}. Relationship context: ${state.relationshipType || "Not set"}.`
    : "Calm, clear tools for your next step.";
  planBadge.textContent = state.premium ? "Premium" : "Free";
}

function runAnalysis() {
  const text = analyzerInput.value.trim();
  if (!text) {
    alert("Add message text to analyze.");
    return;
  }

  const lower = text.toLowerCase();
  let behavior = "Deflection";
  let explanation =
    "The message avoids accountability and redirects attention away from your needs.";
  let realityCheck = "Your perception is valid. You are allowed to trust your memory.";
  let suggestedResponse = "I hear you. I will continue this conversation only if it stays respectful.";

  if (lower.includes("too sensitive") || lower.includes("that never happened")) {
    behavior = "Gaslighting";
    explanation =
      "The message reframes your emotional response as the problem and denies your reality.";
    realityCheck = "Sensitivity is not a flaw. Dismissing your feelings is a manipulation tactic.";
    suggestedResponse = "I trust what I experienced. I am ending this conversation for now.";
  } else if (lower.includes("after all i've done") || lower.includes("you owe me")) {
    behavior = "Guilt Tripping";
    explanation = "The message uses obligation and guilt to pressure your choices.";
    realityCheck = "Support given freely does not create control over your boundaries.";
    suggestedResponse = "I appreciate your view. My boundary remains the same.";
  } else if (lower.includes("soulmate") || lower.includes("no one else will")) {
    behavior = "Love Bombing / Isolation";
    explanation = "The message mixes intensity with control language that can reduce your autonomy.";
    realityCheck = "Urgency and exclusivity are not proof of safety.";
    suggestedResponse = "I move slowly in relationships. I need space to decide.";
  }

  analysisResult.innerHTML = `
    <p><strong>Detected behavior:</strong> ${behavior}</p>
    <p><strong>Explanation:</strong> ${explanation}</p>
  `;

  const premiumCopy = `
    <p><strong>Reality Check:</strong> ${realityCheck}</p>
    <p><strong>Suggested Response:</strong> ${suggestedResponse}</p>
  `;

  if (state.premium || !state.freePreviewUsed) {
    premiumResult.innerHTML = premiumCopy;
    premiumResult.classList.remove("blurred");
    if (!state.premium) {
      state.freePreviewUsed = true;
      saveState();
    }
  } else {
    premiumResult.innerHTML =
      "<p><strong>Reality Check:</strong> Premium locked after first free use.</p><p><strong>Suggested Response:</strong> Start trial to unlock.</p>";
    premiumResult.classList.add("blurred");
  }

  analysisResult.appendChild(premiumResult);
}

function addEventLog() {
  const entry = eventLog.value.trim();
  if (!entry) return;
  state.events.unshift({
    text: entry,
    at: new Date().toISOString(),
  });
  eventLog.value = "";
  saveState();
  renderEvents();
}

function renderEvents() {
  eventList.innerHTML = "";
  state.events.slice(0, 6).forEach((entry) => {
    const li = document.createElement("li");
    li.textContent = `${new Date(entry.at).toLocaleString()} — ${entry.text}`;
    eventList.appendChild(li);
  });

  const weekAgo = Date.now() - 7 * 24 * 60 * 60 * 1000;
  const weekCount = state.events.filter((entry) => new Date(entry.at).getTime() > weekAgo).length;
  weeklyInsights.textContent =
    weekCount === 0
      ? "No logs this week yet. Recording patterns helps protect your clarity."
      : `You logged ${weekCount} event${weekCount === 1 ? "" : "s"} this week. Keep documenting patterns.`;

  updateClarityText(weekCount);
}

function runExport() {
  if (!state.premium) {
    alert("Safety Export is available on Premium.");
    return;
  }
  if (!state.events.length) {
    alert("No events to export yet.");
    return;
  }

  const body = state.events
    .map((item) => `${new Date(item.at).toLocaleString()}\n${item.text}\n`)
    .join("\n");
  const content =
    "Lens Safety Export\n\nPassword-protected PDF generation should be applied before legal sharing.\n\n" +
    body;
  const blob = new Blob([content], { type: "text/plain;charset=utf-8" });
  const url = URL.createObjectURL(blob);
  const link = document.createElement("a");
  link.href = url;
  link.download = "lens-safety-export.txt";
  link.click();
  URL.revokeObjectURL(url);
}

function evaluateJade() {
  const value = draftReply.value.trim().toLowerCase();
  if (!value) return;

  const jadeSignals = ["because", "i promise", "you need to understand", "let me explain", "but"];
  const hits = jadeSignals.filter((signal) => value.includes(signal)).length;

  if (hits >= 2) {
    jadeResult.textContent =
      "High JADE risk: this draft may over-explain or defend. Try a short boundary statement.";
    jadeResult.style.color = "var(--danger)";
  } else if (hits === 1) {
    jadeResult.textContent = "Moderate JADE risk: trim extra explanation for a calmer response.";
    jadeResult.style.color = "#9b7a2f";
  } else {
    jadeResult.textContent = "Low JADE risk: draft looks concise and boundary-led.";
    jadeResult.style.color = "var(--success)";
  }
}

function renderStreak() {
  streakCount.textContent = String(state.streakDays);
}

function evaluateScenario(choice) {
  const scenario = scenarios[state.scenarioIndex];
  if (!scenario) return;

  if (choice === scenario.correct) {
    state.scenarioScore += 1;
    scenarioFeedback.textContent = "Good read. Your pattern awareness is strengthening.";
    scenarioFeedback.style.color = "var(--success)";
  } else {
    scenarioFeedback.textContent = "Re-check for boundary pressure or control language.";
    scenarioFeedback.style.color = "var(--danger)";
  }

  state.scenarioIndex = (state.scenarioIndex + 1) % scenarios.length;
  saveState();
  renderScenario();
}

function renderScenario() {
  scenarioPrompt.textContent = scenarios[state.scenarioIndex].prompt;
}

function startBreathing() {
  clearInterval(breathInterval);
  let seconds = 60;
  breathTimer.textContent = String(seconds);
  breathCircle.classList.add("animating");
  breathBtn.disabled = true;
  breathBtn.textContent = "Breathing...";

  if ("vibrate" in navigator) {
    navigator.vibrate([500, 500, 500, 500]);
  }

  breathInterval = setInterval(() => {
    seconds -= 1;
    breathTimer.textContent = String(seconds);
    if (seconds % 4 === 0 && "vibrate" in navigator) {
      navigator.vibrate([220]);
    }
    if (seconds <= 0) {
      clearInterval(breathInterval);
      breathCircle.classList.remove("animating");
      breathBtn.disabled = false;
      breathBtn.textContent = "Start breathing";
      breathTimer.textContent = "60";
    }
  }, 1000);
}

function persistBoundaries() {
  const selected = Array.from(document.querySelectorAll(".boundary-item:checked")).map(
    (item) => item.value
  );
  state.boundaries = selected;
  saveState();
  boundaryStatus.textContent = selected.length
    ? `Saved ${selected.length} boundary rule${selected.length === 1 ? "" : "s"}.`
    : "No boundaries selected yet.";
}

function renderBoundaries() {
  const items = Array.from(document.querySelectorAll(".boundary-item"));
  items.forEach((item) => {
    item.checked = state.boundaries.includes(item.value);
  });
  boundaryStatus.textContent = state.boundaries.length
    ? `Saved ${state.boundaries.length} boundary rule${state.boundaries.length === 1 ? "" : "s"}.`
    : "";
}

function updateClarityText(weekCount) {
  const boundaryCount = state.boundaries.length;
  const circularAvoided = Math.max(0, Math.floor(state.streakDays / 2));
  const stressBoost = Math.min(15, weekCount + state.streakDays);
  clarityText.textContent = `This week, you maintained your boundaries ${boundaryCount} times and avoided ${circularAvoided} circular arguments. Your stress-reduction score is up ${stressBoost}%.`;
}

function loadState() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return { ...defaultState };
    return { ...defaultState, ...JSON.parse(raw) };
  } catch {
    return { ...defaultState };
  }
}

function saveState() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
}

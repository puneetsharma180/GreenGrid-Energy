const el = (id) => document.getElementById(id);

const safe = (value) =>
  String(value).replace(/[&<>"']/g, (char) => ({
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    '"': "&quot;",
    "'": "&#39;"
  }[char]));

async function load() {
  try {
    const [facilitiesResponse, summaryResponse, healthResponse] =
      await Promise.all([
        fetch("/api/facilities"),
        fetch("/api/summary"),
        fetch("/health")
      ]);

    if (!facilitiesResponse.ok || !summaryResponse.ok) {
      throw new Error("API unavailable");
    }

    const facilities = await facilitiesResponse.json();
    const summary = await summaryResponse.json();
    const health = await healthResponse.json();

    // Dashboard summary
    el("count").textContent = summary.total_facilities;
    el("generation").textContent = summary.total_generation_kw;
    el("offline").textContent = summary.offline_facilities;

    // Application health
    el("health").textContent = healthResponse.ok
      ? "Application healthy"
      : "Application unhealthy";

    el("health-dot").className =
      "dot " + (healthResponse.ok ? "ok" : "bad");

    // Application version
    el("version").textContent = health.version || "unknown";

    // Solar facility cards
    el("cards").innerHTML = facilities.map((facility) => {

      const percentage = facility.target > 0
        ? Math.max(
            0,
            Math.min(
              100,
              Math.round(
                (facility.generation / facility.target) * 100
              )
            )
          )
        : 0;

      return `
        <article class="facility">

          <div class="top">
            <h3>${safe(facility.name)}</h3>

            <span class="pill ${safe(facility.status.toLowerCase())}">
              ${safe(facility.status)}
            </span>
          </div>

          <div class="power">
            ${Number(facility.generation)}
            <small>
              kW / ${Number(facility.target)} kW
            </small>
          </div>

          <div class="track">
            <div
              class="fill"
              style="width:${percentage}%">
            </div>
          </div>

          <div class="meta">
            <span>Generation efficiency</span>
            <span>${percentage}% of target</span>
          </div>

        </article>
      `;
    }).join("");

  } catch (error) {

    console.error("Dashboard loading error:", error);

    el("health").textContent = "Service unavailable";
    el("health-dot").className = "dot bad";

    el("cards").textContent =
      "Unable to load facility data. Check the backend service.";
  }
}

// Refresh button
el("refresh").addEventListener("click", load);

// Load dashboard
load();
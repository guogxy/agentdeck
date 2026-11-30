(function () {
  function resolveInitialLang() {
    var params = new URLSearchParams(window.location.search);
    var q = (params.get("lang") || "").toLowerCase();
    if (q === "en" || q === "zh") return q;
    try {
      var saved = localStorage.getItem("agentdeck_lang");
      if (saved === "en" || saved === "zh") return saved;
    } catch (_) {}
    return "zh";
  }

  function applyLang(lang, updateURL) {
    var normalized = lang === "en" ? "en" : "zh";
    document.documentElement.setAttribute("data-lang", normalized);
    document.documentElement.setAttribute("lang", normalized === "en" ? "en" : "zh-CN");
    try {
      localStorage.setItem("agentdeck_lang", normalized);
    } catch (_) {}

    var btn = document.getElementById("lang-toggle");
    if (btn) {
      btn.textContent = normalized === "en" ? "中文" : "EN";
      btn.setAttribute("aria-label", normalized === "en" ? "切换为简体中文" : "Switch to English");
    }

    if (updateURL && window.history && window.history.replaceState) {
      var url = new URL(window.location.href);
      url.searchParams.set("lang", normalized);
      window.history.replaceState({}, "", url.toString());
    }

    // Keep internal relative links synced with active language
    var links = document.querySelectorAll("a[data-keep-lang]");
    for (var i = 0; i < links.length; i++) {
      var rawHref = links[i].getAttribute("data-base-href") || links[i].getAttribute("href");
      if (!rawHref || rawHref.indexOf("mailto:") === 0 || rawHref.indexOf("#") === 0) continue;
      links[i].setAttribute("data-base-href", rawHref);
      var parts = rawHref.split("#");
      var base = parts[0];
      var hash = parts[1] ? "#" + parts[1] : "";
      var sep = base.indexOf("?") === -1 ? "?" : "&";
      links[i].setAttribute("href", base + sep + "lang=" + normalized + hash);
    }
  }

  var initial = resolveInitialLang();
  applyLang(initial, false);

  document.addEventListener("DOMContentLoaded", function () {
    applyLang(document.documentElement.getAttribute("data-lang") || initial, false);
    var btn = document.getElementById("lang-toggle");
    if (btn) {
      btn.addEventListener("click", function () {
        var current = document.documentElement.getAttribute("data-lang") === "en" ? "en" : "zh";
        applyLang(current === "en" ? "zh" : "en", true);
      });
    }
  });
})();

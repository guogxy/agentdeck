(function () {
  var SUPPORTED = ["zh", "zh-Hant", "en", "ja", "es", "it", "fr", "de", "pt"];
  var INSTALL_CMD = "curl -fsSL https://guogxy.github.io/agentdeck/install.sh | bash";

  function normalizeLang(raw) {
    if (!raw) return null;
    var s = String(raw).trim();
    if (SUPPORTED.indexOf(s) !== -1) return s;
    var low = s.toLowerCase();
    if (low === "zh-tw" || low === "zh-hk" || low === "zh-mo" || low.indexOf("hant") !== -1) return "zh-Hant";
    if (low.indexOf("zh") === 0) return "zh";
    if (low.indexOf("ja") === 0) return "ja";
    if (low.indexOf("es") === 0) return "es";
    if (low.indexOf("it") === 0) return "it";
    if (low.indexOf("fr") === 0) return "fr";
    if (low.indexOf("de") === 0) return "de";
    if (low.indexOf("pt") === 0) return "pt";
    if (low.indexOf("en") === 0) return "en";
    return null;
  }

  function resolveInitialLang() {
    var params = new URLSearchParams(window.location.search);
    var fromQuery = normalizeLang(params.get("lang"));
    if (fromQuery) return fromQuery;
    try {
      var saved = normalizeLang(localStorage.getItem("agentdeck_lang"));
      if (saved) return saved;
    } catch (_) {}
    var nav = normalizeLang(navigator.language || "");
    return nav || "zh";
  }

  function applyLang(lang, updateURL) {
    var active = normalizeLang(lang) || "zh";
    // Subpages provide Simplified Chinese (zh-CN) and English (en) body copy; mark actual body language explicitly
    var blockMode = (active === "zh" || active === "zh-Hant") ? "zh" : "en";
    var hasFallbackBlocks = document.querySelector(".lang-zh, .lang-en") !== null;
    document.documentElement.setAttribute("data-lang", blockMode);
    document.documentElement.setAttribute("data-ui-lang", active);
    if (hasFallbackBlocks) {
      document.documentElement.setAttribute("lang", blockMode === "zh" ? "zh-CN" : "en");
      document.documentElement.setAttribute("data-body-lang", blockMode === "zh" ? "zh-CN" : "en");
    } else {
      document.documentElement.setAttribute("lang", active === "zh" ? "zh-CN" : active);
      document.documentElement.setAttribute("data-body-lang", active === "zh" ? "zh-CN" : active);
    }

    try {
      localStorage.setItem("agentdeck_lang", active);
    } catch (_) {}

    var sel = document.getElementById("lang-select");
    if (sel && sel.value !== active) {
      sel.value = active;
    }

    var dict = (window.AGENTDECK_I18N && window.AGENTDECK_I18N[active]) ||
               (window.AGENTDECK_I18N && window.AGENTDECK_I18N["en"]);
    if (dict) {
      var nodes = document.querySelectorAll("[data-i18n]");
      for (var i = 0; i < nodes.length; i++) {
        var k = nodes[i].getAttribute("data-i18n");
        if (dict[k]) {
          nodes[i].textContent = dict[k];
        }
      }

      var fallbackBanners = document.querySelectorAll("[data-fallback-notice]");
      var fallbackMsg = dict["doc.fallbackNotice"] || "";
      for (var b = 0; b < fallbackBanners.length; b++) {
        if (fallbackMsg) {
          fallbackBanners[b].textContent = fallbackMsg;
          fallbackBanners[b].setAttribute("lang", active);
          fallbackBanners[b].hidden = false;
        } else {
          fallbackBanners[b].textContent = "";
          fallbackBanners[b].hidden = true;
        }
      }
    }

    // Explicitly annotate fallback prose nodes with their actual language attribute (zh-CN vs en)
    var zhNodes = document.querySelectorAll(".lang-zh");
    for (var z = 0; z < zhNodes.length; z++) {
      if (!zhNodes[z].hasAttribute("lang")) zhNodes[z].setAttribute("lang", "zh-CN");
    }
    var enNodes = document.querySelectorAll(".lang-en");
    for (var e = 0; e < enNodes.length; e++) {
      if (!enNodes[e].hasAttribute("lang")) enNodes[e].setAttribute("lang", "en");
    }

    if (updateURL && window.history && window.history.replaceState) {
      var url = new URL(window.location.href);
      url.searchParams.set("lang", active);
      window.history.replaceState({}, "", url.toString());
    }

    var links = document.querySelectorAll("a[data-keep-lang]");
    for (var j = 0; j < links.length; j++) {
      var rawHref = links[j].getAttribute("data-base-href") || links[j].getAttribute("href");
      if (!rawHref || rawHref.indexOf("mailto:") === 0 || rawHref.indexOf("#") === 0) continue;
      links[j].setAttribute("data-base-href", rawHref);
      var parts = rawHref.split("#");
      var base = parts[0];
      var hash = parts[1] ? "#" + parts[1] : "";
      var sep = base.indexOf("?") === -1 ? "?" : "&";
      links[j].setAttribute("href", base + sep + "lang=" + encodeURIComponent(active) + hash);
    }
  }

  var initial = resolveInitialLang();
  applyLang(initial, false);

  document.addEventListener("DOMContentLoaded", function () {
    var current = document.documentElement.getAttribute("data-ui-lang") || initial;
    applyLang(current, false);

    var sel = document.getElementById("lang-select");
    if (sel) {
      sel.value = current;
      sel.addEventListener("change", function () {
        applyLang(sel.value, true);
      });
    }

    var copyBtns = document.querySelectorAll("[data-copy-install]");
    for (var i = 0; i < copyBtns.length; i++) {
      (function (btn) {
        btn.addEventListener("click", function () {
          var langNow = document.documentElement.getAttribute("data-ui-lang") || "zh";
          var dict = (window.AGENTDECK_I18N && window.AGENTDECK_I18N[langNow]) || {};
          var copiedText = dict["hero.copied"] || "✔ Copied";
          var normalText = dict["hero.copy"] || "Copy";
          if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(INSTALL_CMD).then(function () {
              btn.textContent = copiedText;
              setTimeout(function () { btn.textContent = normalText; }, 2200);
            });
          } else {
            var ta = document.createElement("textarea");
            ta.value = INSTALL_CMD;
            document.body.appendChild(ta);
            ta.select();
            document.execCommand("copy");
            document.body.removeChild(ta);
            btn.textContent = copiedText;
            setTimeout(function () { btn.textContent = normalText; }, 2200);
          }
        });
      })(copyBtns[i]);
    }
  });
})();

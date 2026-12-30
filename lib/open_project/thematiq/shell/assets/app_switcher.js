// The list under the nine-dot button: keeps aria-expanded on the button in step with the dialog, and moves
// between the entries with the arrow keys, Home and End. Tab works as well. Escape is the dialog's own.
(function () {
  "use strict";

  // Core opens every link to another host in a new tab: its external-links controller sets target="_blank" and points
  // aria-describedby at "opens in a new tab". With Launchpad as the start page the apps are one workplace, so its links
  // stay in this tab. A click with Ctrl or the middle button still opens a new one.
  var SAME_TAB = "a[data-thematiq-same-tab]";
  var NEW_TAB_HINT = "open-blank-target-link-description";

  function stay(link) {
    if (link.hasAttribute("target")) { link.removeAttribute("target"); }
    var hints = (link.getAttribute("aria-describedby") || "").split(/\s+/).filter(Boolean);
    if (hints.indexOf(NEW_TAB_HINT) === -1) { return; }
    hints = hints.filter(function (id) { return id !== NEW_TAB_HINT; });
    if (hints.length) { link.setAttribute("aria-describedby", hints.join(" ")); } else { link.removeAttribute("aria-describedby"); }
  }

  function keepInThisTab() {
    var header = document.querySelector(".op-app-header");
    if (!header || header.getAttribute("data-thematiq-same-tab-live") === "1" || !header.querySelector(SAME_TAB)) { return; }
    header.setAttribute("data-thematiq-same-tab-live", "1");
    header.querySelectorAll(SAME_TAB).forEach(stay);
    new MutationObserver(function (changes) {
      changes.forEach(function (change) { if (change.target.matches(SAME_TAB)) { stay(change.target); } });
    }).observe(header, { attributes: true, subtree: true, attributeFilter: ["target", "aria-describedby"] });
  }

  function init() {
    keepInThisTab();
    var dialog = document.getElementById("thematiq-switcher");
    var button = document.getElementById("dialog-show-thematiq-switcher");
    if (!dialog || !button || dialog.getAttribute("data-thematiq-live") === "1") { return; }
    dialog.setAttribute("data-thematiq-live", "1");

    function sync() { button.setAttribute("aria-expanded", dialog.open ? "true" : "false"); }
    new MutationObserver(sync).observe(dialog, { attributes: true, attributeFilter: ["open"] });
    sync();

    // The menu of Launchpad: "More" unfolds the other apps or create actions.
    dialog.addEventListener("click", function (event) {
      var more = event.target.closest("[data-thematiq-more]");
      if (more) {
        var open = more.getAttribute("aria-expanded") !== "true";
        var section = more.closest("section");
        more.setAttribute("aria-expanded", open ? "true" : "false");
        more.querySelector("span:last-of-type").textContent = more.getAttribute(open ? "data-fewer" : "data-more");
        section.querySelectorAll("#thematiq-launchpad-more-apps, [data-thematiq-extra]").forEach(function (part) { part.hidden = !open; });
      }
    });

    dialog.addEventListener("keydown", function (event) {
      if (["ArrowDown", "ArrowUp", "ArrowRight", "ArrowLeft", "Home", "End"].indexOf(event.key) === -1) { return; }
      var entries = Array.prototype.slice.call(dialog.querySelectorAll("[data-thematiq-switcher-entry], .thematiq-switcher--manage"))
        .filter(function (entry) { return entry.getClientRects().length > 0; });
      if (!entries.length) { return; }
      var index = entries.indexOf(document.activeElement);
      var next;
      if (event.key === "Home") { next = 0; }
      else if (event.key === "End") { next = entries.length - 1; }
      else if (event.key === "ArrowDown" || event.key === "ArrowRight") { next = (index + 1) % entries.length; }
      else { next = index <= 0 ? entries.length - 1 : index - 1; }
      event.preventDefault();
      entries[next].focus();
    });
  }

  // A create action opens its own dialog, so the menu makes room for it. On the window, because the script of the
  // create dialog takes the click on the document and stops it there.
  window.addEventListener("click", function (event) {
    var action = event.target.closest && event.target.closest("[data-thematiq-create]");
    var dialog = action && action.closest("dialog");
    if (dialog && dialog.open && !event.ctrlKey && !event.metaKey && !event.shiftKey) { dialog.close(); }
  }, true);

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
  document.addEventListener("turbo:load", init);
})();

// 언어 고르기: 주소의 ?lang= → 이전에 고른 언어 → 브라우저 언어 → 영어.
// App Store Connect 에는 현지화마다 ?lang=ko 처럼 언어를 붙인 주소를 넣는다.
(function () {
  var supported = ["ko", "en", "es", "pt", "fr", "zh-Hans", "zh-Hant"];
  var root = document.documentElement;
  root.classList.add("js");

  function normalize(tag) {
    if (!tag) return null;
    var lower = tag.toLowerCase();
    if (lower.indexOf("zh") === 0) {
      return /hant|-tw|-hk|-mo/.test(lower) ? "zh-Hant" : "zh-Hans";
    }
    var base = lower.split("-")[0];
    return supported.indexOf(base) >= 0 ? base : null;
  }

  function initial() {
    var param = normalize(new URLSearchParams(location.search).get("lang"));
    if (param) return param;
    try {
      var saved = normalize(localStorage.getItem("allends-lang"));
      if (saved) return saved;
    } catch (e) {}
    var list = navigator.languages || [navigator.language];
    for (var i = 0; i < list.length; i++) {
      var match = normalize(list[i]);
      if (match) return match;
    }
    return "en";
  }

  function show(lang) {
    document.querySelectorAll("section[data-lang]").forEach(function (section) {
      section.classList.toggle("active", section.getAttribute("data-lang") === lang);
    });
    document.querySelectorAll(".languages a").forEach(function (link) {
      link.setAttribute("aria-current", link.getAttribute("data-lang") === lang ? "true" : "false");
    });
    root.lang = lang;
    var active = document.querySelector("section.active");
    if (active && active.getAttribute("data-title")) document.title = active.getAttribute("data-title");
  }

  document.addEventListener("DOMContentLoaded", function () {
    show(initial());
    document.querySelectorAll(".languages a").forEach(function (link) {
      link.addEventListener("click", function (event) {
        event.preventDefault();
        var lang = link.getAttribute("data-lang");
        try { localStorage.setItem("allends-lang", lang); } catch (e) {}
        history.replaceState(null, "", "?lang=" + lang);
        show(lang);
      });
    });
  });
})();

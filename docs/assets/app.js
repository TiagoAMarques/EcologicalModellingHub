document.addEventListener("DOMContentLoaded", () => {
  const toggle = document.querySelector(".menu-toggle");
  const nav = document.querySelector(".site-nav");
  if (toggle && nav) toggle.addEventListener("click", () => { const open = nav.classList.toggle("open"); toggle.setAttribute("aria-expanded", String(open)); });
  const search = document.querySelector("#resource-search");
  const filters = [...document.querySelectorAll(".filter")];
  const cards = [...document.querySelectorAll(".resource-card")];
  const status = document.querySelector("#resource-status");
  let active = "all";
  const update = () => { const query = (search?.value || "").trim().toLowerCase(); let visible = 0; cards.forEach(card => { const categories = card.dataset.category || ""; const text = `${card.dataset.search || ""} ${card.textContent}`.toLowerCase(); const show = (active === "all" || categories.split(" ").includes(active)) && (!query || text.includes(query)); card.hidden = !show; if (show) visible += 1; }); if (status) status.textContent = `Showing ${visible} of ${cards.length} resources`; };
  filters.forEach(button => button.addEventListener("click", () => { active = button.dataset.filter; filters.forEach(item => item.classList.toggle("active", item === button)); update(); }));
  search?.addEventListener("input", update); update();
  const year = document.querySelector("[data-year]"); if (year) year.textContent = new Date().getFullYear();
});

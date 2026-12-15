// Client-side search and filtering of table rows
const search = document.getElementById("search"), late = document.getElementById("late");
const filters = [...document.querySelectorAll(".filter")];
function apply() {
  const q = (search?.value || "").toLowerCase();
  document.querySelectorAll("tr.item").forEach(row => {
    const text = (row.dataset.text || row.textContent).toLowerCase();
    const match = text.includes(q) && filters.every(f => !f.value || row.dataset[f.dataset.key] === f.value)
      && (!late?.checked || row.dataset.late === "1");
    row.hidden = !match;
  });
}
[search, late, ...filters].forEach(el => el?.addEventListener("input", apply));
// Ask before risky actions
document.querySelectorAll("form[data-confirm]").forEach(f =>
  f.addEventListener("submit", e => { if (!confirm(f.dataset.confirm)) e.preventDefault(); }));

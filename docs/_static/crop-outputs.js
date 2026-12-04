// Crops the long text outputs of the tutorials' cells to their first SHOWN lines, under a
// button that shows them whole (styled in reactor.css). Code cells are left as they are;
// without JavaScript, and in print, outputs show whole.
(() => {
  const SHOWN = 30;
  // Not worth a button for a few lines: crop only outputs this much longer.
  const MIN_HIDDEN = 5;

  document.querySelectorAll(".cell_output .output pre").forEach((pre, i) => {
    const lines = pre.textContent.replace(/\n+$/, "").split("\n").length;
    if (lines < SHOWN + MIN_HIDDEN) return;

    pre.style.setProperty("--crop-lines", SHOWN);
    pre.id ||= `cropped-output-${i}`;

    const output = pre.closest(".output");
    const button = document.createElement("button");
    button.type = "button";
    button.className = "output-crop-toggle";
    button.setAttribute("aria-controls", pre.id);

    const show = (cropped) => {
      output.classList.toggle("output-cropped", cropped);
      button.setAttribute("aria-expanded", String(!cropped));
      button.innerHTML = cropped
        ? `<i class="fa-solid fa-chevron-down" aria-hidden="true"></i> Show all ${lines} lines`
        : `<i class="fa-solid fa-chevron-up" aria-hidden="true"></i> Show less`;
    };
    button.addEventListener("click", () => {
      const crop = !output.classList.contains("output-cropped");
      show(crop);
      // cropping from far down the output would leave the reader past it
      if (crop && output.getBoundingClientRect().top < 0) output.scrollIntoView({ block: "start" });
    });

    show(true);
    output.after(button);
  });
})();

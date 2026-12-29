<p align="center"><img src="logo.png" alt="Leak" width="180"></p>

---
title: Leak XII
emoji: 🧮
colorFrom: blue
colorTo: green
sdk: docker
pinned: false
short_description: Goedel-Architect lean_compile gateway on Tengai v4.37.1 + TengaiSolver
---

# Leak XII — `lean_compile` Gateway on Tengai @ v4.37.1

The Goedel-Architect blueprint & node compile gate, repurposed from Mathlib `v4.32.0`
onto **[Tengai](https://github.com/competemath/tengai)** (`leanprover/lean4:v4.37.1`)
with **`TengaiSolver`** (`by tengai`, `by tengai?`, `#tengai_search`, `#tengai_disprove`)
and zero-dependency **`Architect`** (`@[blueprint]`, `sorry_using [...]`) preloaded.

- **Sub-second warm daemon startup (`< 0.5s`, `< 250 MB` RAM)** vs 1–2 minutes and 6+ GB RAM on Mathlib — runs `POOL_SIZE=2` concurrent daemons comfortably on free `cpu-basic` hardware.
- **Nameless synthesis & counterexample feedback**: node submissions can close steps with `by tengai` / `by tengai?`, and false subgoals refuted by `Tengai.Negative` return `[tengai:DISPROVED]` (`"disprovedByTengai": true`) with the concrete counterexample witness.

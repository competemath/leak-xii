"""Unit tests for Leak XII (Tengai v4.37.1 Architect gateway, blueprint safeguards, and Ring-2 imports)."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "shared"))
import blueprint as bp  # noqa: E402
import repl_pool as rp  # noqa: E402


class LeakXIITests(unittest.TestCase):
    def test_gateway_pins_tengai_v437_and_architect(self):
        tc = (ROOT / "gateway" / "lean-toolchain").read_text(encoding="utf-8").strip()
        self.assertEqual(tc, "leanprover/lean4:v4.37.1")
        gw = (ROOT / "gateway" / "Gateway.lean").read_text(encoding="utf-8")
        self.assertIn("import Tengai", gw)
        self.assertIn("import TengaiSolver", gw)
        self.assertIn("import Architect", gw)
        self.assertTrue((ROOT / "gateway" / "Architect.lean").is_file())

    def test_resolve_effective_imports_accepts_ring2_layers_and_rejects_injection(self):
        merged = rp.resolve_effective_imports(
            "import Tengai\\nimport TengaiSolver\\nimport Architect",
            "TengaiData.Foundation, TengaiData.Topic.Algebra",
        )
        self.assertEqual(
            merged.splitlines(),
            [
                "import Tengai",
                "import TengaiSolver",
                "import Architect",
                "import TengaiData.Foundation",
                "import TengaiData.Topic.Algebra",
            ],
        )
        with self.assertRaises(ValueError):
            rp.resolve_effective_imports("import Tengai", "Bad; rm -rf /")

        surg = rp.resolve_effective_imports(
            "import Tengai\\nimport TengaiSolver\\nimport Architect",
            "TengaiData.Topic.AlgebraRingsLinear",
            mode="surgical-robotics",
        )
        self.assertEqual(
            surg.splitlines(),
            [
                "import Tengai.Modes.SurgicalRobotics",
                "import TengaiSolver",
                "import Architect",
                "import TengaiData.Topic.AlgebraRingsLinear",
            ],
        )
        with self.assertRaises(ValueError):
            rp.resolve_effective_imports("import Tengai", "", mode="unknown-mode")

    def test_blueprint_safeguards_reject_axiom_hole(self):
        self.assertNotEqual(bp.forbidden_violations("axiom cheat : False"), [])
        self.assertEqual(bp.forbidden_violations("theorem ok (x : Int) : x = x := by tengai"), [])


if __name__ == "__main__":
    unittest.main()

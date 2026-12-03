<!-- Copyright (c) 2026 Benjamin Stanley Frohman. Licensed under Apache-2.0. -->
# NS_Millennium_Proof — Frohmanian Symplectic Tether Regularity Theorem

[![Kernel certificate](https://github.com/BenFrohman/./actions/workflows/kernel-certificate.yml/badge.svg?branch=main)](https://github.com/BenFrohman/./actions/workflows/kernel-certificate.yml) [![Layout and headers](https://github.com/BenFrohman/./actions/workflows/layout.yml/badge.svg?branch=main)](https://github.com/BenFrohman/./actions/workflows/layout.yml) [![License: Apache-2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE) [![ORCID](https://img.shields.io/badge/ORCID-0009--0006--7068--3718-brightgreen.svg)](https://orcid.org/0009-0006-7068-3718)

Author: [Benjamin Stanley Frohman](https://orcid.org/0009-0006-7068-3718) (ORCID 0009-0006-7068-3718). Licensed under [Apache-2.0](LICENSE); see [NOTICE](NOTICE) and [CITATION.cff](CITATION.cff).


**Author:** Benjamin Stanley Frohman  
**Date:** 2026

Formalization in Lean 4 of the global regularity for the 3D incompressible Navier–Stokes equations using the Frohmanian Symplectic Tether framework.

**Status:** Not certified. The lake roots are `NS_Millennium_Proof` and `ForMathlib`. The kernel-certificate workflow builds those roots and fails while `sorry`, `admit`, `native_decide`, or an `axiom` declaration remains in them. `historical/`, `docs/`, and the top-level `Modules/` mirror are not part of that scan. A green run would not be a Clay solution.

## Structure
- `ForMathlib/NS/Tether.lean`: Upstream-candidate geometric kernel.
- `Modules/`: Core modules (SymplecticTether, GlobalRegularity, etc.).
- `Definitions/FrohmanianTether.lean`: Canonical naming (`𝔉𝕋`).

See `HISTORY.md`, `Blueprint.md`, and `LaTeX_Lean_Relationship.md` for full details.

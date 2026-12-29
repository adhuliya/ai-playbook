# Notes by User

- Chose working-notes depth (grill option a). Want a complete picture: pass entry/exit, registration, navigate IR, modify IR and where utility functions live, adding LLVM IR intrinsics, plus other necessary pieces. Refer to example passes in source to explore, study, and experiment.
- Experiment surface: in-tree pointers only (grill a); no out-of-tree sample pass tree.
- Include: `learning/llvm/docs/ir-pass-manager.md` + build multi-file + thin stub in seed Pass structure (grill a).
- llc: option a; passes up to pre-ISel that llc invokes are in scope.
- Side note: use optimal/slice-sized sub-agents for pass-manager exploration so they are not overwhelmed with context (CONV1).
- Last check: draft from RD1–RD11 + DC01–DC04 (grill a); no extra page cap.



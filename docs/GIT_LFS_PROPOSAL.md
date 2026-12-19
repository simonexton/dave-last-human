# Git LFS adoption proposal for Simon

**Review only · Stage 3.5**. No LFS rules, migration, history rewrite or hosting changes are authorised by this plan.

## Decision

Start with a prospective pilot for new large runtime models. The audit found about 359 MiB of GLBs and 326 MiB of PNG/JPEG files under assets. LFS would change how new binary revisions are stored and transferred. It would leave the working textures, imported cache and existing Git history in place. The project still needs its [verified texture workflow](ASSET_LIBRARY.md#glb-texture-storage).

1. **Check capacity.** Confirm the remote supports LFS, per-file limits, monthly storage and download charges, retention and permissions. Estimate growth using changed binary bytes per release, number of retained versions, clean developer clones and CI builds. Confirm a backup can restore both Git and LFS content.
2. **Pilot after approval.** Use a separate branch and one new GLB over 5 MiB. Check the exact path into shared attributes with Git LFS tooling. Leave the existing text normalization intact and mark the binary as non-text. Install and verify LFS on each developer, build and release machine before merging.
3. **Prove portability.** Verify the pilot pointer, the resolved file hash and an independent authenticated clone. Test a machine without cached LFS data. Fail builds on unresolved pointers. Import in Godot 4.8 with an empty cache, compare materials and UIDs, run the regressions, export and launch the package. Test recovery from backup before relying on the remote.
4. **Expand selectively.** Prioritise frequently revised GLBs, high-resolution textures, audio, video and binary animation clips over 5 MiB. Track exact files or narrowly scoped production paths. Review exceptions for smaller high-churn files. Keep scripts, shaders, scenes, text resources, SVGs, data, documentation, UIDs and import metadata in ordinary Git. Keep caches and local exports outside both.
5. **Review costs and rollback.** Record clean clone size, build time, LFS usage and restore time before broadening the pilot. If the pilot fails, keep the main branch unchanged. Preserve any referenced LFS content. Moving old binaries or rewriting historical commits would require a separate decision, verified backups and coordination with every clone owner.

Suggested approval covers the pilot only. Hosting spend, production rollout and historical migration are separate decisions.

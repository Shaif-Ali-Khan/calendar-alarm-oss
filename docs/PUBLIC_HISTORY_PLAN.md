# Public-history privacy plan

The current repository is private. This plan prepares a later publication decision; it does not authorize a history rewrite, commit, push, or visibility change.

## Read-only findings

- The private remote exposes one branch, `main`, and no tags. Five commits are reachable from `main` at the time of this review.
- The first source commit contains personal contact information in historical Dart, Kotlin, and README text. Its older settings design reference also displays contact information. The current versions of those files were sanitized in Phase 2.
- All five reachable commits have non-noreply author or committer email metadata. GitHub account email privacy settings do not retroactively change existing commit objects.
- Text-history checks found no high-confidence credential signatures. No sensitive-looking keystore, environment, signing, APK, or local-properties filenames were found in reachable history. Pattern matching and filename checks do not prove that every historical binary is safe.
- Repository-local `user.name` and `user.email` are unset. The effective email inherited from another Git configuration level is not a GitHub noreply address. Before any future commit, obtain the exact noreply address from the developer's own GitHub account settings and set it locally with `git config --local user.email "<YOUR_GITHUB_NOREPLY_EMAIL>"`. Do not invent an address. Confirm it without printing it in public logs.

## Safest publication route

1. Keep this original repository and its complete development history **private**. Retain an authorized private backup.
2. Complete the remaining input-rights and third-party similarity review in [`ASSET_LICENSES.md`](../ASSET_LICENSES.md) and finish the release checklist before publishing a public copy.
3. Create a **separate** public repository from a reviewed current-source snapshot, excluding the original `.git` directory and generated, local, and sensitive files. Use a newly configured noreply author identity for any future public commit. This gives the public copy clean history while preserving the full original history privately.
4. Scan the candidate's text, images, metadata, assets, and build output; run tests and builds before publication. Review the exact files and branch settings with the developer. Do not publish if asset rights or data-preserving upgrade plans remain unresolved.
5. If public preservation of earlier development commits is essential, rehearse a `git filter-repo`-style rewrite **only in a separate private clone** to replace text, image blobs, and author/committer metadata. Every rewritten commit changes its ID; all refs, tags, and collaborator clones need coordinated handling. This option needs explicit developer approval and a complete post-rewrite scan. Never force-push this original private repository as part of a rehearsal.

## Isolated rehearsal performed

An isolated temporary Git repository was initialized from the then-current working-tree source files. It contained **65 files**, **zero inherited commits**, **zero refs**, and **zero remotes**. A contact-pattern scan of its text files returned no matches. No commit was created. The candidate and its temporary `.git` directory were deleted after verification; the original `HEAD` and refs were unchanged. This rehearsal verifies the history-separation method, **not** the rights to redistribute assets. The later source snapshot and asset review are recorded separately.

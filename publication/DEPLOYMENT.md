# ACQF DEV publication

Pull requests targeting `dev` build and validate both product contracts and upload
`public-data-site-<commit SHA>` for review. Only successful pushes to `dev` can
publish. The publish job downloads the validated artifact and commits its contents
at the root of `dev-published`. The branch contains generated files only. Each
commit records the source SHA and preserves the previous publication as its parent.

## Rollout

1. Merge the publication changes first. Check that the publish job succeeded.
2. Verify these paths under
   `https://raw.githubusercontent.com/cognizone/acqf-qcp-public/refs/heads/dev-published/`
   before switching the backend. Allow time for raw GitHub caches to refresh.
   - `model/exchange-model.ttl`
   - `model/contexts/import.json`
   - `model/import-frame.json`
3. Deploy the ACQF DEV backend with matching packaged vocabularies. Restart it
   after model changes because it loads SHACL shapes at startup.
4. Check an otherwise valid Egyptian qualification using level 8, then confirm
   that the same import with level 9 fails validation.

ETF PoC DEV continues to use the frozen snapshot. This workflow leaves GitHub
Pages, ACC, PROD and the RDF identifiers unchanged.

## Rollback

Revert the offending source change on `dev` and let CI republish. For immediate
recovery, pin the three backend URLs to the preceding publication commit SHA
in place of `refs/heads/dev-published` and restart ACQF DEV. Restore the branch
URLs after verifying the corrected artifact.

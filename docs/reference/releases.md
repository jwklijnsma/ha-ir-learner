# Releases and CI

- **Lint** (every push and PR): Home Assistant's own `check_config` on the package,
  unit tests on the package and dashboards, `yamllint`, `shellcheck`.
- **Docs**: this site is built with [Zensical](https://zensical.org) on every PR and
  published to GitHub Pages from `main`.
- **Releases**: after a merged PR, `auto-release` starts `release`, which tags
  `vX.Y.Z` (patch by default; label a PR `release:minor` or `release:major`) on a
  commit that passed lint, with notes from the merged PRs and `ir_learner.yaml`
  attached.
- **Renovate** keeps the Actions and docs dependencies up to date; patch and minor
  updates merge themselves once all checks pass.

Pin a version by downloading `ir_learner.yaml` from a
[release](https://github.com/jwklijnsma/ha-ir-learner/releases) instead of `main`.

## Runners

The workflows run on GitHub-hosted runners. To use your own self-hosted runner,
set the repository variable `RUNNER_LABELS` (Settings → Secrets and variables →
Actions → Variables) to a JSON list such as `["self-hosted","projects"]`. The
Home Assistant config check always runs on GitHub-hosted runners, because it needs Docker.

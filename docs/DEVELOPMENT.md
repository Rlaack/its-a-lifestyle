# It's a Lifestyle development notes

Follows the [Cyber Affinity LLC development standards](https://github.com/Rlaack/dev-standards/blob/main/STANDARDS.md). This file lists only this repo's commands and exceptions.

## Checks

GitHub Actions is off. These local checks replace it ([standards section 17](https://github.com/Rlaack/dev-standards/blob/main/STANDARDS.md#17-checks-without-github-actions)).

| When | Command |
| --- | --- |
| Before every push (automatic once the hook is on) | `scripts/check.sh` |
| Before merging to `main` or releasing | `scripts/check.sh --full` |
| Turn on the pre-push hook, once per clone | `git config core.hooksPath scripts/git-hooks` |

- Fast checks: type check, lint, dependency audit.
- `--full` adds: nothing.

© 2026 Cyber Affinity LLC. All rights reserved.

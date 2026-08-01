## Description

Please include a summary of the change and which issue is fixed.

## Type of change

Create a branch matching the type before opening the PR:

**Auto-numbered (A)** or **descriptive (B)** — pick one:

- [ ] **A** Bug fix — `./branch-name.sh bugfix [description]` → `bugfix-003`
- [ ] **A** New feature — `./branch-name.sh feature [description]` → `feature-007`
- [ ] **A** Documentation — `./branch-name.sh docs [description]` → `docs-012`
- [ ] **A** Breaking change — `./branch-name.sh alarm-asap [description]` → `alarm-asap-001`

**Or use descriptive names directly:**
- [ ] **B** Bug fix — `git checkout -b bugfix-wrong-time-eta`
- [ ] **B** New feature — `git checkout -b feature-auto-update-curl`
- [ ] **B** Documentation — `git checkout -b docs-readme-rewrite`
- [ ] **B** Breaking change — `git checkout -b alarm-asap-rm-system-dirs`

## Checklist

- [ ] I have tested my changes locally.
- [ ] I have updated the documentation (if applicable).
- [ ] I have followed the code style of this project.
- [ ] My changes generate no new warnings or errors.
- [ ] I have checked `bash -n shred-dir.sh` for syntax errors.
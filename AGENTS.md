# Repository Guidelines

## Project Structure & Module Organization

`ansible/` contains the deployable infrastructure: `site.yml` is the tagged entrypoint, `inventory/` holds host and group variables, and `roles/` contains the `gost`, `firewall`, and `easyproxies` roles. Keep role-specific defaults, tasks, handlers, and Jinja templates together. `test/` is a Docker Compose runtime harness for four exit nodes plus the central pool; `test/verify.sh` performs smoke checks. `docs/adr/` records architecture decisions, while `CONTEXT.md` is the domain glossary and `docs/agents/` contains agent workflow notes.

## Build, Test, and Development Commands

There is no application build step. From `ansible/`, run:

```bash
ansible-playbook -i inventory/hosts.yml site.yml --list-hosts
ansible-playbook site.yml --syntax-check
ansible-playbook site.yml --check
ansible-playbook site.yml --tags gost       # or firewall / central
```

Use the first three commands to validate inventory, syntax, and a dry run; apply a selected role with its tag. For local runtime verification:

```bash
cd test && docker compose up -d --build && ./verify.sh
```

Stop and restart individual services with `docker compose stop gost-sg2` and `docker compose start gost-sg2` when checking failover.

## Coding Style & Naming Conventions

Use two-space YAML indentation, lowercase kebab-case for role names and service identifiers, and descriptive snake_case Ansible variables. Keep secrets out of version control; replace `YOUR_*` inventory placeholders locally and never commit real credentials. Match terminology in `CONTEXT.md`, and document architectural changes as a new numbered ADR.

## Testing Guidelines

Tests are shell- and Docker-based rather than framework-based. `test/verify.sh` checks HTTP/SOCKS5 proxy access, authentication rejection, the management API, and failover readiness. Run it after `docker compose up -d --build`; a non-zero exit means a check failed. Local NAT prevents reliable regional GeoIP validation, so verify region routing on real nodes.

## Commit & Pull Request Guidelines

Use short Conventional Commit-style subjects, such as `feat: ...`, `chore: ...`, or `fix: ...`; include the work-item identifier when useful (for example, `T03`). Pull requests should explain the infrastructure or behavior change, identify affected roles and commands run, link the related issue or task, and call out deployment or secret-handling risks. Include verification output or screenshots/logs for runtime changes.

## Agent-Specific Instructions

Read `CONTEXT.md`, relevant ADRs, and the applicable README before changing behavior. Preserve unrelated working-tree changes. Prefer dry-run and local harness verification before any real deployment.

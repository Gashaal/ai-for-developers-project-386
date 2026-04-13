# Repository Guidelines

## Project Structure & Module Organization
This repository is a small TypeSpec service definition project. The main API contract lives in `main.tsp`, which defines the `DemoService` namespace, models, and the `Widgets` interface. Compiler settings live in `tspconfig.yaml`. Package metadata and dependencies are in `package.json`. Generated OpenAPI artifacts are written to `tsp-output/schema/`; that directory is build output and is ignored by Git.

## Build, Test, and Development Commands
- `npm install`: install the TypeSpec toolchain from `package-lock.json`.
- `npx tsp compile main.tsp`: compile the TypeSpec source and emit OpenAPI 3.1 output into `tsp-output/schema/`.
- `npm exec tsp compile main.tsp --watch`: recompile on file changes while editing the API contract.

There are currently no custom npm scripts, so use the commands above directly.

## Coding Style & Naming Conventions
Use 2-space indentation in `.tsp` files and keep declarations grouped logically: imports, namespace/service metadata, models, then interfaces. Prefer clear singular model names such as `Widget` and descriptive result/error types such as `AnalyzeResult` and `Error`. Keep route and operation names verb-based and concise, for example `list`, `read`, `create`, `update`, `delete`, `analyze`.

## Testing Guidelines
This project does not yet include a dedicated test framework. Treat `npx tsp compile main.tsp` as the required validation step before committing. A change is acceptable only if the compiler succeeds without warnings you introduced and the emitted OpenAPI schema matches the intended contract. If you add more `.tsp` files later, keep validation focused on the root entrypoint or document the new entry command here.

## Commit & Pull Request Guidelines
Recent history uses short imperative commit messages such as `Add README.md` and `Add hexlet-check.yml`. Follow that pattern: `Add widget filtering`, `Update error model`, `Fix analyze route`. Keep each commit scoped to one logical contract change.

For pull requests, include a short summary, list the API changes, and mention the validation command you ran. If the emitted schema or routes changed, include a short note describing the contract impact. Do not edit or remove `.github/workflows/hexlet-check.yml`; the Hexlet checks depend on it.

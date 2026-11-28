# Git workflow — qa-mcp-agent-template

Convención de ramas para cambios en *este* repositorio (humano o agente).
PRs vía GitHub (`gh` / UI). No commits directos a `develop` ni `master`.

## Modelo

```
master                 ← estable
  ↑ PR
develop                ← integración
  ↑ PR
release/vX.Y           ← ventana de release
  ↑ PR
feature/<kebab-name>   ← cambio atómico
```

| Rama | Origen | Destino del PR | Notas |
|---|---|---|---|
| `feature/<nombre>` | `release/vX.Y` activo | ese `release/vX.Y` | kebab-case, un tema por rama |
| `release/vX.Y` | `develop` | `develop` al cerrar | Agrupa features del minor |
| `develop` | — | `master` | Solo merges; sin commits directos |
| `master` | — | — | Solo recibe PR desde `develop` |

## Feature nueva

1. Identificar el `release/vX.Y` activo (último no mergeado a `develop`).
2. `git checkout -b feature/<nombre-corto> release/vX.Y`
3. Commits locales; push con `-u` cuando el usuario lo pida.
4. Abrir PR hacia `release/vX.Y` (no hacia `develop`).
5. Tras el merge, eliminar la rama feature.

## Cerrar release

1. Confirmar features mergeadas en `release/vX.Y`.
2. PR `release/vX.Y` → `develop`.
3. Tras validación: PR `develop` → `master`.
4. Crear `release/vX.(Y+1)` desde `develop` actualizado.

## Versionado

- `v0.1` = baseline inicial.
- Incrementar minor por tanda de features cerradas (`v0.2`, `v0.3`, …).

## HITL

Push, apertura de PR y merge requieren confirmación explícita del usuario
(`AGENTS.md`). Commits locales solo bajo pedido.

# Flujo de ramas (branching) — qa-mcp-agent-template

Convención de ramas para el desarrollo de QA Architect Agent en este repo. Aplica
tanto si trabaja un humano como si el agente crea las ramas/commits/MRs solo.

## Esquema

```
master                     ← versión estable en producción (uso real)
  ↑ (merge cuando develop está actualizado y validado)
develop                    ← integración, siempre desplegable
  ↑ (merge cuando el release está listo)
release/vX.Y               ← agrupa las features de la próxima versión
  ↑ (MR de cada feature al release)
feature/<nombre-corto>     ← una feature/cambio puntual
```

- **`feature/<nombre-corto>`**: se crea **desde la rama `release/vX.Y` activa**
  (no desde `develop`). Nombre en minúsculas, kebab-case, descriptivo del
  cambio (ej. `feature/conventions-bugs`, `feature/local-profiles`). Se abre
  MR hacia el `release/vX.Y` correspondiente.
- **`release/vX.Y`**: agrupa todas las features de la próxima versión antes de
  tocar `develop`/`master`. Se crea desde `develop` al arrancar una nueva
  versión (ej. `release/v0.2`). Cuando el release está listo (todas sus
  features mergeadas y validadas), se mergea a **`develop`**.
- **`develop` → `master`**: `master` nunca recibe el release directamente —
  siempre se actualiza con un MR **`develop` → `master`**, una vez que
  `develop` ya tiene el release integrado. Así `master` es siempre un reflejo
  de `develop`, sin merges paralelos que puedan desincronizarse.
- **`develop`** y **`master`**: nunca reciben commits directos ni features
  directamente — solo reciben merges (`release/vX.Y` → `develop`, y
  `develop` → `master`).

## Versionado

- `v0.1` = MVP inicial (ya en funcionamiento).
- Cada release nuevo suma funcionalidad agrupada: `v0.2`, `v0.3`, etc. No hay
  un criterio estricto de semver todavía — simplemente incrementar el minor
  por cada tanda de features cerradas.

## Flujo para una feature nueva

1. Verificar cuál es el `release/vX.Y` activo (el más reciente que no fue
   mergeado a `develop` todavía).
2. `git checkout -b feature/<nombre-corto> release/vX.Y`
3. Trabajar, commitear, pushear la rama.
4. Abrir MR **hacia `release/vX.Y`** (no hacia `develop` directamente).
5. Una vez mergeada la feature al release, se puede borrar la rama `feature/*`.

## Cerrar un release

1. Confirmar que todas las features planeadas para ese release ya están
   mergeadas en `release/vX.Y`.
2. Abrir MR de `release/vX.Y` → `develop`.
3. Una vez mergeado y validado en `develop`, abrir MR de `develop` → `master`.
4. Crear el próximo `release/vX.(Y+1)` desde `develop` actualizado para
   arrancar la siguiente tanda de features.

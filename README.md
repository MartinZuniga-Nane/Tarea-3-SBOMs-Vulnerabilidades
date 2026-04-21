# Ciberseguridad 2026 - SBOMs y Vulnerabilidades

Proyecto para analizar seguridad de multiples repositorios usando:

- SBOM (inventario de componentes) con Syft
- Vulnerabilidades de dependencias con Grype
- Hallazgos de codigo con CodeQL

El objetivo es que cualquier persona pueda replicar el flujo completo en el
mismo entorno usando Dev Container.

## Como correr el proyecto (recomendado)

### Requisitos

- Docker Desktop instalado y encendido
- Visual Studio Code
- Extension "Dev Containers" de Microsoft

### Pasos

1. Clona el repositorio:

```bash
git clone https://github.com/dci-courses/ciberseguridad_2026.git
cd ciberseguridad_2026
```

2. Abre en VS Code:

```bash
code .
```

3. Abre el Dev Container:

- `Ctrl + Shift + P`
- `Dev Containers: Rebuild and Reopen in Container`

4. Verifica herramientas:

```bash
uv run scripts/generate_codeql.py --diagnose
uv run scripts/generate_grype.py --diagnose
```

5. Ejecuta el notebook principal:

- Archivo: `nbs/analysis/sbom_vulnerabilidades_analisis.ipynb`
- Kernel: `Python (ciberseguridad)`
- Accion: `Run All`

## Como funciona el proyecto

El flujo tiene 4 etapas:

1. **Entrada de repositorios**
   - Se define en `data/repos.json`.
   - Los repos se materializan en `data/repos/` (submodulos).

2. **Generacion de artefactos**
   - `scripts/generate_sboms.py` -> `data/results/*-sbom.json`
   - `scripts/generate_grype.py` -> `data/results/*-grype.json`
   - `scripts/generate_codeql.py` -> `data/results/*-codeql.json`

3. **Consolidacion y analisis**
   - Notebook `nbs/analysis/sbom_vulnerabilidades_analisis.ipynb`
   - Une resultados de SBOM, Grype y CodeQL
   - Calcula tablas comparativas y un `risk_score` por repositorio

4. **Export de resultados**
   - CSV en `data/results/analysis/`
   - Ejemplos: `repos_resumen.csv`, `grype_resumen.csv`,
     `codeql_resumen.csv`

## Comandos utiles

Ejecutar flujo completo por terminal:

```bash
uv run scripts/generate_sboms.py
uv run scripts/generate_codeql.py
uv run scripts/generate_grype.py
```

Actualizar submodulos desde `data/repos.json`:

```bash
uv run scripts/add_submodules.py
git submodule update --init --recursive
```

## Estructura del proyecto

```text
.
├── data/
│   ├── repos/              # Repositorios a analizar (submodulos)
│   ├── results/            # Salidas JSON de SBOM/Grype/CodeQL
│   └── repos.json          # Lista de repositorios de entrada
├── nbs/
│   └── analysis/
│       └── sbom_vulnerabilidades_analisis.ipynb
├── scripts/
│   ├── add_submodules.py
│   ├── generate_sboms.py
│   ├── generate_grype.py
│   └── generate_codeql.py
├── .devcontainer/
└── README.md
```

## Notas de reproducibilidad

- El camino soportado oficialmente es Dev Container.
- Evita mezclar ejecucion local fuera del contenedor para no introducir
  diferencias de versiones.
- Si re-ejecutas los scripts, el notebook vuelve a calcular todo con los JSON
  mas recientes.

## Solucion de problemas rapida

- **No abre el container**: revisa Docker encendido y extension Dev Containers.
- **No aparece kernel en notebook**: recarga ventana (`Developer: Reload
  Window`) y vuelve a seleccionar `Python (ciberseguridad)`.
- **Falla CodeQL/Grype**: corre los comandos `--diagnose` y revisa que todo
  marque OK.

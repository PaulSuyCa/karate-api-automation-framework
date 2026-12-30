# Karate API Automation Framework

[![Maven Security Baseline](https://github.com/PaulSuyCa/karate-api-automation-framework/actions/workflows/maven-security.yml/badge.svg)](https://github.com/PaulSuyCa/karate-api-automation-framework/actions/workflows/maven-security.yml)

Framework de automatización de pruebas API con Karate DSL y Java. Evoluciona un reto técnico de validación de usuarios de [ServeRest](https://serverest.dev/), con cobertura CRUD, validaciones JSON y generación dinámica de datos.

## Stack y requisitos

- JDK 21 LTS (Eclipse Temurin recomendado).
- Maven 3.9.x.
- Karate 2.1.5 (`karate-junit6`) y JUnit Jupiter 6.1.3.
- Logback 1.6.8; generación nativa de reportes Karate.

Verificar las herramientas antes de ejecutar:

```bash
java -version
javac -version
mvn -version
```

Maven debe mostrar Java 21. Si no es así, revisar `JAVA_HOME`.

## Arquitectura

```text
.
├── .github/workflows/            # Auditoría y regresión aislada DEV/CERT
├── src/test/java/
│   ├── compatibility/           # Escenarios aislados
│   ├── features/serverUsuarios/ # Pruebas CRUD
│   ├── helpers/                  # Generación de datos
│   ├── resources/
│   │   ├── dataPath/             # Datos por ambiente
│   │   └── schema/               # Esquemas JSON
│   ├── runner/                   # Smoke JUnit y runner de integración explícito
│   ├── karate-config.js          # Configuración DEV/CERT
│   └── logback-test.xml          # Logging
└── pom.xml
```

## Ejecución

```bash
git clone https://github.com/PaulSuyCa/karate-api-automation-framework.git
cd karate-api-automation-framework
```

### Compatibilidad (sin API externa)

```bash
mvn clean test
```

Por defecto Surefire solo ejecuta `KarateCompatibilityTest`: valida el motor contra un servidor HTTP local, la generación de datos y el matching JSON. El runner de integración `ServeRestRegressionIT` debe seleccionarse de forma explícita.

### Regresión API aislada

Los casos de POST se contrastan con el contrato de [ServeRest 3.8.0](https://github.com/ServeRest/ServeRest/releases/tag/v3.8.0). Los nueve escenarios validan campos obligatorios ausentes, JSON vacío y campos vacíos con HTTP 400 y mensajes específicos. No se ejecutan contra la API pública.

**Linux / macOS / WSL** (Docker, Bash, curl y jq):

```bash
bash scripts/run-serverest-regression.sh dev post
bash scripts/run-serverest-regression.sh cert post
```

El script crea un contenedor efímero del release 3.8.0, verifica su versión, asigna un puerto loopback y lo elimina al finalizar. Para Windows PowerShell, iniciar una instancia aislada:

```powershell
docker run --rm -p 127.0.0.1:3000:3000 paulogoncalvesbh/serverest:3.8.0
```

En otra terminal:

```powershell
mvn clean test "-Dtest=ServeRestRegressionIT" "-Dkarate.env=dev" "-Dserverest.baseUrl=http://127.0.0.1:3000" "-Dregression.tags=@PostServerUsuarios"
```

La suite completa (`@ServerUsuarios`) sigue en estabilización: contiene casos con fixtures históricos e IDs fijos que se revisarán antes de convertirla en un check obligatorio. Para una ejecución exploratoria aislada, usar `bash scripts/run-serverest-regression.sh dev full` o seleccionar `full`. DEV y CERT eligen los archivos de datos correspondientes, no servidores externos. El runner rechaza destinos distintos de HTTP sobre 127.0.0.1.

## Reportes y calidad

| Evidencia | Ruta |
|---|---|
| Reporte API | `target/karate-reports/karate-summary.html` |
| Reporte compatibilidad | `target/karate-compatibility-reports/karate-summary.html` |
| Reportes JUnit | `target/surefire-reports/` |
| Logs | `target/karate.log` |

El workflow automático **Maven Security Baseline** resuelve las dependencias de Maven (incluido el alcance de pruebas), construye un SBOM CycloneDX, ejecuta OSV-Scanner y valida el runtime aislado con Java 21; también ejecuta la regresión POST sobre una instancia ServeRest 3.8.0 efímera. Conserva el árbol de dependencias, informe OSV, hallazgos y reportes como artefactos de Actions. Un fallo del escáner impide aprobar el control. El workflow manual **Karate API Regression** permite seleccionar DEV/CERT y POST/full; la suite completa no es aún una compuerta de calidad. La imagen está fijada por versión y contrastada por el endpoint `/version`; todavía no por un digest de imagen.

Karate 2.1.5 incorpora una actualización de Thymeleaf y sus dependencias transitivas; el escaneo del árbol resuelto es la evidencia para verificar la remediación de [GHSA-crwc-vw2r-qr6m](https://github.com/advisories/GHSA-crwc-vw2r-qr6m), no la versión de Java por sí sola.

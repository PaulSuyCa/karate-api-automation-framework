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
├── .github/workflows/            # Auditoría y ejecución manual DEV/CERT
├── src/test/java/
│   ├── compatibility/           # Escenarios aislados
│   ├── features/serverUsuarios/ # Pruebas CRUD
│   ├── helpers/                  # Generación de datos
│   ├── resources/
│   │   ├── dataPath/             # Datos por ambiente
│   │   └── schema/               # Esquemas JSON
│   ├── runner/                   # Runners JUnit y aserciones de resultados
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
mvn clean test "-Dtest=KarateCompatibilityTest"
```

Valida el motor Karate contra un servidor HTTP local, la generación de datos y el matching JSON. Es el smoke utilizado en CI.

### Pruebas API de usuarios

El runner de regresión selecciona `@ServerUsuarios`. DEV y CERT utilizan distintos archivos de datos; ambos apuntan actualmente a la API pública de ServeRest. Ejecutar únicamente con autorización y disponibilidad del entorno, ya que los casos realizan operaciones CRUD.

```bash
mvn clean test "-Dtest=runnerTest" "-Dkarate.env=dev"
mvn clean test "-Dtest=runnerTest" "-Dkarate.env=cert"
```

El ambiente por defecto es DEV. `mvn clean test` ejecuta ambos runners, incluida la suite externa.

## Reportes y calidad

| Evidencia | Ruta |
|---|---|
| Reporte API | `target/karate-reports/karate-summary.html` |
| Reporte compatibilidad | `target/karate-compatibility-reports/karate-summary.html` |
| Reportes JUnit | `target/surefire-reports/` |
| Logs | `target/karate.log` |

El workflow automático **Maven Security Baseline** resuelve las dependencias de Maven (incluido el alcance de pruebas), construye un SBOM CycloneDX, ejecuta OSV-Scanner y valida el runtime aislado con Java 21. Conserva el árbol de dependencias, informe OSV, hallazgos y reportes como artefactos de Actions. Un fallo del escáner impide aprobar el control. Las regresiones contra ServeRest se ejecutan manualmente hasta disponer de un entorno aislado representativo.

Karate 2.1.5 incorpora una actualización de Thymeleaf y sus dependencias transitivas; el escaneo del árbol resuelto es la evidencia para verificar la remediación de [GHSA-crwc-vw2r-qr6m](https://github.com/advisories/GHSA-crwc-vw2r-qr6m), no la versión de Java por sí sola.

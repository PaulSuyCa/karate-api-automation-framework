# Karate API Automation Framework

[![Karate Security and Quality Gate](https://github.com/PaulSuyCa/karate-api-automation-framework/actions/workflows/maven-security.yml/badge.svg)](https://github.com/PaulSuyCa/karate-api-automation-framework/actions/workflows/maven-security.yml)

Framework de automatización API con Karate DSL y Java para validar el servicio de usuarios de [ServeRest](https://serverest.dev/). Evoluciona un reto técnico con pruebas aisladas, contratos, datos independientes, limpieza por escenario y evidencias reproducibles.

## Stack

- JDK 21 LTS (Eclipse Temurin recomendado), Maven 3.9.x.
- Karate 2.1.5 (`karate-junit6`), JUnit Jupiter 6.1.3 y Logback 1.6.8.
- ServeRest 3.8.0 en Docker para la regresión; Java HTTP local para compatibilidad.
- Desarrollo: `1.0.0-SNAPSHOT`. La publicación de una versión estable requiere superar los controles de calidad.

```bash
java -version
javac -version
mvn -version
```

Verifica que Maven utilice Java 21 (`JAVA_HOME`).

## Arquitectura

```text
.
├── .github/workflows/            # Quality gate y ejecución manual DEV/CERT
├── scripts/                      # Orquestación del entorno aislado
├── src/test/java/
│   ├── compatibility/           # Compatibilidad HTTP y datos
│   ├── features/serverUsuarios/ # Escenarios funcionales por endpoint
│   ├── helpers/                  # Datos dinámicos, creación y limpieza de recursos
│   ├── resources/
│   │   ├── dataPath/             # Perfiles DEV/CERT sin IDs ni correos fijos
│   │   └── schema/               # Contratos JSON
│   ├── runner/                   # Runners JUnit y aserciones de resultados
│   ├── karate-config.js          # Configuración de runtime sin API pública
│   └── logback-test.xml          # Logging
└── pom.xml
```

## Cobertura funcional

| Grupo | Escenarios por ambiente |
|---|---:|
| POST /usuarios: campos ausentes, vacíos y JSON vacío | 9 |
| GET /usuarios: filtros, respuestas y errores | 18 |
| GET /usuarios/{id}: existente, inválido y ausente | 3 |
| PUT /usuarios/{id}: actualización, alta, duplicado y validaciones | 13 |
| DELETE /usuarios/{id}: eliminación, ausencia, path y carrito | 4 |
| CRUD: ciclo completo con duplicado | 1 |
| Generación de datos independientes | 1 |
| **Total de regresión** | **49** |

Los mensajes y estados HTTP se contrastan con el código y pruebas de [ServeRest 3.8.0](https://github.com/ServeRest/ServeRest/tree/v3.8.0). Los escenarios crean sus propios recursos; el hook `afterScenario` registra y elimina usuarios, productos y carritos incluso si una aserción falla. Se elimina el contenedor al finalizar. No se depende de usuarios ni IDs precargados. No se envían operaciones a la API pública.

## Ejecución

```bash
git clone https://github.com/PaulSuyCa/karate-api-automation-framework.git
cd karate-api-automation-framework
mvn clean test
```

Maven ejecuta el smoke de compatibilidad contra HTTP local (dos escenarios) y los tests unitarios de limpieza (dos pruebas). La clase `ServeRestRegressionIT` es de integración y requiere selección explícita.

### Regresión aislada: Linux, macOS y WSL

Requiere Docker, Bash, curl y jq. Se crea un contenedor efímero, se verifica la versión y se asigna un puerto aleatorio limitado a 127.0.0.1.

```bash
bash scripts/run-serverest-regression.sh dev full
bash scripts/run-serverest-regression.sh cert full
# Validación enfocada:
bash scripts/run-serverest-regression.sh dev post
```

DEV/CERT seleccionan perfiles de datos sintéticos, no endpoints externos. La imagen de ServeRest está fijada por versión y contrastada por `/version`; todavía no por digest.

### Windows PowerShell

Inicia una instancia **nueva y desechable** en una terminal:

```powershell
docker run --rm -p 127.0.0.1:3000:3000 paulogoncalvesbh/serverest:3.8.0
```

En otra terminal verifica la versión y ejecuta:

```powershell
Invoke-RestMethod http://127.0.0.1:3000/version
mvn clean test "-Dtest=ServeRestRegressionIT" "-Dkarate.env=dev" "-Dserverest.baseUrl=http://127.0.0.1:3000" "-Dregression.tags=@ServerUsuarios"
```

Detén el contenedor al terminar. El runner rechaza destinos distintos de HTTP sobre 127.0.0.1. Utiliza únicamente tu propia instancia de prueba.

## Reportes y CI

| Evidencia | Ruta |
|---|---|
| Regresión API | `target/karate-reports/<ambiente>/<suite>/karate-summary.html` |
| JSON de eventos | `target/karate-reports/<ambiente>/<suite>/karate-json/karate-events.jsonl` |
| Compatibilidad | `target/karate-compatibility-reports/karate-summary.html` |
| Reportes JUnit | `target/surefire-reports/` |
| Logs | `target/karate.log` |

**Karate Security and Quality Gate** resuelve el árbol Maven, genera SBOM CycloneDX (incluido test), verifica con OSV-Scanner y ejecuta compatibilidad, pruebas unitarias y la regresión completa DEV y CERT en instancias efímeras separadas. Publica evidencia incluso cuando un control falla. El gate falla si OSV detecta vulnerabilidades, si falla una prueba o si falta la evidencia requerida.

**Karate API Regression** permite ejecutar manualmente POST o full en DEV/CERT. Los reportes pueden contener credenciales y tokens de prueba efímeros: no usar secretos ni datos reales.

La remediación de [GHSA-crwc-vw2r-qr6m](https://github.com/advisories/GHSA-crwc-vw2r-qr6m) se confirma con OSV sobre el árbol Maven resuelto, no solo con el cambio de Java.

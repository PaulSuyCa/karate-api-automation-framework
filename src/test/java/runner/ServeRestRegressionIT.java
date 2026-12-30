package runner;

import io.karatelabs.core.Runner;
import io.karatelabs.core.SuiteResult;
import org.junit.jupiter.api.Test;

import java.net.URI;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Opt-in integration runner. Surefire's default test patterns do not select *IT.
 * Execute only against an isolated ServeRest instance on loopback.
 */
public class ServeRestRegressionIT {
    @Test
    void runsAgainstIsolatedServeRest() {
        String env = System.getProperty("karate.env", "dev");
        String tag = System.getProperty("regression.tags", "@PostServerUsuarios");
        String baseUrl = System.getProperty("serverest.baseUrl", "");

        assertTrue(Set.of("dev", "cert").contains(env), "karate.env must be dev or cert");
        assertTrue(Set.of("@PostServerUsuarios", "@ServerUsuarios").contains(tag),
                "regression.tags must be @PostServerUsuarios or @ServerUsuarios");

        URI target = URI.create(baseUrl);
        assertTrue("http".equals(target.getScheme())
                        && "127.0.0.1".equals(target.getHost())
                        && target.getPort() > 0
                        && (target.getPath().isEmpty() || "/".equals(target.getPath()))
                        && target.getUserInfo() == null
                        && target.getQuery() == null
                        && target.getFragment() == null,
                "Set -Dserverest.baseUrl=http://127.0.0.1:<port> for an isolated instance; public hosts are not allowed");

        SuiteResult result = Runner.path("classpath:features")
                .karateEnv(env)
                .systemProperty("serverest.baseUrl", baseUrl.replaceAll("/$", ""))
                .tags(tag)
                .outputDir("target/karate-reports")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .outputJsonLines(true)
                .parallel(1);
        assertTrue(result.getScenarioCount() > 0, "No scenarios selected");
        if ("@PostServerUsuarios".equals(tag)) {
            assertEquals(9, result.getScenarioCount(), "Expected all nine POST validation scenarios");
        }
        assertEquals(0, result.getScenarioFailedCount(), String.join("\n", result.getErrors()));
        assertEquals(result.getScenarioCount(), result.getScenarioPassedCount());
    }
}

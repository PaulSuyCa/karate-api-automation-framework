package runner;

import io.karatelabs.core.Runner;
import io.karatelabs.core.SuiteResult;
import org.junit.jupiter.api.Test;

import helpers.ScenarioCleanup;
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
        String tag = System.getProperty("regression.tags", "@ServerUsuarios");
        String baseUrl = System.getProperty("serverest.baseUrl", "");

        assertTrue(Set.of("dev", "cert").contains(env), "karate.env must be dev or cert");
        assertTrue(Set.of("@PostServerUsuarios", "@ServerUsuarios").contains(tag),
                "regression.tags must be @PostServerUsuarios or @ServerUsuarios");

        String target = ScenarioCleanup.isolatedTarget(baseUrl).toString();
        String scope = "@PostServerUsuarios".equals(tag) ? "post" : "full";

        SuiteResult result = Runner.path("classpath:features")
                .karateEnv(env)
                .systemProperty("serverest.baseUrl", target)
                .tags(tag)
                .outputDir("target/karate-reports/" + env + "/" + scope)
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .outputJsonLines(true)
                .parallel(1);
        int expectedScenarios = "post".equals(scope) ? 9 : 49;
        assertEquals(expectedScenarios, result.getScenarioCount(), "Expected all selected scenarios");
        assertEquals(0, result.getScenarioFailedCount(), String.join("\n", result.getErrors()));
        assertEquals(result.getScenarioCount(), result.getScenarioPassedCount());
    }
}

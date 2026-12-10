package runner;

import io.karatelabs.core.Runner;
import io.karatelabs.core.SuiteResult;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

public class runnerTest {
    @Test
    void testParallel() {
        SuiteResult result = Runner.path("classpath:features")
                .karateEnv(System.getProperty("karate.env", "dev"))
                .tags("@ServerUsuarios")
                .outputDir("target/karate-reports")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .outputJsonLines(true)
                .parallel(2);
        assertTrue(result.getScenarioCount() > 0, "No scenarios selected");
        assertEquals(0, result.getScenarioFailedCount(), String.join("\n", result.getErrors()));
    }
}

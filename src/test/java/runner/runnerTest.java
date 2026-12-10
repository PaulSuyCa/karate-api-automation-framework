package runner;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class runnerTest {
    @BeforeEach
    public void setUpEnvironment() {
        System.setProperty("karate.env", System.getProperty("karate.env", "cert"));
    }

    @Test
    void testParallel() {
        Results results = Runner.path("classpath:features")
                .tags("@ServerUsuarios")
                .outputCucumberJson(true)
                .parallel(2);
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}

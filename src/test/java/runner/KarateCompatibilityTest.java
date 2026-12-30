package runner;

import com.sun.net.httpserver.HttpServer;
import io.karatelabs.core.Runner;
import io.karatelabs.core.SuiteResult;
import org.junit.jupiter.api.Test;

import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class KarateCompatibilityTest {
    @Test
    void validatesRuntimeWithoutExternalApi() throws Exception {
        HttpServer server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        server.createContext("/health", exchange -> {
            byte[] body = "{\"status\":\"ok\"}".getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().set("Content-Type", "application/json");
            exchange.sendResponseHeaders(200, body.length);
            try (var output = exchange.getResponseBody()) {
                output.write(body);
            }
        });
        server.start();
        try {
            SuiteResult result = Runner.path("classpath:compatibility/runtime.feature")
                    .karateEnv("dev")
                    .systemProperty("smoke.baseUrl", "http://127.0.0.1:" + server.getAddress().getPort())
                    .outputDir("target/karate-compatibility-reports")
                    .outputJsonLines(true)
                    .outputCucumberJson(true)
                    .outputJunitXml(true)
                    .parallel(1);
            assertEquals(2, result.getScenarioCount(), "Expected two compatibility scenarios");
            assertEquals(0, result.getScenarioFailedCount(), String.join("\n", result.getErrors()));
            assertEquals(2, result.getScenarioPassedCount());
        } finally {
            server.stop(0);
        }
    }
}

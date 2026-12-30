package helpers;

import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.Test;

import java.net.InetSocketAddress;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class ScenarioCleanupTest {
    private static final String USER = "User123456789012";
    private static final String PRODUCT = "Prod123456789012";

    @Test
    void cleansCartBeforeProductAndUserEvenIfProductFails() throws Exception {
        List<String> calls = Collections.synchronizedList(new ArrayList<>());
        HttpServer server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        server.createContext("/", exchange -> {
            String path = exchange.getRequestURI().getPath();
            calls.add(exchange.getRequestMethod() + " " + path);
            int code = path.startsWith("/produtos/") ? 500 : 200;
            if (!path.startsWith("/usuarios/")
                    && !"Bearer fixture-token".equals(exchange.getRequestHeaders().getFirst("Authorization"))) {
                code = 401;
            }
            exchange.sendResponseHeaders(code, -1);
            exchange.close();
        });
        server.start();
        try {
            ScenarioCleanup cleanup = new ScenarioCleanup("http://127.0.0.1:" + server.getAddress().getPort());
            cleanup.trackUser(USER);
            cleanup.trackProduct(PRODUCT, "Bearer fixture-token");
            cleanup.trackCart("Bearer fixture-token");
            IllegalStateException error = assertThrows(IllegalStateException.class, cleanup::close);
            assertTrue(error.getMessage().contains("/produtos/" + PRODUCT + " -> HTTP 500"));
            assertEquals(List.of("DELETE /carrinhos/cancelar-compra", "DELETE /produtos/" + PRODUCT,
                    "DELETE /usuarios/" + USER), calls);
        } finally {
            server.stop(0);
        }
    }

    @Test
    void rejectsNonLoopbackAndInvalidResources() {
        assertThrows(IllegalArgumentException.class, () -> ScenarioCleanup.isolatedTarget("https://serverest.dev"));
        assertThrows(IllegalArgumentException.class, () -> ScenarioCleanup.isolatedTarget("http://127.0.0.1:3000/other"));
        assertThrows(IllegalArgumentException.class, () -> ScenarioCleanup.isolatedTarget("http://127.0.0.1:65536"));
        assertEquals("http://127.0.0.1:3000", ScenarioCleanup.isolatedTarget("http://127.0.0.1:3000/").toString());
        try (ScenarioCleanup cleanup = new ScenarioCleanup("http://127.0.0.1:3000")) {
            assertThrows(IllegalArgumentException.class, () -> cleanup.trackUser("../usuarios"));
            assertThrows(IllegalArgumentException.class, () -> cleanup.trackCart("invalid"));
        }
    }
}

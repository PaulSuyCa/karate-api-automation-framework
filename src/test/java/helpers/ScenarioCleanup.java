package helpers;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** Tracks only resources created by the current scenario and cleans them even after failures. */
public final class ScenarioCleanup implements AutoCloseable {
    private static final Duration TIMEOUT = Duration.ofSeconds(5);
    private final URI base;
    private final HttpClient client;
    private final Set<String> users = new LinkedHashSet<>();
    private final Map<String, String> products = new LinkedHashMap<>();
    private final Set<String> carts = new LinkedHashSet<>();

    public ScenarioCleanup(String baseUrl) {
        base = isolatedTarget(baseUrl);
        client = HttpClient.newBuilder()
                .connectTimeout(TIMEOUT)
                .followRedirects(HttpClient.Redirect.NEVER)
                .build();
    }

    public static URI isolatedTarget(String baseUrl) {
        URI uri = URI.create(baseUrl);
        if (!"http".equals(uri.getScheme()) || !"127.0.0.1".equals(uri.getHost())
                || uri.getPort() < 1 || uri.getPort() > 65535
                || (!"".equals(uri.getPath()) && !"/".equals(uri.getPath()))
                || uri.getUserInfo() != null || uri.getQuery() != null || uri.getFragment() != null) {
            throw new IllegalArgumentException(
                    "Set -Dserverest.baseUrl=http://127.0.0.1:<port> for an isolated instance");
        }
        return URI.create("http://127.0.0.1:" + uri.getPort());
    }

    public void trackUser(String id) {
        users.add(resourceId(id));
    }

    public void trackProduct(String id, String authorization) {
        products.put(resourceId(id), bearer(authorization));
    }

    // Register before cart creation, so a partially successful request can still be cleaned.
    public void trackCart(String authorization) {
        carts.add(bearer(authorization));
    }

    private static String resourceId(String id) {
        if (id == null || !id.matches("[a-zA-Z0-9]{16}")) {
            throw new IllegalArgumentException("Invalid generated ServeRest resource ID");
        }
        return id;
    }

    private static String bearer(String authorization) {
        if (authorization == null || !authorization.startsWith("Bearer ") || authorization.length() <= 7
                || authorization.contains("\r") || authorization.contains("\n")) {
            throw new IllegalArgumentException("Invalid test authorization");
        }
        return authorization;
    }

    @Override
    public void close() {
        List<String> errors = new ArrayList<>();
        try {
            // A cart can block user and product deletion. Cancel it first while its user exists.
            for (String token : carts) delete("/carrinhos/cancelar-compra", token, errors);
            products.forEach((id, token) -> delete("/produtos/" + id, token, errors));
            for (String id : users) delete("/usuarios/" + id, null, errors);
        } finally {
            carts.clear();
            products.clear();
            users.clear();
            client.close();
        }
        if (!errors.isEmpty()) {
            throw new IllegalStateException("Scenario cleanup failed: " + String.join("; ", errors));
        }
    }

    private void delete(String path, String token, List<String> errors) {
        try {
            HttpRequest.Builder request = HttpRequest.newBuilder(base.resolve(path))
                    .timeout(TIMEOUT)
                    .DELETE();
            if (token != null) request.header("Authorization", token);
            int status = client.send(request.build(), HttpResponse.BodyHandlers.discarding()).statusCode();
            if (status != 200) errors.add(path + " -> HTTP " + status);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            errors.add(path + " -> interrupted");
        } catch (Exception e) {
            errors.add(path + " -> " + e.getClass().getSimpleName());
        }
    }
}

package vn.edu.ptit.shoe_shop;

import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.resttestclient.TestRestTemplate;
import org.springframework.boot.resttestclient.autoconfigure.AutoConfigureTestRestTemplate;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpStatus;
import org.springframework.test.context.ActiveProfiles;
import static org.junit.jupiter.api.Assertions.*;

@ActiveProfiles("lab")
@AutoConfigureTestRestTemplate
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class ShoeShopApplicationTests {
    @Autowired
    private TestRestTemplate http;
    @Value("${BOOTSTRAP_ADMIN_PASSWORD}")
    private String password;

    @Test
    void readinessChecksDatabaseAndRedis() {
        var response = http.getForEntity("/actuator/health/readiness", String.class);
        assertEquals(HttpStatus.OK, response.getStatusCode());
        assertNotNull(response.getBody());
        assertTrue(response.getBody().contains("UP"));
    }

    @Test
    void bootstrapUserCanLoginThroughDatabaseAndRedis() {
        var response = http.postForEntity("/api/v1/auth/login",
                Map.of("username", "superadmin123", "password", password), String.class);
        assertEquals(HttpStatus.OK, response.getStatusCode());
        assertNotNull(response.getBody());
        assertTrue(response.getBody().contains("accessToken"));
        assertNotNull(response.getHeaders().getFirst("Set-Cookie"));
    }

    @Test
    void externalIntegrationIsExplicitlyUnavailable() {
        var response = http.postForEntity("/api/v1/auth/register", Map.of(), String.class);
        assertEquals(HttpStatus.SERVICE_UNAVAILABLE, response.getStatusCode());
    }
}

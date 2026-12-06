package vn.edu.ptit.shoe_shop.config;

import java.io.IOException;
import java.util.Map;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;
import org.springframework.context.annotation.Profile;
import org.springframework.core.Ordered;
import org.springframework.web.filter.OncePerRequestFilter;
import vn.edu.ptit.shoe_shop.service.EmailService;
import vn.edu.ptit.shoe_shop.service.Cloudinary.UploadImageFile;

@Configuration
@Profile("lab")
public class LabIntegrationConfiguration {
    @Bean
    @Primary
    public EmailService disabledLabEmail() {
        return new EmailService() {
            public void sendEmailSync(String to, String subject, String content,
                                      boolean multipart, boolean html) {
                throw new UnsupportedOperationException("Email is disabled in the lab");
            }
            public void sendEmailFromTemplateSync(String to, String subject,
                    String template, Map<String, Object> variables) {
                throw new UnsupportedOperationException("Email is disabled in the lab");
            }
        };
    }

    @Bean
    @Primary
    public UploadImageFile disabledLabUpload() {
        return (file, folder, id) -> {
            throw new IOException("Image upload is disabled in the lab");
        };
    }

    @Bean
    public FilterRegistrationBean<OncePerRequestFilter> labIntegrationGuard() {
        OncePerRequestFilter filter = new OncePerRequestFilter() {
            @Override
            protected void doFilterInternal(HttpServletRequest request,
                    HttpServletResponse response, FilterChain chain)
                    throws ServletException, IOException {
                String path = request.getRequestURI();
                boolean blocked = path.startsWith("/oauth2/")
                        || path.startsWith("/login/oauth2/")
                        || path.startsWith("/api/v1/payment")
                        || path.contains("vnpay")
                        || (!"GET".equals(request.getMethod()) && path.startsWith("/api/v1/orders"))
                        || path.startsWith("/api/v1/checkout")
                        || path.startsWith("/api/v1/lab-disabled/")
                        || path.startsWith("/api/v1/cloudinary/")
                        || path.matches("/api/v1/auth/(register|verify|verify-otp|forgot-password|reset-password|oauth2-success|user-info)");
                if (blocked) {
                    response.setStatus(503);
                    response.setContentType("application/json");
                    response.getWriter().write("{\"message\":\"Integration disabled in lab profile\"}");
                    return;
                }
                chain.doFilter(request, response);
            }
        };
        FilterRegistrationBean<OncePerRequestFilter> registration = new FilterRegistrationBean<>(filter);
        registration.setOrder(Ordered.HIGHEST_PRECEDENCE + 20);
        return registration;
    }
}

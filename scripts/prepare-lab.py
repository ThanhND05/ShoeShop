from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
JAVA = ROOT / "ShoeShopBE/src/main/java/vn/edu/ptit/shoe_shop"

def edit(path, transform):
    old = path.read_text(encoding="utf-8")
    new = transform(old)
    if new != old:
        path.write_text(new, encoding="utf-8", newline="\n")
        print("Updated:", path.relative_to(ROOT))

def replace_required(text, old, new):
    if new in text:
        return text
    if text.count(old) != 1:
        raise RuntimeError("Source differs from reviewed version: " + old)
    return text.replace(old, new, 1)

edit(ROOT / "ShoeShopFE/src/utils/request.js", lambda s: replace_required(
    s, 'const API_DOMAIN = "http://localhost:8080/api/v1/";',
    'const API_DOMAIN = "/api/v1/";'))
edit(ROOT / "ShoeShopFE/src/pages/Login/index.jsx", lambda s: replace_required(
    s, 'window.location.href="http://localhost:8080/oauth2/authorization/google";',
    'window.alert("Google login is disabled in this lab.");'))
for name in ("UserCreate.jsx", "UserUpdate.jsx"):
    edit(ROOT / "ShoeShopFE/src/pages/User" / name, lambda s: replace_required(
        s, '"https://api.cloudinary.com/v1_1/dkuckfe1m/image/upload"',
        '"/api/v1/lab-disabled/upload"'))

def cookies(s):
    marker = '    @Value("${app.cookies.secure:true}")\n    private boolean cookieSecure;\n'
    if marker not in s:
        s = replace_required(s, 'public class AuthController {',
                             'public class AuthController {\n' + marker)
    return s.replace('.secure(true)', '.secure(cookieSecure)')
edit(JAVA / "controller/AuthController.java", cookies)

def bootstrap(s):
    marker = ('    @org.springframework.beans.factory.annotation.Value'
              '("${BOOTSTRAP_ADMIN_PASSWORD}")\n'
              '    private String bootstrapAdminPassword;\n')
    if marker not in s:
        s = replace_required(s, 'public class DatabaseInitializer implements CommandLineRunner {',
                             'public class DatabaseInitializer implements CommandLineRunner {\n' + marker)
    target = 'adminUser.setPassword(this.passwordEncoder.encode(bootstrapAdminPassword));'
    if target not in s:
        s, count = re.subn(
            r'adminUser\.setPassword\(this\.passwordEncoder\.encode\("[^"\n]*"\)\);',
            target, s)
        if count != 1:
            raise RuntimeError("Bootstrap password expression was not found exactly once")
    return s
edit(JAVA / "common/init/DatabaseInitializer.java", bootstrap)
edit(JAVA / "config/SecurityConfiguration.java", lambda s: replace_required(
    s, '@Configuration\n@EnableMethodSecurity',
    '@Configuration\n@org.springframework.context.annotation.Profile("!lab")\n@EnableMethodSecurity'))
edit(JAVA / "config/PermissionInterceptorConfiguration.java", lambda s: replace_required(
    s, 'String[] whiteList = {', 'String[] whiteList = {\n                "/actuator/**",'))

def metrics(s):
    dependency = ('\n        <dependency>\n'
                  '            <groupId>io.micrometer</groupId>\n'
                  '            <artifactId>micrometer-registry-prometheus</artifactId>\n'
                  '        </dependency>\n')
    if '<artifactId>micrometer-registry-prometheus</artifactId>' in s:
        return s
    return replace_required(s, '\t</dependencies>', dependency + '\t</dependencies>')
edit(ROOT / "ShoeShopBE/pom.xml", metrics)

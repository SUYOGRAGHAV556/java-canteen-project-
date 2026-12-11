package com.smartcanteen.controller;

import com.smartcanteen.dto.AuthRequest;
import com.smartcanteen.dto.AuthResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;
import java.util.LinkedHashSet;
import java.util.Set;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    @Value("${canteen.auth.admin.password:owner123}")
    private String adminPassword;

    @Value("${canteen.auth.kitchen.password:kitchen123}")
    private String kitchenPassword;

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@Valid @RequestBody AuthRequest request,
                                              HttpServletRequest servletRequest,
                                              HttpSession session) {
        String role = request.getRole().trim().toUpperCase();
        String password = request.getPassword().trim();

        if ("ADMIN".equals(role) || "OWNER".equals(role)) {
            if (adminPassword.equals(password)) {
                String token = "AUTH-ADMIN-" + UUID.randomUUID();
                servletRequest.changeSessionId();
                rememberRole(session, "ADMIN");
                session.setAttribute("portalToken", token);
                return ResponseEntity.ok(AuthResponse.success(
                        "ADMIN",
                        "owner@canteen.edu",
                        "Canteen Owner",
                        token
                ));
            } else {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(AuthResponse.failure("Invalid Owner / Admin password. Access denied."));
            }
        } else if ("KITCHEN".equals(role) || "STAFF".equals(role) || "KDS".equals(role)) {
            if (kitchenPassword.equals(password)) {
                String token = "AUTH-KITCHEN-" + UUID.randomUUID();
                servletRequest.changeSessionId();
                rememberRole(session, "KITCHEN");
                session.setAttribute("portalToken", token);
                return ResponseEntity.ok(AuthResponse.success(
                        "KITCHEN",
                        "kitchen@canteen.edu",
                        "Kitchen Staff",
                        token
                ));
            } else {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(AuthResponse.failure("Invalid Kitchen Staff PIN / password. Access denied."));
            }
        }

        return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(AuthResponse.failure("Unknown role requested: " + role));
    }

    @GetMapping("/verify")
    public ResponseEntity<AuthResponse> verifyToken(@RequestParam String role, HttpSession session) {
        String normalizedRole = role.trim().toUpperCase();
        String token = (String) session.getAttribute("portalToken");
        if (token != null && hasRole(session, "ADMIN")
                && ("ADMIN".equals(normalizedRole) || "OWNER".equals(normalizedRole))) {
            return ResponseEntity.ok(AuthResponse.success("ADMIN", "owner@canteen.edu", "Canteen Owner", token));
        } else if (token != null && hasRole(session, "KITCHEN")
                && ("KITCHEN".equals(normalizedRole) || "STAFF".equals(normalizedRole))) {
            return ResponseEntity.ok(AuthResponse.success("KITCHEN", "kitchen@canteen.edu", "Kitchen Staff", token));
        }

        return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(AuthResponse.failure("Invalid or expired session"));
    }

    private void rememberRole(HttpSession session, String role) {
        Set<String> roles = new LinkedHashSet<>();
        Object existingRoles = session.getAttribute("portalRoles");
        if (existingRoles instanceof Iterable<?> iterable) {
            for (Object existingRole : iterable) {
                if (existingRole instanceof String value) {
                    roles.add(value);
                }
            }
        }
        Object existingRole = session.getAttribute("portalRole");
        if (existingRole instanceof String value) {
            roles.add(value);
        }
        roles.add(role);
        session.setAttribute("portalRoles", roles);
        session.setAttribute("portalRole", role);
    }

    private boolean hasRole(HttpSession session, String role) {
        Object roles = session.getAttribute("portalRoles");
        if (roles instanceof Iterable<?> iterable) {
            for (Object sessionRole : iterable) {
                if (role.equals(sessionRole)) {
                    return true;
                }
            }
        }
        return role.equals(session.getAttribute("portalRole"));
    }

    @PostMapping("/logout")
    public ResponseEntity<AuthResponse> logout(@RequestParam(required = false) String role, HttpSession session) {
        if (role == null || role.isBlank()) {
            session.invalidate();
            return ResponseEntity.ok(AuthResponse.failure("Logged out"));
        }

        String normalizedRole = switch (role.trim().toUpperCase()) {
            case "ADMIN", "OWNER" -> "ADMIN";
            case "KITCHEN", "STAFF", "KDS" -> "KITCHEN";
            default -> null;
        };
        if (normalizedRole == null) {
            return ResponseEntity.badRequest().body(AuthResponse.failure("Unknown role requested: " + role));
        }

        Set<String> roles = new LinkedHashSet<>();
        Object existingRoles = session.getAttribute("portalRoles");
        if (existingRoles instanceof Iterable<?> iterable) {
            for (Object existingRole : iterable) {
                if (existingRole instanceof String value) {
                    roles.add(value);
                }
            }
        }
        Object existingRole = session.getAttribute("portalRole");
        if (existingRole instanceof String value) {
            roles.add(value);
        }
        roles.remove(normalizedRole);

        if (roles.isEmpty()) {
            session.invalidate();
        } else {
            session.setAttribute("portalRoles", roles);
            session.setAttribute("portalRole", roles.iterator().next());
        }
        return ResponseEntity.ok(AuthResponse.failure("Logged out"));
    }
}

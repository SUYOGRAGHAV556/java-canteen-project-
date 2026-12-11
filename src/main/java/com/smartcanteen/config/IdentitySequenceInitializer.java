package com.smartcanteen.config;

import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

@Component
public class IdentitySequenceInitializer implements ApplicationRunner {

    private static final List<String> IDENTITY_TABLES = List.of(
            "users",
            "wallet",
            "menu_items",
            "orders",
            "order_items",
            "inventory",
            "menu_item_ingredients",
            "notification_logs"
    );

    private final DataSource dataSource;
    private final JdbcTemplate jdbcTemplate;

    public IdentitySequenceInitializer(DataSource dataSource, JdbcTemplate jdbcTemplate) {
        this.dataSource = dataSource;
        this.jdbcTemplate = jdbcTemplate;
    }

    @Override
    public void run(ApplicationArguments args) throws SQLException {
        try (Connection connection = dataSource.getConnection()) {
            if (!"H2".equalsIgnoreCase(connection.getMetaData().getDatabaseProductName())) {
                return;
            }
        }

        for (String table : IDENTITY_TABLES) {
            Long maxId = jdbcTemplate.queryForObject(
                    "SELECT COALESCE(MAX(id), 0) FROM " + table,
                    Long.class
            );
            jdbcTemplate.execute("ALTER TABLE " + table + " ALTER COLUMN id RESTART WITH " + (maxId + 1));
        }
    }
}

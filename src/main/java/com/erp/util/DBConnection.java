package com.erp.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.io.InputStream;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Properties;

public class DBConnection {

    private static final Properties properties = loadProperties();

    private static Properties loadProperties() {
        Properties props = new Properties();

        String configPath = System.getProperty(
            "erp.config",
            "config/db.properties"
        );

        try (InputStream input =
                 Files.newInputStream(Path.of(configPath))) {

            props.load(input);

        } catch (IOException e) {
            throw new IllegalStateException(
                "Cannot load database configuration: " + configPath,
                e
            );
        }

        String[] required = {
            "db.url",
            "db.username",
            "db.password"
        };

        for (String key : required) {
            if (props.getProperty(key) == null ||
                props.getProperty(key).isBlank()) {
                throw new IllegalStateException(
                    "Missing database setting: " + key
                );
            }
        }

        return props;
    }

    public static Connection getConnection()
            throws SQLException {

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC Driver not found!", e);
        }

        return DriverManager.getConnection(
            properties.getProperty("db.url"),
            properties.getProperty("db.username"),
            properties.getProperty("db.password")
        );
    }
}
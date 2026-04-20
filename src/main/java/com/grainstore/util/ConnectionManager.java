package com.grainstore.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public final class ConnectionManager {
    static {
        try {
            Class.forName(DatabaseConfig.get("db.driver"));
        } catch (ClassNotFoundException e) {
            throw new IllegalStateException("No se pudo cargar el driver JDBC", e);
        }
    }

    private ConnectionManager() {}

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(
            DatabaseConfig.get("db.url"),
            DatabaseConfig.get("db.username"),
            DatabaseConfig.get("db.password")
        );
    }
}

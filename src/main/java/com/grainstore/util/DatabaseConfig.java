package com.grainstore.util;

import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

public final class DatabaseConfig {
    private static final Properties PROPS = load();

    private DatabaseConfig() {}

    private static Properties load() {
        Properties p = new Properties();
        try (InputStream is = DatabaseConfig.class.getClassLoader()
                .getResourceAsStream("application.properties")) {
            if (is == null) throw new IllegalStateException("No se encontró application.properties");
            p.load(is);
        } catch (IOException e) {
            throw new IllegalStateException("Error al cargar configuración de BD", e);
        }
        return p;
    }

    public static String get(String key) {
        return PROPS.getProperty(key);
    }
}

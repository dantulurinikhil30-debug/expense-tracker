package com.expensetracker.util;

import org.hibernate.SessionFactory;
import org.hibernate.cfg.Configuration;

/**
 * Singleton utility to initialize and manage Hibernate SessionFactory.
 * Supports overriding connection settings via DB_URL, DB_USER, and DB_PASSWORD environment variables.
 */
public class HibernateUtil {

    private static SessionFactory sessionFactory;

    static {
        try {
            // Load base configuration and entity mappings from hibernate.cfg.xml
            Configuration configuration = new Configuration().configure("hibernate.cfg.xml");

            // Explicitly ensure driver, MySQL/TiDB dialect, and automatic schema update
            configuration.setProperty("hibernate.connection.driver_class", "com.mysql.cj.jdbc.Driver");
            configuration.setProperty("hibernate.dialect", "org.hibernate.dialect.MySQLDialect");
            configuration.setProperty("hibernate.hbm2ddl.auto", "update");

            // Override JDBC settings with cloud environment variables if provided
            String dbUrl = System.getenv("DB_URL");
            if (dbUrl != null && !dbUrl.trim().isEmpty()) {
                configuration.setProperty("hibernate.connection.url", dbUrl.trim());
            }

            String dbUser = System.getenv("DB_USER");
            if (dbUser != null && !dbUser.trim().isEmpty()) {
                configuration.setProperty("hibernate.connection.username", dbUser.trim());
            }

            String dbPassword = System.getenv("DB_PASSWORD");
            if (dbPassword != null) {
                configuration.setProperty("hibernate.connection.password", dbPassword.trim());
            }

            sessionFactory = configuration.buildSessionFactory();
        } catch (Throwable ex) {
            System.err.println("Initial SessionFactory creation failed: " + ex);
            ex.printStackTrace();
            throw new ExceptionInInitializerError(ex);
        }
    }

    public static SessionFactory getSessionFactory() {
        return sessionFactory;
    }

    public static void shutdown() {
        if (sessionFactory != null && !sessionFactory.isClosed()) {
            sessionFactory.close();
        }
    }
}

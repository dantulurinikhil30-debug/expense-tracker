package com.expensetracker.util;

import org.hibernate.SessionFactory;
import org.hibernate.boot.Metadata;
import org.hibernate.boot.MetadataSources;
import org.hibernate.boot.registry.StandardServiceRegistry;
import org.hibernate.boot.registry.StandardServiceRegistryBuilder;

/**
 * Singleton utility to initialize and manage Hibernate SessionFactory.
 * Supports overriding connection settings via DB_URL, DB_USER, and DB_PASSWORD environment variables.
 */
public class HibernateUtil {

    private static StandardServiceRegistry registry;
    private static SessionFactory sessionFactory;

    static {
        try {
            // Load base configuration from hibernate.cfg.xml
            StandardServiceRegistryBuilder registryBuilder = new StandardServiceRegistryBuilder()
                    .configure("hibernate.cfg.xml");

            // Override with cloud environment variables if DB_URL is provided
            String dbUrl = System.getenv("DB_URL");
            if (dbUrl != null && !dbUrl.trim().isEmpty()) {
                registryBuilder.applySetting("hibernate.connection.url", dbUrl.trim());

                String dbUser = System.getenv("DB_USER");
                if (dbUser != null && !dbUser.trim().isEmpty()) {
                    registryBuilder.applySetting("hibernate.connection.username", dbUser.trim());
                }

                String dbPassword = System.getenv("DB_PASSWORD");
                if (dbPassword != null) {
                    registryBuilder.applySetting("hibernate.connection.password", dbPassword);
                }
            }

            registry = registryBuilder.build();

            MetadataSources sources = new MetadataSources(registry);
            Metadata metadata = sources.getMetadataBuilder().build();
            sessionFactory = metadata.getSessionFactoryBuilder().build();
        } catch (Throwable ex) {
            System.err.println("Initial SessionFactory creation failed: " + ex);
            if (registry != null) {
                StandardServiceRegistryBuilder.destroy(registry);
            }
            throw new ExceptionInInitializerError(ex);
        }
    }

    public static SessionFactory getSessionFactory() {
        return sessionFactory;
    }

    public static void shutdown() {
        if (registry != null) {
            StandardServiceRegistryBuilder.destroy(registry);
        }
    }
}

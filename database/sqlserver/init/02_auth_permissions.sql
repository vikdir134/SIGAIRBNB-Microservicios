-- Cuenta de desarrollo para el servicio. No requiere privilegios de administrador.
IF SUSER_ID('staype_auth_app') IS NULL
    CREATE LOGIN staype_auth_app WITH PASSWORD = '$(AUTH_DB_PASSWORD)', DEFAULT_DATABASE = staype_auth_db;
GO
IF USER_ID('staype_auth_app') IS NULL
    CREATE USER staype_auth_app FOR LOGIN staype_auth_app;
GO
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::auth TO staype_auth_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::core TO staype_auth_app;
GO

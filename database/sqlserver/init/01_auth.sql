-- Identidad local. El Job conecta directamente a staype_auth_db.
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF SCHEMA_ID('auth') IS NULL EXEC('CREATE SCHEMA auth');
IF SCHEMA_ID('core') IS NULL EXEC('CREATE SCHEMA core');
GO

IF OBJECT_ID('auth.Usuario','U') IS NULL
BEGIN
CREATE TABLE [core].[PerfilUsuario](
	[perfil_usuario_id] [int] IDENTITY(1,1) NOT NULL,
	[usuario_id] [int] NOT NULL,
	[nombres] [nvarchar](120) NOT NULL,
	[apellidos] [nvarchar](120) NOT NULL,
	[tipo_documento] [nvarchar](20) NULL,
	[numero_documento] [nvarchar](30) NULL,
	[telefono] [nvarchar](30) NULL,
	[fecha_nacimiento] [date] NULL,
	[sexo] [char](1) NULL,
	[foto_url] [nvarchar](500) NULL,
	[biografia] [nvarchar](500) NULL,
	[direccion] [nvarchar](255) NULL,
	[distrito] [nvarchar](100) NULL,
	[ciudad] [nvarchar](100) NULL,
	[pais] [nvarchar](100) NOT NULL,
	[recibe_notif_email] [bit] NOT NULL,
	[recibe_notif_push] [bit] NOT NULL,
	[recibe_notif_sms] [bit] NOT NULL,
	[ingreso_mensual_referencial] [decimal](12, 2) NULL,
	[tiene_aval_bancario] [bit] NOT NULL,
	[tiene_contrato_trabajo] [bit] NOT NULL,
	[tiene_garante] [bit] NOT NULL,
	[nombre_garante] [nvarchar](200) NULL,
	[contacto_garante] [nvarchar](100) NULL,
	[created_at] [datetime2](7) NOT NULL,
	[updated_at] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED
(
	[perfil_usuario_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_PerfilUsuario_Usuario] UNIQUE NONCLUSTERED
(
	[usuario_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE TABLE [auth].[Notificacion](
	[notificacion_id] [int] IDENTITY(1,1) NOT NULL,
	[empresa_id] [int] NOT NULL,
	[usuario_origen_id] [int] NULL,
	[usuario_destino_id] [int] NOT NULL,
	[tipo_notificacion] [varchar](80) NOT NULL,
	[titulo] [varchar](150) NOT NULL,
	[mensaje] [varchar](600) NOT NULL,
	[referencia_tipo] [varchar](80) NULL,
	[referencia_id] [int] NULL,
	[leida] [bit] NOT NULL,
	[fecha_creacion] [datetime2](7) NOT NULL,
	[fecha_lectura] [datetime2](7) NULL,
	[activo] [bit] NOT NULL,
 CONSTRAINT [PK_Notificacion] PRIMARY KEY CLUSTERED
(
	[notificacion_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE TABLE [auth].[Rol](
	[rol_id] [int] IDENTITY(1,1) NOT NULL,
	[nombre] [nvarchar](50) NOT NULL,
	[descripcion] [nvarchar](200) NULL,
	[activo] [bit] NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED
(
	[rol_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Rol_Nombre] UNIQUE NONCLUSTERED
(
	[nombre] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE TABLE [auth].[SesionUsuario](
	[sesion_usuario_id] [int] IDENTITY(1,1) NOT NULL,
	[usuario_id] [int] NOT NULL,
	[token] [nvarchar](500) NOT NULL,
	[user_agent] [nvarchar](500) NULL,
	[ip_address] [nvarchar](64) NULL,
	[fecha_inicio] [datetime2](7) NOT NULL,
	[fecha_expiracion] [datetime2](7) NOT NULL,
	[fecha_revocacion] [datetime2](7) NULL,
	[activa] [bit] NOT NULL,
PRIMARY KEY CLUSTERED
(
	[sesion_usuario_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_SesionUsuario_Token] UNIQUE NONCLUSTERED
(
	[token] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE TABLE [auth].[TokenRecuperacionPassword](
	[token_recuperacion_id] [int] IDENTITY(1,1) NOT NULL,
	[usuario_id] [int] NOT NULL,
	[token] [nvarchar](255) NOT NULL,
	[fecha_expiracion] [datetime2](7) NOT NULL,
	[usado] [bit] NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED
(
	[token_recuperacion_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_TokenRecuperacion_Token] UNIQUE NONCLUSTERED
(
	[token] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE TABLE [auth].[TokenVerificacionEmail](
	[token_verificacion_id] [int] IDENTITY(1,1) NOT NULL,
	[usuario_id] [int] NOT NULL,
	[token] [nvarchar](255) NOT NULL,
	[fecha_expiracion] [datetime2](7) NOT NULL,
	[usado] [bit] NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED
(
	[token_verificacion_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_TokenVerificacion_Token] UNIQUE NONCLUSTERED
(
	[token] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE TABLE [auth].[Usuario](
	[usuario_id] [int] IDENTITY(1,1) NOT NULL,
	[empresa_id] [int] NOT NULL,
	[correo] [nvarchar](255) NOT NULL,
	[password_hash] [nvarchar](255) NOT NULL,
	[estado] [nvarchar](20) NOT NULL,
	[email_verificado] [bit] NOT NULL,
	[ultimo_acceso] [datetime2](7) NULL,
	[acepta_terminos] [bit] NOT NULL,
	[activo] [bit] NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	[updated_at] [datetime2](7) NOT NULL,
	[deleted_at] [datetime2](7) NULL,
PRIMARY KEY CLUSTERED
(
	[usuario_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Usuario_Correo] UNIQUE NONCLUSTERED
(
	[correo] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE TABLE [auth].[UsuarioRol](
	[usuario_rol_id] [int] IDENTITY(1,1) NOT NULL,
	[usuario_id] [int] NOT NULL,
	[rol_id] [int] NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED
(
	[usuario_rol_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_UsuarioRol] UNIQUE NONCLUSTERED
(
	[usuario_id] ASC,
	[rol_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE TABLE [core].[Empresa](
	[empresa_id] [int] IDENTITY(1,1) NOT NULL,
	[razon_social] [nvarchar](200) NOT NULL,
	[nombre_comercial] [nvarchar](200) NULL,
	[ruc] [nvarchar](20) NULL,
	[correo_contacto] [nvarchar](255) NULL,
	[telefono_contacto] [nvarchar](30) NULL,
	[direccion_fiscal] [nvarchar](255) NULL,
	[ciudad] [nvarchar](100) NULL,
	[pais] [nvarchar](100) NOT NULL,
	[moneda_base] [char](3) NOT NULL,
	[activo] [bit] NOT NULL,
	[created_at] [datetime2](7) NOT NULL,
	[updated_at] [datetime2](7) NOT NULL,
	[deleted_at] [datetime2](7) NULL,
PRIMARY KEY CLUSTERED
(
	[empresa_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

CREATE TABLE [core].[EmpresaSecretario](
	[empresa_secretario_id] [int] IDENTITY(1,1) NOT NULL,
	[empresa_id] [int] NOT NULL,
	[secretario_usuario_id] [int] NOT NULL,
	[asignado_por_usuario_id] [int] NOT NULL,
	[activo] [bit] NOT NULL,
	[fecha_asignacion] [datetime2](7) NOT NULL,
	[fecha_revocacion] [datetime2](7) NULL,
	[updated_at] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED
(
	[empresa_secretario_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_EmpresaSecretario] UNIQUE NONCLUSTERED
(
	[empresa_id] ASC,
	[secretario_usuario_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [auth].[Notificacion] ADD  CONSTRAINT [DF_Notificacion_Leida]  DEFAULT ((0)) FOR [leida]

ALTER TABLE [auth].[Notificacion] ADD  CONSTRAINT [DF_Notificacion_FechaCreacion]  DEFAULT (sysutcdatetime()) FOR [fecha_creacion]

ALTER TABLE [auth].[Notificacion] ADD  CONSTRAINT [DF_Notificacion_Activo]  DEFAULT ((1)) FOR [activo]

ALTER TABLE [auth].[Rol] ADD  DEFAULT ((1)) FOR [activo]

ALTER TABLE [auth].[Rol] ADD  DEFAULT (sysdatetime()) FOR [created_at]

ALTER TABLE [auth].[SesionUsuario] ADD  DEFAULT (sysdatetime()) FOR [fecha_inicio]

ALTER TABLE [auth].[SesionUsuario] ADD  DEFAULT ((1)) FOR [activa]

ALTER TABLE [auth].[TokenRecuperacionPassword] ADD  DEFAULT ((0)) FOR [usado]

ALTER TABLE [auth].[TokenRecuperacionPassword] ADD  DEFAULT (sysdatetime()) FOR [created_at]

ALTER TABLE [auth].[TokenVerificacionEmail] ADD  DEFAULT ((0)) FOR [usado]

ALTER TABLE [auth].[TokenVerificacionEmail] ADD  DEFAULT (sysdatetime()) FOR [created_at]

ALTER TABLE [auth].[Usuario] ADD  DEFAULT ('PENDIENTE') FOR [estado]

ALTER TABLE [auth].[Usuario] ADD  DEFAULT ((0)) FOR [email_verificado]

ALTER TABLE [auth].[Usuario] ADD  DEFAULT ((0)) FOR [acepta_terminos]

ALTER TABLE [auth].[Usuario] ADD  DEFAULT ((1)) FOR [activo]

ALTER TABLE [auth].[Usuario] ADD  DEFAULT (sysdatetime()) FOR [created_at]

ALTER TABLE [auth].[Usuario] ADD  DEFAULT (sysdatetime()) FOR [updated_at]

ALTER TABLE [auth].[UsuarioRol] ADD  DEFAULT (sysdatetime()) FOR [created_at]

ALTER TABLE [core].[Empresa] ADD  DEFAULT ('Per?') FOR [pais]

ALTER TABLE [core].[Empresa] ADD  DEFAULT ('PEN') FOR [moneda_base]

ALTER TABLE [core].[Empresa] ADD  DEFAULT ((1)) FOR [activo]

ALTER TABLE [core].[Empresa] ADD  DEFAULT (sysdatetime()) FOR [created_at]

ALTER TABLE [core].[Empresa] ADD  DEFAULT (sysdatetime()) FOR [updated_at]

ALTER TABLE [core].[EmpresaSecretario] ADD  DEFAULT ((1)) FOR [activo]

ALTER TABLE [core].[EmpresaSecretario] ADD  DEFAULT (sysdatetime()) FOR [fecha_asignacion]

ALTER TABLE [core].[EmpresaSecretario] ADD  DEFAULT (sysdatetime()) FOR [updated_at]

ALTER TABLE [core].[PerfilUsuario] ADD  DEFAULT ('Per?') FOR [pais]

ALTER TABLE [core].[PerfilUsuario] ADD  DEFAULT ((1)) FOR [recibe_notif_email]

ALTER TABLE [core].[PerfilUsuario] ADD  DEFAULT ((1)) FOR [recibe_notif_push]

ALTER TABLE [core].[PerfilUsuario] ADD  DEFAULT ((0)) FOR [recibe_notif_sms]

ALTER TABLE [core].[PerfilUsuario] ADD  DEFAULT ((0)) FOR [tiene_aval_bancario]

ALTER TABLE [core].[PerfilUsuario] ADD  DEFAULT ((0)) FOR [tiene_contrato_trabajo]

ALTER TABLE [core].[PerfilUsuario] ADD  DEFAULT ((0)) FOR [tiene_garante]

ALTER TABLE [core].[PerfilUsuario] ADD  DEFAULT (sysdatetime()) FOR [created_at]

ALTER TABLE [core].[PerfilUsuario] ADD  DEFAULT (sysdatetime()) FOR [updated_at]

ALTER TABLE [auth].[SesionUsuario]  WITH CHECK ADD  CONSTRAINT [FK_SesionUsuario_Usuario] FOREIGN KEY([usuario_id])
REFERENCES [auth].[Usuario] ([usuario_id])

ALTER TABLE [auth].[SesionUsuario] CHECK CONSTRAINT [FK_SesionUsuario_Usuario]

ALTER TABLE [auth].[TokenRecuperacionPassword]  WITH CHECK ADD  CONSTRAINT [FK_TokenRecuperacion_Usuario] FOREIGN KEY([usuario_id])
REFERENCES [auth].[Usuario] ([usuario_id])

ALTER TABLE [auth].[TokenRecuperacionPassword] CHECK CONSTRAINT [FK_TokenRecuperacion_Usuario]

ALTER TABLE [auth].[TokenVerificacionEmail]  WITH CHECK ADD  CONSTRAINT [FK_TokenVerificacion_Usuario] FOREIGN KEY([usuario_id])
REFERENCES [auth].[Usuario] ([usuario_id])

ALTER TABLE [auth].[TokenVerificacionEmail] CHECK CONSTRAINT [FK_TokenVerificacion_Usuario]

ALTER TABLE [auth].[Usuario]  WITH CHECK ADD  CONSTRAINT [FK_Usuario_Empresa] FOREIGN KEY([empresa_id])
REFERENCES [core].[Empresa] ([empresa_id])

ALTER TABLE [auth].[Usuario] CHECK CONSTRAINT [FK_Usuario_Empresa]

ALTER TABLE [auth].[UsuarioRol]  WITH CHECK ADD  CONSTRAINT [FK_UsuarioRol_Rol] FOREIGN KEY([rol_id])
REFERENCES [auth].[Rol] ([rol_id])

ALTER TABLE [auth].[UsuarioRol] CHECK CONSTRAINT [FK_UsuarioRol_Rol]

ALTER TABLE [auth].[UsuarioRol]  WITH CHECK ADD  CONSTRAINT [FK_UsuarioRol_Usuario] FOREIGN KEY([usuario_id])
REFERENCES [auth].[Usuario] ([usuario_id])

ALTER TABLE [auth].[UsuarioRol] CHECK CONSTRAINT [FK_UsuarioRol_Usuario]

ALTER TABLE [core].[EmpresaSecretario]  WITH CHECK ADD  CONSTRAINT [FK_EmpresaSecretario_AsignadoPor] FOREIGN KEY([asignado_por_usuario_id])
REFERENCES [auth].[Usuario] ([usuario_id])

ALTER TABLE [core].[EmpresaSecretario] CHECK CONSTRAINT [FK_EmpresaSecretario_AsignadoPor]

ALTER TABLE [core].[EmpresaSecretario]  WITH CHECK ADD  CONSTRAINT [FK_EmpresaSecretario_Empresa] FOREIGN KEY([empresa_id])
REFERENCES [core].[Empresa] ([empresa_id])

ALTER TABLE [core].[EmpresaSecretario] CHECK CONSTRAINT [FK_EmpresaSecretario_Empresa]

ALTER TABLE [core].[EmpresaSecretario]  WITH CHECK ADD  CONSTRAINT [FK_EmpresaSecretario_Secretario] FOREIGN KEY([secretario_usuario_id])
REFERENCES [auth].[Usuario] ([usuario_id])

ALTER TABLE [core].[EmpresaSecretario] CHECK CONSTRAINT [FK_EmpresaSecretario_Secretario]

ALTER TABLE [core].[PerfilUsuario]  WITH CHECK ADD  CONSTRAINT [FK_PerfilUsuario_Usuario] FOREIGN KEY([usuario_id])
REFERENCES [auth].[Usuario] ([usuario_id])

ALTER TABLE [core].[PerfilUsuario] CHECK CONSTRAINT [FK_PerfilUsuario_Usuario]

ALTER TABLE [auth].[Usuario]  WITH CHECK ADD  CONSTRAINT [CK_Usuario_Estado] CHECK  (([estado]='INACTIVO' OR [estado]='BLOQUEADO' OR [estado]='ACTIVO' OR [estado]='PENDIENTE'))

ALTER TABLE [auth].[Usuario] CHECK CONSTRAINT [CK_Usuario_Estado]

ALTER TABLE [core].[EmpresaSecretario]  WITH CHECK ADD  CONSTRAINT [CK_EmpresaSecretario_NoAutoAsignacion] CHECK  (([secretario_usuario_id]<>[asignado_por_usuario_id]))

ALTER TABLE [core].[EmpresaSecretario] CHECK CONSTRAINT [CK_EmpresaSecretario_NoAutoAsignacion]

ALTER TABLE [core].[PerfilUsuario]  WITH CHECK ADD  CONSTRAINT [CK_PerfilUsuario_Sexo] CHECK  (([sexo] IS NULL OR ([sexo]='O' OR [sexo]='F' OR [sexo]='M')))

ALTER TABLE [core].[PerfilUsuario] CHECK CONSTRAINT [CK_PerfilUsuario_Sexo]
END;
GO

-- Semilla inicial solamente. No reasignar permisos a cuentas existentes.
IF NOT EXISTS (SELECT 1 FROM auth.Usuario)
   AND NOT EXISTS (SELECT 1 FROM core.Empresa)
   AND NOT EXISTS (SELECT 1 FROM auth.Rol)
BEGIN
    SET IDENTITY_INSERT core.Empresa ON;
    INSERT core.Empresa (empresa_id, razon_social, nombre_comercial, ruc)
    VALUES (1, 'Alojamientos Lima Demo', 'Lima Demo', '20999999001'),
           (2, 'Cliente Demo', 'Cliente Demo', '20999999002');
    SET IDENTITY_INSERT core.Empresa OFF;

    INSERT auth.Rol (nombre) VALUES ('ADMIN'), ('CLIENTE'), ('SECRETARIO');

    SET IDENTITY_INSERT auth.Usuario ON;
    INSERT auth.Usuario (usuario_id, empresa_id, correo, password_hash, estado, email_verificado, acepta_terminos, activo)
    VALUES
    (1, 1, 'admin@staype.test', '$2b$10$LCSr3DidXkEmuKBSXtIbFe..tvicUAA1LxNubLSuXpqBDfNLEPmr6', 'ACTIVO', 1, 1, 1),
    (2, 2, 'cliente@staype.test', '$2b$10$QB9.HvfY9hbjTm6HvZRFW.KrL9OPLLGvgfzXycGulW9zw/.wsKECy', 'ACTIVO', 1, 1, 1),
    (3, 1, 'secretario@staype.test', '$2b$10$aYKrBodsbVO./7b3CYyDQefuJx0UMLX000gQHmdM0nSVJf5Fn.VtK', 'ACTIVO', 1, 1, 1);
    SET IDENTITY_INSERT auth.Usuario OFF;

    INSERT auth.UsuarioRol (usuario_id, rol_id)
    SELECT u.id, r.rol_id FROM (VALUES (1,'ADMIN'),(2,'CLIENTE'),(3,'SECRETARIO')) u(id,rol)
    JOIN auth.Rol r ON r.nombre = u.rol;

    INSERT core.PerfilUsuario (usuario_id, nombres, apellidos, tipo_documento, numero_documento, telefono, ingreso_mensual_referencial, tiene_contrato_trabajo)
    VALUES (1, 'Ana', 'Rios', 'DNI', '99000001', '900000001', 8000, 1),
           (2, 'Luis', 'Vega', 'DNI', '99000002', '900000002', 5200, 1),
           (3, 'Mario', 'Luna', 'DNI', '99000003', '900000003', 3500, 1);

    INSERT core.EmpresaSecretario (empresa_id, secretario_usuario_id, asignado_por_usuario_id)
    VALUES (1, 3, 1);

    -- Los otros dominios conservan referencias historicas a IDs de la muestra.
    DBCC CHECKIDENT ('auth.Usuario', RESEED, 100) WITH NO_INFOMSGS;
    DBCC CHECKIDENT ('core.Empresa', RESEED, 100) WITH NO_INFOMSGS;
END;
COMMIT;
GO

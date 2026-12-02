BEGIN TRANSACTION;
GO

CREATE TABLE [RC_Auditoria] (
    [Id] bigint NOT NULL IDENTITY,
    [ActorUserId] nvarchar(450) NULL,
    [AfectadoUserId] nvarchar(450) NULL,
    [Accion] nvarchar(100) NOT NULL,
    [Resultado] nvarchar(50) NOT NULL,
    [CodigoDetalle] nvarchar(200) NULL,
    [JornadaId] bigint NULL,
    [ChecadaId] bigint NULL,
    [FechaUtc] datetime2 NOT NULL,
    CONSTRAINT [PK_RC_Auditoria] PRIMARY KEY ([Id])
);
GO

CREATE TABLE [RC_AutorizacionesModalidades] (
    [Id] bigint NOT NULL IDENTITY,
    [UserId] nvarchar(450) NOT NULL,
    [Modalidad] nvarchar(30) NOT NULL,
    [OficinaId] int NULL,
    [FechaInicio] datetime2 NOT NULL,
    [FechaFin] datetime2 NOT NULL,
    [Estado] nvarchar(30) NOT NULL,
    [Motivo] nvarchar(500) NULL,
    [AutorizadoPorUserId] nvarchar(450) NULL,
    [AutorizadoUtc] datetime2 NULL,
    [CreadoUtc] datetime2 NOT NULL,
    CONSTRAINT [PK_RC_AutorizacionesModalidades] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_RC_Autorizacion_Estado] CHECK ([Estado] IN ('Pendiente','Aprobada','Rechazada','Revocada')),
    CONSTRAINT [CK_RC_Autorizacion_Fechas] CHECK ([FechaFin] >= [FechaInicio]),
    CONSTRAINT [CK_RC_Autorizacion_Modalidad] CHECK ([Modalidad] IN ('Presencial','Remoto','Hibrido','Comision')),
    CONSTRAINT [FK_RC_AutorizacionesModalidades_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_RC_AutorizacionesModalidades_Oficinas_OficinaId] FOREIGN KEY ([OficinaId]) REFERENCES [Oficinas] ([Id]) ON DELETE NO ACTION
);
GO

CREATE TABLE [RC_Jornadas] (
    [Id] bigint NOT NULL IDENTITY,
    [UserId] nvarchar(450) NOT NULL,
    [EmpleadoId] int NOT NULL,
    [Estado] nvarchar(30) NOT NULL,
    [Modalidad] nvarchar(30) NOT NULL,
    [InicioUtc] datetime2 NOT NULL,
    [FinUtc] datetime2 NULL,
    [MinutosObjetivo] int NOT NULL,
    [MinutosEfectivos] int NULL,
    [RequiereRevision] bit NOT NULL,
    [MotivoRevision] nvarchar(500) NULL,
    [CreadoUtc] datetime2 NOT NULL,
    [ActualizadoUtc] datetime2 NULL,
    CONSTRAINT [PK_RC_Jornadas] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_RC_Jornada_Estado] CHECK ([Estado] IN ('Abierta','Cerrada','EnRevision','Anulada')),
    CONSTRAINT [CK_RC_Jornada_Fechas] CHECK ([FinUtc] IS NULL OR [FinUtc] >= [InicioUtc]),
    CONSTRAINT [CK_RC_Jornada_Objetivo] CHECK ([MinutosObjetivo] BETWEEN 1 AND 1440),
    CONSTRAINT [FK_RC_Jornadas_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_RC_Jornadas_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]) ON DELETE NO ACTION
);
GO

CREATE TABLE [RC_OficinasGeocercas] (
    [Id] int NOT NULL IDENTITY,
    [OficinaId] int NOT NULL,
    [Latitud] decimal(9,6) NOT NULL,
    [Longitud] decimal(9,6) NOT NULL,
    [RadioMetros] int NOT NULL,
    [PrecisionMaximaMetros] int NOT NULL,
    [Activa] bit NOT NULL,
    [CreadoUtc] datetime2 NOT NULL,
    [ActualizadoUtc] datetime2 NULL,
    [ActualizadoPorUserId] nvarchar(max) NULL,
    CONSTRAINT [PK_RC_OficinasGeocercas] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_RC_Geocerca_Latitud] CHECK ([Latitud] BETWEEN -90 AND 90),
    CONSTRAINT [CK_RC_Geocerca_Longitud] CHECK ([Longitud] BETWEEN -180 AND 180),
    CONSTRAINT [CK_RC_Geocerca_Precision] CHECK ([PrecisionMaximaMetros] BETWEEN 5 AND 500),
    CONSTRAINT [CK_RC_Geocerca_Radio] CHECK ([RadioMetros] BETWEEN 10 AND 1000),
    CONSTRAINT [FK_RC_OficinasGeocercas_Oficinas_OficinaId] FOREIGN KEY ([OficinaId]) REFERENCES [Oficinas] ([Id]) ON DELETE NO ACTION
);
GO

CREATE TABLE [RC_Checadas] (
    [Id] bigint NOT NULL IDENTITY,
    [JornadaId] bigint NOT NULL,
    [UserId] nvarchar(450) NOT NULL,
    [TipoMovimiento] nvarchar(30) NOT NULL,
    [Origen] nvarchar(30) NOT NULL,
    [FechaHoraUtc] datetime2 NOT NULL,
    [Latitud] decimal(9,6) NULL,
    [Longitud] decimal(9,6) NULL,
    [PrecisionMetros] decimal(9,2) NULL,
    [OficinaId] int NULL,
    [DistanciaOficinaMetros] decimal(12,2) NULL,
    [ResultadoUbicacion] nvarchar(30) NOT NULL,
    [EstadoValidacion] nvarchar(30) NOT NULL,
    [IdempotencyKey] uniqueidentifier NOT NULL,
    [ObservacionCodigo] nvarchar(100) NULL,
    [CreadoUtc] datetime2 NOT NULL,
    CONSTRAINT [PK_RC_Checadas] PRIMARY KEY ([Id]),
    CONSTRAINT [CK_RC_Checada_Origen] CHECK ([Origen] IN ('INTRANET_WEB','INTRANET_PWA','AJUSTE_TH')),
    CONSTRAINT [CK_RC_Checada_Tipo] CHECK ([TipoMovimiento] IN ('Entrada','SalidaComer','RegresoComer','Salida')),
    CONSTRAINT [FK_RC_Checadas_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_RC_Checadas_RC_Jornadas_JornadaId] FOREIGN KEY ([JornadaId]) REFERENCES [RC_Jornadas] ([Id]) ON DELETE NO ACTION
);
GO

CREATE TABLE [RC_Evidencias] (
    [Id] bigint NOT NULL IDENTITY,
    [ChecadaId] bigint NOT NULL,
    [RutaPrivada] nvarchar(500) NOT NULL,
    [HashSha256] nvarchar(64) NOT NULL,
    [TipoContenido] nvarchar(100) NOT NULL,
    [TamanoBytes] bigint NOT NULL,
    [CapturadaUtc] datetime2 NOT NULL,
    [CreadoUtc] datetime2 NOT NULL,
    [EliminarDespuesUtc] datetime2 NULL,
    CONSTRAINT [PK_RC_Evidencias] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_RC_Evidencias_RC_Checadas_ChecadaId] FOREIGN KEY ([ChecadaId]) REFERENCES [RC_Checadas] ([Id]) ON DELETE NO ACTION
);
GO

CREATE INDEX [IX_RC_Auditoria_AfectadoUserId_FechaUtc] ON [RC_Auditoria] ([AfectadoUserId], [FechaUtc]);
GO

CREATE INDEX [IX_RC_Auditoria_FechaUtc] ON [RC_Auditoria] ([FechaUtc]);
GO

CREATE INDEX [IX_RC_AutorizacionesModalidades_OficinaId] ON [RC_AutorizacionesModalidades] ([OficinaId]);
GO

CREATE INDEX [IX_RC_AutorizacionesModalidades_UserId_FechaInicio_FechaFin] ON [RC_AutorizacionesModalidades] ([UserId], [FechaInicio], [FechaFin]);
GO

CREATE UNIQUE INDEX [IX_RC_Checadas_IdempotencyKey] ON [RC_Checadas] ([IdempotencyKey]);
GO

CREATE INDEX [IX_RC_Checadas_JornadaId_FechaHoraUtc] ON [RC_Checadas] ([JornadaId], [FechaHoraUtc]);
GO

CREATE INDEX [IX_RC_Checadas_UserId_FechaHoraUtc] ON [RC_Checadas] ([UserId], [FechaHoraUtc]);
GO

CREATE UNIQUE INDEX [IX_RC_Evidencias_ChecadaId] ON [RC_Evidencias] ([ChecadaId]);
GO

CREATE INDEX [IX_RC_Jornadas_EmpleadoId_InicioUtc] ON [RC_Jornadas] ([EmpleadoId], [InicioUtc]);
GO

CREATE UNIQUE INDEX [IX_RC_Jornadas_UserId] ON [RC_Jornadas] ([UserId]) WHERE [Estado] = 'Abierta';
GO

CREATE UNIQUE INDEX [IX_RC_OficinasGeocercas_OficinaId] ON [RC_OficinasGeocercas] ([OficinaId]);
GO

INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
VALUES (N'20261123033927_AddRelojChecadorDigital', N'8.0.7');
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

ALTER TABLE [RC_AutorizacionesModalidades] ADD [AusenciaId] int NULL;
GO

CREATE UNIQUE INDEX [UX_RC_AutorizacionesModalidades_AusenciaId] ON [RC_AutorizacionesModalidades] ([AusenciaId]) WHERE [AusenciaId] IS NOT NULL;
GO

INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
VALUES (N'20261123233210_VincularAusenciasConRelojChecador', N'8.0.7');
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

CREATE TABLE [ADQ_RolesAreas] (
    [Id] int NOT NULL IDENTITY,
    [RolId] nvarchar(450) NOT NULL,
    [AreaId] int NOT NULL,
    [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
    [FechaCreacion] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    [FechaModificacion] datetime2 NULL,
    [UsuarioModificacionId] nvarchar(450) NULL,
    [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
    CONSTRAINT [PK_ADQ_RolesAreas] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_ADQ_RolesAreas_Areas_AreaId] FOREIGN KEY ([AreaId]) REFERENCES [Areas] ([Id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_ADQ_RolesAreas_AspNetRoles_RolId] FOREIGN KEY ([RolId]) REFERENCES [AspNetRoles] ([Id]) ON DELETE NO ACTION
);
GO

CREATE INDEX [IX_ADQ_RolesAreas_Alcance] ON [ADQ_RolesAreas] ([AreaId], [Activo], [Eliminado]);
GO

CREATE UNIQUE INDEX [UX_ADQ_RolesAreas_Rol_Area] ON [ADQ_RolesAreas] ([RolId], [AreaId]);
GO

INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
VALUES (N'20261126205416_HU6_AdquisicionesRolesAreas', N'8.0.7');
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

ALTER TABLE [ADQ_ConfiguracionAprobacionPresupuestal] ADD [AreaId] int NULL;
GO

CREATE UNIQUE INDEX [UX_ADQ_Configuracion_Area_Orden] ON [ADQ_ConfiguracionAprobacionPresupuestal] ([AreaId], [Orden]) WHERE [AreaId] IS NOT NULL AND [Eliminado] = 0;
GO

ALTER TABLE [ADQ_ConfiguracionAprobacionPresupuestal] ADD CONSTRAINT [FK_ADQ_ConfiguracionAprobacionPresupuestal_Areas_AreaId] FOREIGN KEY ([AreaId]) REFERENCES [Areas] ([Id]) ON DELETE NO ACTION;
GO

INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
VALUES (N'20261126222419_HU6_AdquisicionesAprobadoresPorArea', N'8.0.7');
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

ALTER TABLE [ADQ_PermisosUsuarios] ADD [PuedeAutoAutorizarSolicitud] bit NOT NULL DEFAULT CAST(0 AS bit);
GO

INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
VALUES (N'20261127005520_HU6_AdquisicionesAutoautorizacion', N'8.0.7');
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

CREATE TABLE [TH_DetallesSolicitudes] (
    [Id] bigint NOT NULL IDENTITY,
    [SolicitudId] bigint NOT NULL,
    [Proposito] nvarchar(300) NULL,
    [Mes] int NULL,
    [Anio] int NULL,
    [TipoConsulta] nvarchar(60) NULL,
    [Observaciones] nvarchar(1000) NULL,
    [MontoSolicitado] decimal(18,2) NULL,
    [Motivo] nvarchar(500) NULL,
    [TipoGestion] nvarchar(100) NULL,
    [Descripcion] nvarchar(1000) NULL,
    [FechaRegistroUtc] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT [PK_TH_DetallesSolicitudes] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_TH_DetallesSolicitudes_TH_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [TH_Solicitudes] ([Id]) ON DELETE NO ACTION
);
GO

CREATE UNIQUE INDEX [UX_TH_DetallesSolicitudes_SolicitudId] ON [TH_DetallesSolicitudes] ([SolicitudId]);
GO

INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
VALUES (N'20261202192359_AddDetallesSolicitudesTH', N'8.0.7');
GO

COMMIT;
GO


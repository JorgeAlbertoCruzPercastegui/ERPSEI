IF OBJECT_ID(N'[__EFMigrationsHistory]') IS NULL
BEGIN
    CREATE TABLE [__EFMigrationsHistory] (
        [MigrationId] nvarchar(150) NOT NULL,
        [ProductVersion] nvarchar(32) NOT NULL,
        CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY ([MigrationId])
    );
END;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    CREATE TABLE [AspNetRoles] (
        [Id] nvarchar(450) NOT NULL,
        [Name] nvarchar(256) NULL,
        [NormalizedName] nvarchar(256) NULL,
        [ConcurrencyStamp] nvarchar(max) NULL,
        CONSTRAINT [PK_AspNetRoles] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    CREATE TABLE [AspNetUsers] (
        [Id] nvarchar(450) NOT NULL,
        [UserName] nvarchar(256) NULL,
        [NormalizedUserName] nvarchar(256) NULL,
        [Email] nvarchar(256) NULL,
        [NormalizedEmail] nvarchar(256) NULL,
        [EmailConfirmed] bit NOT NULL,
        [PasswordHash] nvarchar(max) NULL,
        [SecurityStamp] nvarchar(max) NULL,
        [ConcurrencyStamp] nvarchar(max) NULL,
        [PhoneNumber] nvarchar(max) NULL,
        [PhoneNumberConfirmed] bit NOT NULL,
        [TwoFactorEnabled] bit NOT NULL,
        [LockoutEnd] datetimeoffset NULL,
        [LockoutEnabled] bit NOT NULL,
        [AccessFailedCount] int NOT NULL,
        CONSTRAINT [PK_AspNetUsers] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    CREATE TABLE [AspNetRoleClaims] (
        [Id] int NOT NULL IDENTITY,
        [RoleId] nvarchar(450) NOT NULL,
        [ClaimType] nvarchar(max) NULL,
        [ClaimValue] nvarchar(max) NULL,
        CONSTRAINT [PK_AspNetRoleClaims] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AspNetRoleClaims_AspNetRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [AspNetRoles] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    CREATE TABLE [AspNetUserClaims] (
        [Id] int NOT NULL IDENTITY,
        [UserId] nvarchar(450) NOT NULL,
        [ClaimType] nvarchar(max) NULL,
        [ClaimValue] nvarchar(max) NULL,
        CONSTRAINT [PK_AspNetUserClaims] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AspNetUserClaims_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    CREATE TABLE [AspNetUserLogins] (
        [LoginProvider] nvarchar(128) NOT NULL,
        [ProviderKey] nvarchar(128) NOT NULL,
        [ProviderDisplayName] nvarchar(max) NULL,
        [UserId] nvarchar(450) NOT NULL,
        CONSTRAINT [PK_AspNetUserLogins] PRIMARY KEY ([LoginProvider], [ProviderKey]),
        CONSTRAINT [FK_AspNetUserLogins_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    CREATE TABLE [AspNetUserRoles] (
        [UserId] nvarchar(450) NOT NULL,
        [RoleId] nvarchar(450) NOT NULL,
        CONSTRAINT [PK_AspNetUserRoles] PRIMARY KEY ([UserId], [RoleId]),
        CONSTRAINT [FK_AspNetUserRoles_AspNetRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [AspNetRoles] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_AspNetUserRoles_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    CREATE TABLE [AspNetUserTokens] (
        [UserId] nvarchar(450) NOT NULL,
        [LoginProvider] nvarchar(128) NOT NULL,
        [Name] nvarchar(128) NOT NULL,
        [Value] nvarchar(max) NULL,
        CONSTRAINT [PK_AspNetUserTokens] PRIMARY KEY ([UserId], [LoginProvider], [Name]),
        CONSTRAINT [FK_AspNetUserTokens_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    CREATE INDEX [IX_AspNetRoleClaims_RoleId] ON [AspNetRoleClaims] ([RoleId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [RoleNameIndex] ON [AspNetRoles] ([NormalizedName]) WHERE [NormalizedName] IS NOT NULL');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    CREATE INDEX [IX_AspNetUserClaims_UserId] ON [AspNetUserClaims] ([UserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    CREATE INDEX [IX_AspNetUserLogins_UserId] ON [AspNetUserLogins] ([UserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    CREATE INDEX [IX_AspNetUserRoles_RoleId] ON [AspNetUserRoles] ([RoleId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    CREATE INDEX [EmailIndex] ON [AspNetUsers] ([NormalizedEmail]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [UserNameIndex] ON [AspNetUsers] ([NormalizedUserName]) WHERE [NormalizedUserName] IS NOT NULL');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'00000000000000_CreateIdentitySchema'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'00000000000000_CreateIdentitySchema', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20230927221208_ExtendIdentityUser'
)
BEGIN
    ALTER TABLE [AspNetUsers] ADD [FathersLastName] nvarchar(max) NOT NULL DEFAULT N'';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20230927221208_ExtendIdentityUser'
)
BEGIN
    ALTER TABLE [AspNetUsers] ADD [FirstName] nvarchar(max) NOT NULL DEFAULT N'';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20230927221208_ExtendIdentityUser'
)
BEGIN
    ALTER TABLE [AspNetUsers] ADD [MothersLastName] nvarchar(max) NOT NULL DEFAULT N'';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20230927221208_ExtendIdentityUser'
)
BEGIN
    ALTER TABLE [AspNetUsers] ADD [ProfilePicture] varbinary(max) NOT NULL DEFAULT 0x;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20230927221208_ExtendIdentityUser'
)
BEGIN
    ALTER TABLE [AspNetUsers] ADD [SecondName] nvarchar(max) NOT NULL DEFAULT N'';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20230927221208_ExtendIdentityUser'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20230927221208_ExtendIdentityUser', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20230928224524_UserPropertyIsBanned'
)
BEGIN
    ALTER TABLE [AspNetUsers] ADD [IsBanned] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20230928224524_UserPropertyIsBanned'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20230928224524_UserPropertyIsBanned', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002194233_userfiles'
)
BEGIN
    CREATE TABLE [UserFile] (
        [Id] nvarchar(450) NOT NULL,
        [UserId] nvarchar(450) NOT NULL,
        [Name] nvarchar(max) NOT NULL,
        [Extension] nvarchar(max) NOT NULL,
        [Document] varbinary(max) NOT NULL,
        CONSTRAINT [PK_UserFile] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_UserFile_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002194233_userfiles'
)
BEGIN
    CREATE INDEX [IX_UserFile_UserId] ON [UserFile] ([UserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002194233_userfiles'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20231002194233_userfiles', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002235605_filetypes'
)
BEGIN
    ALTER TABLE [UserFile] DROP CONSTRAINT [FK_UserFile_AspNetUsers_UserId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002235605_filetypes'
)
BEGIN
    ALTER TABLE [UserFile] DROP CONSTRAINT [PK_UserFile];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002235605_filetypes'
)
BEGIN
    DROP INDEX [IX_UserFile_UserId] ON [UserFile];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002235605_filetypes'
)
BEGIN
    EXEC sp_rename N'[UserFile]', N'UserFiles';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002235605_filetypes'
)
BEGIN
    EXEC sp_rename N'[UserFiles].[Document]', N'File', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002235605_filetypes'
)
BEGIN
    DECLARE @var0 sysname;
    SELECT @var0 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[UserFiles]') AND [c].[name] = N'UserId');
    IF @var0 IS NOT NULL EXEC(N'ALTER TABLE [UserFiles] DROP CONSTRAINT [' + @var0 + '];');
    ALTER TABLE [UserFiles] ALTER COLUMN [UserId] nvarchar(max) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002235605_filetypes'
)
BEGIN
    ALTER TABLE [UserFiles] ADD [FileTypeId] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002235605_filetypes'
)
BEGIN
    ALTER TABLE [UserFiles] ADD CONSTRAINT [PK_UserFiles] PRIMARY KEY ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002235605_filetypes'
)
BEGIN
    CREATE TABLE [FileType] (
        [Id] int NOT NULL IDENTITY,
        [Description] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_FileType] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002235605_filetypes'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[FileType]'))
        SET IDENTITY_INSERT [FileType] ON;
    EXEC(N'INSERT INTO [FileType] ([Id], [Description])
    VALUES (1, N''Acta de nacimiento''),
    (2, N''CURP''),
    (3, N''CLABE''),
    (4, N''Comprobante de domicilio''),
    (5, N''Contactos de emergencia''),
    (6, N''CSF''),
    (7, N''INE''),
    (8, N''RFC''),
    (9, N''Comprobante de estudios''),
    (10, N''NSS'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[FileType]'))
        SET IDENTITY_INSERT [FileType] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231002235605_filetypes'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20231002235605_filetypes', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    DROP TABLE [FileType];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    DROP TABLE [UserFiles];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    DECLARE @var1 sysname;
    SELECT @var1 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[AspNetUsers]') AND [c].[name] = N'FathersLastName');
    IF @var1 IS NOT NULL EXEC(N'ALTER TABLE [AspNetUsers] DROP CONSTRAINT [' + @var1 + '];');
    ALTER TABLE [AspNetUsers] DROP COLUMN [FathersLastName];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    DECLARE @var2 sysname;
    SELECT @var2 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[AspNetUsers]') AND [c].[name] = N'FirstName');
    IF @var2 IS NOT NULL EXEC(N'ALTER TABLE [AspNetUsers] DROP CONSTRAINT [' + @var2 + '];');
    ALTER TABLE [AspNetUsers] DROP COLUMN [FirstName];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    DECLARE @var3 sysname;
    SELECT @var3 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[AspNetUsers]') AND [c].[name] = N'MothersLastName');
    IF @var3 IS NOT NULL EXEC(N'ALTER TABLE [AspNetUsers] DROP CONSTRAINT [' + @var3 + '];');
    ALTER TABLE [AspNetUsers] DROP COLUMN [MothersLastName];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    DECLARE @var4 sysname;
    SELECT @var4 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[AspNetUsers]') AND [c].[name] = N'ProfilePicture');
    IF @var4 IS NOT NULL EXEC(N'ALTER TABLE [AspNetUsers] DROP CONSTRAINT [' + @var4 + '];');
    ALTER TABLE [AspNetUsers] DROP COLUMN [ProfilePicture];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    DECLARE @var5 sysname;
    SELECT @var5 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[AspNetUsers]') AND [c].[name] = N'SecondName');
    IF @var5 IS NOT NULL EXEC(N'ALTER TABLE [AspNetUsers] DROP CONSTRAINT [' + @var5 + '];');
    ALTER TABLE [AspNetUsers] DROP COLUMN [SecondName];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    ALTER TABLE [AspNetUsers] ADD [EmpleadoId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    ALTER TABLE [AspNetUsers] ADD [IsPreregisterAuthorized] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    ALTER TABLE [AspNetUsers] ADD [PasswordResetNeeded] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [Areas] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_Areas] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [Empresas] (
        [Id] int NOT NULL,
        [RazonSocial] nvarchar(max) NOT NULL,
        [Origen] nvarchar(max) NOT NULL,
        [Nivel] nvarchar(max) NOT NULL,
        [RFC] nvarchar(max) NOT NULL,
        [DomicilioFiscal] nvarchar(max) NOT NULL,
        [Administrador] nvarchar(max) NOT NULL,
        [Accionista] nvarchar(max) NOT NULL,
        [CorreoGeneral] nvarchar(max) NOT NULL,
        [CorreoBancos] nvarchar(max) NOT NULL,
        [CorreoFiscal] nvarchar(max) NOT NULL,
        [Telefono] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_Empresas] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [EstadosCiviles] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_EstadosCiviles] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [Generos] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_Generos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [Oficinas] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_Oficinas] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [Puestos] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_Puestos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [TipoArchivo] (
        [Id] int NOT NULL IDENTITY,
        [Description] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_TipoArchivo] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [TipoArchivoEmpresa] (
        [Id] int NOT NULL IDENTITY,
        [Description] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_TipoArchivoEmpresa] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [Subareas] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        [AreaId] int NULL,
        CONSTRAINT [PK_Subareas] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Subareas_Areas_AreaId] FOREIGN KEY ([AreaId]) REFERENCES [Areas] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [ArchivosEmpresa] (
        [Id] nvarchar(450) NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        [Extension] nvarchar(max) NOT NULL,
        [Archivo] varbinary(max) NOT NULL,
        [TipoArchivoId] int NULL,
        [EmpresaId] int NULL,
        CONSTRAINT [PK_ArchivosEmpresa] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ArchivosEmpresa_Empresas_EmpresaId] FOREIGN KEY ([EmpresaId]) REFERENCES [Empresas] ([Id]),
        CONSTRAINT [FK_ArchivosEmpresa_TipoArchivoEmpresa_TipoArchivoId] FOREIGN KEY ([TipoArchivoId]) REFERENCES [TipoArchivoEmpresa] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [Empleados] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        [NombrePreferido] nvarchar(max) NOT NULL,
        [ApellidoPaterno] nvarchar(max) NOT NULL,
        [ApellidoMaterno] nvarchar(max) NOT NULL,
        [NombreCompleto] nvarchar(max) NOT NULL,
        [FechaIngreso] datetime2 NOT NULL,
        [FechaNacimiento] datetime2 NOT NULL,
        [Direccion] nvarchar(max) NOT NULL,
        [Telefono] nvarchar(max) NOT NULL,
        [Email] nvarchar(max) NOT NULL,
        [CURP] nvarchar(max) NOT NULL,
        [RFC] nvarchar(max) NOT NULL,
        [NSS] nvarchar(max) NOT NULL,
        [GeneroId] int NULL,
        [SubareaId] int NULL,
        [OficinaId] int NULL,
        [PuestoId] int NULL,
        [AreaId] int NULL,
        [EstadoCivilId] int NULL,
        [UserId] int NULL,
        [JefeId] int NULL,
        CONSTRAINT [PK_Empleados] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Empleados_Areas_AreaId] FOREIGN KEY ([AreaId]) REFERENCES [Areas] ([Id]),
        CONSTRAINT [FK_Empleados_EstadosCiviles_EstadoCivilId] FOREIGN KEY ([EstadoCivilId]) REFERENCES [EstadosCiviles] ([Id]),
        CONSTRAINT [FK_Empleados_Generos_GeneroId] FOREIGN KEY ([GeneroId]) REFERENCES [Generos] ([Id]),
        CONSTRAINT [FK_Empleados_Oficinas_OficinaId] FOREIGN KEY ([OficinaId]) REFERENCES [Oficinas] ([Id]),
        CONSTRAINT [FK_Empleados_Puestos_PuestoId] FOREIGN KEY ([PuestoId]) REFERENCES [Puestos] ([Id]),
        CONSTRAINT [FK_Empleados_Subareas_SubareaId] FOREIGN KEY ([SubareaId]) REFERENCES [Subareas] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [ArchivosEmpleado] (
        [Id] nvarchar(450) NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        [Extension] nvarchar(max) NOT NULL,
        [Archivo] varbinary(max) NOT NULL,
        [TipoArchivoId] int NULL,
        [EmpleadoId] int NULL,
        CONSTRAINT [PK_ArchivosEmpleado] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ArchivosEmpleado_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]),
        CONSTRAINT [FK_ArchivosEmpleado_TipoArchivo_TipoArchivoId] FOREIGN KEY ([TipoArchivoId]) REFERENCES [TipoArchivo] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE TABLE [ContactosEmergencia] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        [Telefono] nvarchar(max) NOT NULL,
        [EmpleadoId] int NULL,
        CONSTRAINT [PK_ContactosEmergencia] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ContactosEmergencia_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[Areas]'))
        SET IDENTITY_INSERT [Areas] ON;
    EXEC(N'INSERT INTO [Areas] ([Id], [Nombre])
    VALUES (1, N''Administración''),
    (2, N''Auditoría''),
    (3, N''Bancos''),
    (4, N''Contabilidad''),
    (5, N''Dirección General''),
    (6, N''Expedientes''),
    (7, N''Family Office''),
    (8, N''Fiscal''),
    (9, N''Impuestos''),
    (10, N''Legal''),
    (11, N''Nóminas''),
    (12, N''Operaciones''),
    (13, N''Recursos Humanos''),
    (14, N''Tesorería''),
    (15, N''Socio'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[Areas]'))
        SET IDENTITY_INSERT [Areas] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[EstadosCiviles]'))
        SET IDENTITY_INSERT [EstadosCiviles] ON;
    EXEC(N'INSERT INTO [EstadosCiviles] ([Id], [Nombre])
    VALUES (1, N''Soltero''),
    (2, N''Casado'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[EstadosCiviles]'))
        SET IDENTITY_INSERT [EstadosCiviles] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[Generos]'))
        SET IDENTITY_INSERT [Generos] ON;
    EXEC(N'INSERT INTO [Generos] ([Id], [Nombre])
    VALUES (1, N''Masculino''),
    (2, N''Femenino'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[Generos]'))
        SET IDENTITY_INSERT [Generos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[Oficinas]'))
        SET IDENTITY_INSERT [Oficinas] ON;
    EXEC(N'INSERT INTO [Oficinas] ([Id], [Nombre])
    VALUES (1, N''Austria 1''),
    (2, N''Austria 6''),
    (3, N''Big Ben''),
    (4, N''Cancún''),
    (5, N''Capri''),
    (6, N''Centro Urbano''),
    (7, N''Cóndor''),
    (8, N''Izaguirre''),
    (9, N''Lago de Guadalupe''),
    (10, N''León''),
    (11, N''Lomas Verdes''),
    (12, N''Los Reyes La Paz''),
    (13, N''Pafnuncio''),
    (14, N''Pirules''),
    (15, N''Polanco''),
    (16, N''Santa Mónica''),
    (17, N''Torre Esmeralda'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[Oficinas]'))
        SET IDENTITY_INSERT [Oficinas] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[Puestos]'))
        SET IDENTITY_INSERT [Puestos] ON;
    EXEC(N'INSERT INTO [Puestos] ([Id], [Nombre])
    VALUES (1, N''Analista''),
    (2, N''Asistente''),
    (3, N''Auditor''),
    (4, N''Auxiliar''),
    (5, N''Chofer''),
    (6, N''Desarrollador''),
    (7, N''Director''),
    (8, N''Socio Director''),
    (9, N''Encargado''),
    (10, N''Gerente''),
    (11, N''Mantenimiento y Limpieza''),
    (12, N''Recepcionista''),
    (13, N''Recepcionista Coordinadora''),
    (14, N''Seguridad Privada''),
    (15, N''Socio''),
    (16, N''Subencargado''),
    (17, N''Subgerente''),
    (18, N''Supervisor''),
    (19, N''Técnico''),
    (20, N''Tesorero'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[Puestos]'))
        SET IDENTITY_INSERT [Puestos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivo]'))
        SET IDENTITY_INSERT [TipoArchivo] ON;
    EXEC(N'INSERT INTO [TipoArchivo] ([Id], [Description])
    VALUES (1, N''Imagen de perfil''),
    (2, N''Acta de nacimiento''),
    (3, N''CURP''),
    (4, N''CLABE''),
    (5, N''Comprobante de domicilio''),
    (6, N''CSF''),
    (7, N''INE''),
    (8, N''RFC''),
    (9, N''Comprobante de estudios''),
    (10, N''NSS''),
    (11, N''Otro'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivo]'))
        SET IDENTITY_INSERT [TipoArchivo] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivoEmpresa]'))
        SET IDENTITY_INSERT [TipoArchivoEmpresa] ON;
    EXEC(N'INSERT INTO [TipoArchivoEmpresa] ([Id], [Description])
    VALUES (2, N''CSF''),
    (3, N''RFC'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivoEmpresa]'))
        SET IDENTITY_INSERT [TipoArchivoEmpresa] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'AreaId', N'Nombre') AND [object_id] = OBJECT_ID(N'[Subareas]'))
        SET IDENTITY_INSERT [Subareas] ON;
    EXEC(N'INSERT INTO [Subareas] ([Id], [AreaId], [Nombre])
    VALUES (1, 1, N''Sistemas''),
    (2, 4, N''Interna''),
    (3, 4, N''Externa''),
    (4, 4, N''Impuestos''),
    (5, 5, N''Control Vehicular''),
    (6, 12, N''IMSS''),
    (7, 12, N''Internas''),
    (8, 12, N''Facturación''),
    (9, 12, N''Nóminas'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'AreaId', N'Nombre') AND [object_id] = OBJECT_ID(N'[Subareas]'))
        SET IDENTITY_INSERT [Subareas] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [IX_AspNetUsers_EmpleadoId] ON [AspNetUsers] ([EmpleadoId]) WHERE [EmpleadoId] IS NOT NULL');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE INDEX [IX_ArchivosEmpleado_EmpleadoId] ON [ArchivosEmpleado] ([EmpleadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE INDEX [IX_ArchivosEmpleado_TipoArchivoId] ON [ArchivosEmpleado] ([TipoArchivoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE INDEX [IX_ArchivosEmpresa_EmpresaId] ON [ArchivosEmpresa] ([EmpresaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE INDEX [IX_ArchivosEmpresa_TipoArchivoId] ON [ArchivosEmpresa] ([TipoArchivoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE INDEX [IX_ContactosEmergencia_EmpleadoId] ON [ContactosEmergencia] ([EmpleadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE INDEX [IX_Empleados_AreaId] ON [Empleados] ([AreaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE INDEX [IX_Empleados_EstadoCivilId] ON [Empleados] ([EstadoCivilId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE INDEX [IX_Empleados_GeneroId] ON [Empleados] ([GeneroId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE INDEX [IX_Empleados_OficinaId] ON [Empleados] ([OficinaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE INDEX [IX_Empleados_PuestoId] ON [Empleados] ([PuestoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE INDEX [IX_Empleados_SubareaId] ON [Empleados] ([SubareaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    CREATE INDEX [IX_Subareas_AreaId] ON [Subareas] ([AreaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    ALTER TABLE [AspNetUsers] ADD CONSTRAINT [FK_AspNetUsers_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231227205633_hotfix'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20231227205633_hotfix', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231228185826_nuevaColumnaEmpleado'
)
BEGIN
    ALTER TABLE [Empleados] ADD [Deshabilitado] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20231228185826_nuevaColumnaEmpleado'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20231228185826_nuevaColumnaEmpleado', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240103234419_userChanges'
)
BEGIN
    DROP INDEX [IX_AspNetUsers_EmpleadoId] ON [AspNetUsers];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240103234419_userChanges'
)
BEGIN
    DECLARE @var6 sysname;
    SELECT @var6 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Empleados]') AND [c].[name] = N'UserId');
    IF @var6 IS NOT NULL EXEC(N'ALTER TABLE [Empleados] DROP CONSTRAINT [' + @var6 + '];');
    ALTER TABLE [Empleados] ALTER COLUMN [UserId] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240103234419_userChanges'
)
BEGIN
    CREATE INDEX [IX_AspNetUsers_EmpleadoId] ON [AspNetUsers] ([EmpleadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240103234419_userChanges'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240103234419_userChanges', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    DECLARE @var7 sysname;
    SELECT @var7 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Empresas]') AND [c].[name] = N'Nivel');
    IF @var7 IS NOT NULL EXEC(N'ALTER TABLE [Empresas] DROP CONSTRAINT [' + @var7 + '];');
    ALTER TABLE [Empresas] DROP COLUMN [Nivel];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    DECLARE @var8 sysname;
    SELECT @var8 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Empresas]') AND [c].[name] = N'Origen');
    IF @var8 IS NOT NULL EXEC(N'ALTER TABLE [Empresas] DROP CONSTRAINT [' + @var8 + '];');
    ALTER TABLE [Empresas] DROP COLUMN [Origen];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    DECLARE @var9 sysname;
    SELECT @var9 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Empresas]') AND [c].[name] = N'Telefono');
    IF @var9 IS NOT NULL EXEC(N'ALTER TABLE [Empresas] DROP CONSTRAINT [' + @var9 + '];');
    ALTER TABLE [Empresas] ALTER COLUMN [Telefono] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    DECLARE @var10 sysname;
    SELECT @var10 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Empresas]') AND [c].[name] = N'CorreoGeneral');
    IF @var10 IS NOT NULL EXEC(N'ALTER TABLE [Empresas] DROP CONSTRAINT [' + @var10 + '];');
    ALTER TABLE [Empresas] ALTER COLUMN [CorreoGeneral] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    DECLARE @var11 sysname;
    SELECT @var11 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Empresas]') AND [c].[name] = N'CorreoFiscal');
    IF @var11 IS NOT NULL EXEC(N'ALTER TABLE [Empresas] DROP CONSTRAINT [' + @var11 + '];');
    ALTER TABLE [Empresas] ALTER COLUMN [CorreoFiscal] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    DECLARE @var12 sysname;
    SELECT @var12 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Empresas]') AND [c].[name] = N'CorreoBancos');
    IF @var12 IS NOT NULL EXEC(N'ALTER TABLE [Empresas] DROP CONSTRAINT [' + @var12 + '];');
    ALTER TABLE [Empresas] ALTER COLUMN [CorreoBancos] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    DECLARE @var13 sysname;
    SELECT @var13 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Empresas]') AND [c].[name] = N'Administrador');
    IF @var13 IS NOT NULL EXEC(N'ALTER TABLE [Empresas] DROP CONSTRAINT [' + @var13 + '];');
    ALTER TABLE [Empresas] ALTER COLUMN [Administrador] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    DECLARE @var14 sysname;
    SELECT @var14 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Empresas]') AND [c].[name] = N'Accionista');
    IF @var14 IS NOT NULL EXEC(N'ALTER TABLE [Empresas] DROP CONSTRAINT [' + @var14 + '];');
    ALTER TABLE [Empresas] ALTER COLUMN [Accionista] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [CorreoFacturacion] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [Deshabilitado] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [FechaConstitucion] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [FechaInicioAsimilados] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [FechaInicioFacturacion] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [FechaInicioOperacion] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [NivelId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [ObjetoSocial] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [OrigenId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [PerfilId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE TABLE [ActividadesEconomicas] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_ActividadesEconomicas] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE TABLE [BancosEmpresa] (
        [Id] int NOT NULL,
        [Banco] nvarchar(max) NOT NULL,
        [Responsable] nvarchar(max) NOT NULL,
        [Firmante] nvarchar(max) NOT NULL,
        [EmpresaId] int NULL,
        CONSTRAINT [PK_BancosEmpresa] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_BancosEmpresa_Empresas_EmpresaId] FOREIGN KEY ([EmpresaId]) REFERENCES [Empresas] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE TABLE [Niveles] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_Niveles] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE TABLE [Origenes] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_Origenes] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE TABLE [Perfiles] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_Perfiles] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE TABLE [ActividadesEconomicasEmpresa] (
        [Id] int NOT NULL,
        [EmpresaId] int NULL,
        [ActividadEconomicaId] int NULL,
        CONSTRAINT [PK_ActividadesEconomicasEmpresa] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ActividadesEconomicasEmpresa_ActividadesEconomicas_ActividadEconomicaId] FOREIGN KEY ([ActividadEconomicaId]) REFERENCES [ActividadesEconomicas] ([Id]),
        CONSTRAINT [FK_ActividadesEconomicasEmpresa_Empresas_EmpresaId] FOREIGN KEY ([EmpresaId]) REFERENCES [Empresas] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE TABLE [ProductosServicios] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [IncluirIVATraslado] bit NOT NULL,
        [IncluirIEPSTraslado] bit NOT NULL,
        [PalabrasSimilares] nvarchar(max) NOT NULL,
        [PerfilId] int NULL,
        CONSTRAINT [PK_ProductosServicios] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ProductosServicios_Perfiles_PerfilId] FOREIGN KEY ([PerfilId]) REFERENCES [Perfiles] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[Generos]'))
        SET IDENTITY_INSERT [Generos] ON;
    EXEC(N'INSERT INTO [Generos] ([Id], [Nombre])
    VALUES (3, N''Otro'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[Generos]'))
        SET IDENTITY_INSERT [Generos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''INE''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivoEmpresa]'))
        SET IDENTITY_INSERT [TipoArchivoEmpresa] ON;
    EXEC(N'INSERT INTO [TipoArchivoEmpresa] ([Id], [Description])
    VALUES (1, N''CSF''),
    (4, N''ComprobanteDomicilio''),
    (5, N''Otro'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivoEmpresa]'))
        SET IDENTITY_INSERT [TipoArchivoEmpresa] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE INDEX [IX_Empresas_NivelId] ON [Empresas] ([NivelId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE INDEX [IX_Empresas_OrigenId] ON [Empresas] ([OrigenId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE INDEX [IX_Empresas_PerfilId] ON [Empresas] ([PerfilId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE INDEX [IX_ActividadesEconomicasEmpresa_ActividadEconomicaId] ON [ActividadesEconomicasEmpresa] ([ActividadEconomicaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE INDEX [IX_ActividadesEconomicasEmpresa_EmpresaId] ON [ActividadesEconomicasEmpresa] ([EmpresaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE INDEX [IX_BancosEmpresa_EmpresaId] ON [BancosEmpresa] ([EmpresaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    CREATE INDEX [IX_ProductosServicios_PerfilId] ON [ProductosServicios] ([PerfilId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD CONSTRAINT [FK_Empresas_Niveles_NivelId] FOREIGN KEY ([NivelId]) REFERENCES [Niveles] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD CONSTRAINT [FK_Empresas_Origenes_OrigenId] FOREIGN KEY ([OrigenId]) REFERENCES [Origenes] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD CONSTRAINT [FK_Empresas_Perfiles_PerfilId] FOREIGN KEY ([PerfilId]) REFERENCES [Perfiles] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240306195647_modificacionesEmpresas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240306195647_modificacionesEmpresas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240307214823_modificacionesPerfiles'
)
BEGIN
    ALTER TABLE [ProductosServicios] DROP CONSTRAINT [FK_ProductosServicios_Perfiles_PerfilId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240307214823_modificacionesPerfiles'
)
BEGIN
    DROP INDEX [IX_ProductosServicios_PerfilId] ON [ProductosServicios];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240307214823_modificacionesPerfiles'
)
BEGIN
    DECLARE @var15 sysname;
    SELECT @var15 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ProductosServicios]') AND [c].[name] = N'PerfilId');
    IF @var15 IS NOT NULL EXEC(N'ALTER TABLE [ProductosServicios] DROP CONSTRAINT [' + @var15 + '];');
    ALTER TABLE [ProductosServicios] DROP COLUMN [PerfilId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240307214823_modificacionesPerfiles'
)
BEGIN
    CREATE TABLE [ProductosServiciosPerfil] (
        [Id] int NOT NULL,
        [PerfilId] int NULL,
        [ProductoServicioId] int NULL,
        CONSTRAINT [PK_ProductosServiciosPerfil] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ProductosServiciosPerfil_Perfiles_PerfilId] FOREIGN KEY ([PerfilId]) REFERENCES [Perfiles] ([Id]),
        CONSTRAINT [FK_ProductosServiciosPerfil_ProductosServicios_ProductoServicioId] FOREIGN KEY ([ProductoServicioId]) REFERENCES [ProductosServicios] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240307214823_modificacionesPerfiles'
)
BEGIN
    CREATE INDEX [IX_ProductosServiciosPerfil_PerfilId] ON [ProductosServiciosPerfil] ([PerfilId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240307214823_modificacionesPerfiles'
)
BEGIN
    CREATE INDEX [IX_ProductosServiciosPerfil_ProductoServicioId] ON [ProductosServiciosPerfil] ([ProductoServicioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240307214823_modificacionesPerfiles'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240307214823_modificacionesPerfiles', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240312184716_nivelPuedeFacturar'
)
BEGIN
    ALTER TABLE [Niveles] ADD [PuedeFacturar] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240312184716_nivelPuedeFacturar'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240312184716_nivelPuedeFacturar', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240313160618_camposRequeridosEmpresa'
)
BEGIN
    DECLARE @var16 sysname;
    SELECT @var16 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Empresas]') AND [c].[name] = N'RFC');
    IF @var16 IS NOT NULL EXEC(N'ALTER TABLE [Empresas] DROP CONSTRAINT [' + @var16 + '];');
    ALTER TABLE [Empresas] ALTER COLUMN [RFC] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240313160618_camposRequeridosEmpresa'
)
BEGIN
    DECLARE @var17 sysname;
    SELECT @var17 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Empresas]') AND [c].[name] = N'DomicilioFiscal');
    IF @var17 IS NOT NULL EXEC(N'ALTER TABLE [Empresas] DROP CONSTRAINT [' + @var17 + '];');
    ALTER TABLE [Empresas] ALTER COLUMN [DomicilioFiscal] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240313160618_camposRequeridosEmpresa'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240313160618_camposRequeridosEmpresa', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240321215825_nivelesCampoOrdinal'
)
BEGIN
    ALTER TABLE [Niveles] ADD [Ordinal] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240321215825_nivelesCampoOrdinal'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240321215825_nivelesCampoOrdinal', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    ALTER TABLE [ProductosServicios] ADD [Deshabilitado] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    ALTER TABLE [ActividadesEconomicas] ADD [Deshabilitado] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [Exportaciones] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_Exportaciones] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [FormasPago] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Bancarizado] nvarchar(max) NOT NULL,
        [NumeroDeOperacion] nvarchar(max) NOT NULL,
        [RFCEmisorCuentaOrdenante] nvarchar(max) NOT NULL,
        [CuentaOrdenante] nvarchar(max) NOT NULL,
        [PatronCuentaOrdenante] nvarchar(max) NOT NULL,
        [RFCEmisorCuentaBeneficiario] nvarchar(max) NOT NULL,
        [CuentaBeneficiario] nvarchar(max) NOT NULL,
        [PatronCuentaBeneficiario] nvarchar(max) NOT NULL,
        [TipoCadenaPago] nvarchar(max) NOT NULL,
        [NombreBancoEmisorCuenta] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_FormasPago] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [Impuestos] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Retencion] bit NOT NULL,
        [Traslado] bit NOT NULL,
        [Local] bit NOT NULL,
        [Federal] bit NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_Impuestos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [Meses] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_Meses] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [MetodosPago] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_MetodosPago] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [Monedas] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Decimales] int NOT NULL,
        [PorcentajeVariacion] float NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_Monedas] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [ObjetosImpuesto] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_ObjetosImpuesto] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [Periodicidades] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_Periodicidades] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [RegimenesFiscales] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [AplicaPersonaFisica] bit NOT NULL,
        [AplicaPersonaMoral] bit NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_RegimenesFiscales] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [TiposComprobante] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [ValorMaximo] decimal(24,6) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_TiposComprobante] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [TiposFactor] (
        [Id] int NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_TiposFactor] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [TiposRelacion] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_TiposRelacion] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [UnidadesMedida] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Nota] nvarchar(max) NOT NULL,
        [Simbolo] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_UnidadesMedida] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [UsosCFDI] (
        [Id] int NOT NULL,
        [Clave] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [AplicaPersonaFisica] bit NOT NULL,
        [AplicaPersonaMoral] bit NOT NULL,
        [RegimenFiscalReceptor] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_UsosCFDI] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE TABLE [TasasOCuotas] (
        [Id] int NOT NULL,
        [Rango] bit NOT NULL,
        [Fijo] bit NOT NULL,
        [ValorMinimo] float NOT NULL,
        [ValorMaximo] float NOT NULL,
        [ImpuestoId] int NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [FactorId] int NOT NULL,
        [Traslado] bit NOT NULL,
        [Retencion] bit NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_TasasOCuotas] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_TasasOCuotas_Impuestos_ImpuestoId] FOREIGN KEY ([ImpuestoId]) REFERENCES [Impuestos] ([Id]),
        CONSTRAINT [FK_TasasOCuotas_TiposFactor_FactorId] FOREIGN KEY ([FactorId]) REFERENCES [TiposFactor] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE INDEX [IX_TasasOCuotas_FactorId] ON [TasasOCuotas] ([FactorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    CREATE INDEX [IX_TasasOCuotas_ImpuestoId] ON [TasasOCuotas] ([ImpuestoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240411234313_catalogosSAT'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240411234313_catalogosSAT', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE TABLE [EstatusPrefactura] (
        [Id] int NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_EstatusPrefactura] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE TABLE [Prefacturas] (
        [Id] int NOT NULL,
        [EmisorId] int NOT NULL,
        [ReceptorId] int NOT NULL,
        [Serie] nvarchar(max) NOT NULL,
        [Folio] nvarchar(max) NOT NULL,
        [TipoComprobanteId] int NOT NULL,
        [Fecha] datetime2 NOT NULL,
        [MonedaId] int NOT NULL,
        [TipoCambio] decimal(18,6) NOT NULL,
        [FormaPagoId] int NOT NULL,
        [MetodoPagoId] int NOT NULL,
        [UsoCFDIId] int NOT NULL,
        [ExportacionId] int NULL,
        [NumeroOperacion] int NULL,
        [Deshabilitado] int NOT NULL,
        [EstatusId] int NULL,
        [UsuarioCreadorId] nvarchar(450) NULL,
        [UsuarioAutorizadorId] nvarchar(450) NULL,
        [UsuarioFinalizadorId] nvarchar(450) NULL,
        CONSTRAINT [PK_Prefacturas] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Prefacturas_AspNetUsers_UsuarioAutorizadorId] FOREIGN KEY ([UsuarioAutorizadorId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_Prefacturas_AspNetUsers_UsuarioCreadorId] FOREIGN KEY ([UsuarioCreadorId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_Prefacturas_AspNetUsers_UsuarioFinalizadorId] FOREIGN KEY ([UsuarioFinalizadorId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_Prefacturas_Empresas_EmisorId] FOREIGN KEY ([EmisorId]) REFERENCES [Empresas] ([Id]),
        CONSTRAINT [FK_Prefacturas_Empresas_ReceptorId] FOREIGN KEY ([ReceptorId]) REFERENCES [Empresas] ([Id]),
        CONSTRAINT [FK_Prefacturas_EstatusPrefactura_EstatusId] FOREIGN KEY ([EstatusId]) REFERENCES [EstatusPrefactura] ([Id]),
        CONSTRAINT [FK_Prefacturas_Exportaciones_ExportacionId] FOREIGN KEY ([ExportacionId]) REFERENCES [Exportaciones] ([Id]),
        CONSTRAINT [FK_Prefacturas_FormasPago_FormaPagoId] FOREIGN KEY ([FormaPagoId]) REFERENCES [FormasPago] ([Id]),
        CONSTRAINT [FK_Prefacturas_MetodosPago_MetodoPagoId] FOREIGN KEY ([MetodoPagoId]) REFERENCES [MetodosPago] ([Id]),
        CONSTRAINT [FK_Prefacturas_Monedas_MonedaId] FOREIGN KEY ([MonedaId]) REFERENCES [Monedas] ([Id]),
        CONSTRAINT [FK_Prefacturas_TiposComprobante_TipoComprobanteId] FOREIGN KEY ([TipoComprobanteId]) REFERENCES [TiposComprobante] ([Id]),
        CONSTRAINT [FK_Prefacturas_UsosCFDI_UsoCFDIId] FOREIGN KEY ([UsoCFDIId]) REFERENCES [UsosCFDI] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE TABLE [Conceptos] (
        [Id] int NOT NULL,
        [ProductoServicioId] int NOT NULL,
        [Cantidad] int NOT NULL,
        [PrecioUnitario] decimal(18,6) NOT NULL,
        [Descuento] decimal(18,6) NOT NULL,
        [UnidadMedidaId] int NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [ObjetoImpuestoId] int NOT NULL,
        [TasaTraslado] decimal(18,6) NOT NULL,
        [TasaRetencion] decimal(18,6) NOT NULL,
        [Traslado] decimal(18,6) NOT NULL,
        [Retencion] decimal(18,6) NOT NULL,
        [PrefacturaId] int NULL,
        CONSTRAINT [PK_Conceptos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Conceptos_ObjetosImpuesto_ObjetoImpuestoId] FOREIGN KEY ([ObjetoImpuestoId]) REFERENCES [ObjetosImpuesto] ([Id]),
        CONSTRAINT [FK_Conceptos_Prefacturas_PrefacturaId] FOREIGN KEY ([PrefacturaId]) REFERENCES [Prefacturas] ([Id]),
        CONSTRAINT [FK_Conceptos_ProductosServicios_ProductoServicioId] FOREIGN KEY ([ProductoServicioId]) REFERENCES [ProductosServicios] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_Conceptos_UnidadesMedida_UnidadMedidaId] FOREIGN KEY ([UnidadMedidaId]) REFERENCES [UnidadesMedida] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado') AND [object_id] = OBJECT_ID(N'[EstatusPrefactura]'))
        SET IDENTITY_INSERT [EstatusPrefactura] ON;
    EXEC(N'INSERT INTO [EstatusPrefactura] ([Id], [Descripcion], [Deshabilitado])
    VALUES (1, N''Solicitada'', 0),
    (2, N''Autorizada'', 0),
    (3, N''Finalizada'', 0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado') AND [object_id] = OBJECT_ID(N'[EstatusPrefactura]'))
        SET IDENTITY_INSERT [EstatusPrefactura] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Conceptos_ObjetoImpuestoId] ON [Conceptos] ([ObjetoImpuestoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Conceptos_PrefacturaId] ON [Conceptos] ([PrefacturaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Conceptos_ProductoServicioId] ON [Conceptos] ([ProductoServicioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Conceptos_UnidadMedidaId] ON [Conceptos] ([UnidadMedidaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Prefacturas_EmisorId] ON [Prefacturas] ([EmisorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Prefacturas_EstatusId] ON [Prefacturas] ([EstatusId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Prefacturas_ExportacionId] ON [Prefacturas] ([ExportacionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Prefacturas_FormaPagoId] ON [Prefacturas] ([FormaPagoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Prefacturas_MetodoPagoId] ON [Prefacturas] ([MetodoPagoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Prefacturas_MonedaId] ON [Prefacturas] ([MonedaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Prefacturas_ReceptorId] ON [Prefacturas] ([ReceptorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Prefacturas_TipoComprobanteId] ON [Prefacturas] ([TipoComprobanteId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Prefacturas_UsoCFDIId] ON [Prefacturas] ([UsoCFDIId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Prefacturas_UsuarioAutorizadorId] ON [Prefacturas] ([UsuarioAutorizadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Prefacturas_UsuarioCreadorId] ON [Prefacturas] ([UsuarioCreadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    CREATE INDEX [IX_Prefacturas_UsuarioFinalizadorId] ON [Prefacturas] ([UsuarioFinalizadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240424193242_registroPrefacturas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240424193242_registroPrefacturas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240429211016_RegimenFiscalEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [RegimenFiscalId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240429211016_RegimenFiscalEmpresas'
)
BEGIN
    CREATE INDEX [IX_Empresas_RegimenFiscalId] ON [Empresas] ([RegimenFiscalId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240429211016_RegimenFiscalEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD CONSTRAINT [FK_Empresas_RegimenesFiscales_RegimenFiscalId] FOREIGN KEY ([RegimenFiscalId]) REFERENCES [RegimenesFiscales] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240429211016_RegimenFiscalEmpresas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240429211016_RegimenFiscalEmpresas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240522235818_extension_roles'
)
BEGIN
    CREATE TABLE [Modulos] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_Modulos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240522235818_extension_roles'
)
BEGIN
    CREATE TABLE [AccesoModulo] (
        [Id] int NOT NULL IDENTITY,
        [PuedeConsultar] int NOT NULL,
        [PuedeEditar] int NOT NULL,
        [PuedeEliminar] int NOT NULL,
        [RolId] nvarchar(450) NULL,
        [ModuloId] int NULL,
        CONSTRAINT [PK_AccesoModulo] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AccesoModulo_AspNetRoles_RolId] FOREIGN KEY ([RolId]) REFERENCES [AspNetRoles] ([Id]),
        CONSTRAINT [FK_AccesoModulo_Modulos_ModuloId] FOREIGN KEY ([ModuloId]) REFERENCES [Modulos] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240522235818_extension_roles'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Deshabilitado', N'Nombre') AND [object_id] = OBJECT_ID(N'[Modulos]'))
        SET IDENTITY_INSERT [Modulos] ON;
    EXEC(N'INSERT INTO [Modulos] ([Id], [Deshabilitado], [Nombre])
    VALUES (1, 0, N''Gestión de Talento''),
    (2, 0, N''Usuarios''),
    (3, 0, N''Puestos''),
    (4, 0, N''Áreas''),
    (5, 0, N''Subareas''),
    (6, 0, N''Oficinas''),
    (7, 0, N''Empresas''),
    (8, 0, N''Orígenes''),
    (9, 0, N''Niveles''),
    (10, 0, N''Perfiles''),
    (11, 0, N''Vacaciones''),
    (12, 0, N''Incapacidades''),
    (13, 0, N''Permisos''),
    (14, 0, N''Prefacturas''),
    (15, 0, N''Organigrama''),
    (16, 0, N''Asistencia''),
    (17, 0, N''GeneradorContrato'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Deshabilitado', N'Nombre') AND [object_id] = OBJECT_ID(N'[Modulos]'))
        SET IDENTITY_INSERT [Modulos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240522235818_extension_roles'
)
BEGIN
    CREATE INDEX [IX_AccesoModulo_ModuloId] ON [AccesoModulo] ([ModuloId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240522235818_extension_roles'
)
BEGIN
    CREATE INDEX [IX_AccesoModulo_RolId] ON [AccesoModulo] ([RolId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240522235818_extension_roles'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240522235818_extension_roles', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529194548_accesosModulos'
)
BEGIN
    ALTER TABLE [AccesoModulo] DROP CONSTRAINT [FK_AccesoModulo_AspNetRoles_RolId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529194548_accesosModulos'
)
BEGIN
    ALTER TABLE [AccesoModulo] DROP CONSTRAINT [FK_AccesoModulo_Modulos_ModuloId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529194548_accesosModulos'
)
BEGIN
    ALTER TABLE [AccesoModulo] DROP CONSTRAINT [PK_AccesoModulo];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529194548_accesosModulos'
)
BEGIN
    EXEC sp_rename N'[AccesoModulo]', N'AccesosModulos';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529194548_accesosModulos'
)
BEGIN
    EXEC sp_rename N'[AccesosModulos].[IX_AccesoModulo_RolId]', N'IX_AccesosModulos_RolId', N'INDEX';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529194548_accesosModulos'
)
BEGIN
    EXEC sp_rename N'[AccesosModulos].[IX_AccesoModulo_ModuloId]', N'IX_AccesosModulos_ModuloId', N'INDEX';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529194548_accesosModulos'
)
BEGIN
    ALTER TABLE [AccesosModulos] ADD CONSTRAINT [PK_AccesosModulos] PRIMARY KEY ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529194548_accesosModulos'
)
BEGIN
    ALTER TABLE [AccesosModulos] ADD CONSTRAINT [FK_AccesosModulos_AspNetRoles_RolId] FOREIGN KEY ([RolId]) REFERENCES [AspNetRoles] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529194548_accesosModulos'
)
BEGIN
    ALTER TABLE [AccesosModulos] ADD CONSTRAINT [FK_AccesosModulos_Modulos_ModuloId] FOREIGN KEY ([ModuloId]) REFERENCES [Modulos] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529194548_accesosModulos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240529194548_accesosModulos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    ALTER TABLE [Modulos] ADD [NombreNormalizado] nvarchar(max) NOT NULL DEFAULT N'';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''gestiondetalento''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''usuarios''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''puestos''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''areas''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''subareas''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''oficinas''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''empresas''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''origenes''
    WHERE [Id] = 8;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''niveles''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''perfiles''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''vacaciones''
    WHERE [Id] = 11;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''incapacidades''
    WHERE [Id] = 12;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''permisos''
    WHERE [Id] = 13;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''prefacturas''
    WHERE [Id] = 14;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''organigrama''
    WHERE [Id] = 15;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [NombreNormalizado] = N''asistencia''
    WHERE [Id] = 16;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240529202304_moduloNombreNormalizado'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240529202304_moduloNombreNormalizado', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240604161923_modificacionAccesoModulo'
)
BEGIN
    ALTER TABLE [AccesosModulos] ADD [PuedeAutorizar] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240604161923_modificacionAccesoModulo'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240604161923_modificacionAccesoModulo', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240613062516_campoPuedeTodoAccesoModulo'
)
BEGIN
    ALTER TABLE [AccesosModulos] ADD [PuedeTodo] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240613062516_campoPuedeTodoAccesoModulo'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240613062516_campoPuedeTodoAccesoModulo', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240620224241_cambiosAsistencia'
)
BEGIN
    CREATE TABLE [Asistencias] (
        [Id] nvarchar(450) NOT NULL,
        [FechaHora] datetime2 NOT NULL,
        [Fecha] date NOT NULL,
        [Hora] time NOT NULL,
        [Direccion] nvarchar(max) NOT NULL,
        [NombreDispositivo] nvarchar(max) NOT NULL,
        [SerialDispositivo] nvarchar(max) NOT NULL,
        [NombreEmpleado] nvarchar(max) NOT NULL,
        [NoTarjeta] nvarchar(max) NOT NULL
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240620224241_cambiosAsistencia'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240620224241_cambiosAsistencia', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    ALTER TABLE [Modulos] ADD [Categoria] nvarchar(max) NOT NULL DEFAULT N'';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''catalogo''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''catalogo''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''catalogo''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''catalogo''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''catalogo''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''catalogo''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''catalogo''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''catalogo''
    WHERE [Id] = 8;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''catalogo''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''catalogo''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''erp''
    WHERE [Id] = 11;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''erp''
    WHERE [Id] = 12;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''erp''
    WHERE [Id] = 13;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''erp''
    WHERE [Id] = 14;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''reporte''
    WHERE [Id] = 15;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''reporte''
    WHERE [Id] = 16;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Categoria] = N''catalogo''
    WHERE [Id] = 17;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240702183922_modificacionesModulos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240702183922_modificacionesModulos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240703185118_switchUsuarioMaster'
)
BEGIN
    ALTER TABLE [AspNetUsers] ADD [IsMaster] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240703185118_switchUsuarioMaster'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240703185118_switchUsuarioMaster', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731164647_cambiosEntidadAsistencias'
)
BEGIN
    DECLARE @var18 sysname;
    SELECT @var18 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Asistencias]') AND [c].[name] = N'FechaHora');
    IF @var18 IS NOT NULL EXEC(N'ALTER TABLE [Asistencias] DROP CONSTRAINT [' + @var18 + '];');
    ALTER TABLE [Asistencias] DROP COLUMN [FechaHora];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731164647_cambiosEntidadAsistencias'
)
BEGIN
    EXEC sp_rename N'[Asistencias].[SerialDispositivo]', N'ResultadoS', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731164647_cambiosEntidadAsistencias'
)
BEGIN
    EXEC sp_rename N'[Asistencias].[NombreDispositivo]', N'ResultadoE', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731164647_cambiosEntidadAsistencias'
)
BEGIN
    EXEC sp_rename N'[Asistencias].[NoTarjeta]', N'Horario', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731164647_cambiosEntidadAsistencias'
)
BEGIN
    EXEC sp_rename N'[Asistencias].[Hora]', N'Salida', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731164647_cambiosEntidadAsistencias'
)
BEGIN
    EXEC sp_rename N'[Asistencias].[Direccion]', N'Dia', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731164647_cambiosEntidadAsistencias'
)
BEGIN
    ALTER TABLE [Asistencias] ADD [Entrada] time NOT NULL DEFAULT '00:00:00';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731164647_cambiosEntidadAsistencias'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240731164647_cambiosEntidadAsistencias', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731182513_modificacionHorariosAsistencia'
)
BEGIN
    DECLARE @var19 sysname;
    SELECT @var19 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Asistencias]') AND [c].[name] = N'Id');
    IF @var19 IS NOT NULL EXEC(N'ALTER TABLE [Asistencias] DROP CONSTRAINT [' + @var19 + '];');
    ALTER TABLE [Asistencias] ALTER COLUMN [Id] int NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731182513_modificacionHorariosAsistencia'
)
BEGIN
    ALTER TABLE [Asistencias] ADD [HorarioId] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731182513_modificacionHorariosAsistencia'
)
BEGIN
    CREATE TABLE [Horarios] (
        [Id] int NOT NULL,
        [NombreHorario] nvarchar(max) NOT NULL,
        [Entrada] time NOT NULL,
        [ToleranciaEntrada] time NOT NULL,
        [ToleranciaFalta] time NOT NULL,
        [Salida] time NOT NULL,
        [ToleranciaSalida] time NOT NULL,
        CONSTRAINT [PK_Horarios] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731182513_modificacionHorariosAsistencia'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240731182513_modificacionHorariosAsistencia', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesConceptosACuentaTerceros] (
        [Id] int NOT NULL IDENTITY,
        [RfcACuentaTerceros] nvarchar(max) NOT NULL,
        [NombreACuentaTerceros] nvarchar(max) NOT NULL,
        [RegimenFiscalACuentaTerceros] nvarchar(max) NOT NULL,
        [DomicilioFiscalACuentaTerceros] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_ComprobantesConceptosACuentaTerceros] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesConceptosImpuestos] (
        [Id] int NOT NULL IDENTITY,
        CONSTRAINT [PK_ComprobantesConceptosImpuestos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesEmisores] (
        [Id] int NOT NULL IDENTITY,
        [Rfc] nvarchar(max) NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        [RegimenFiscal] nvarchar(max) NOT NULL,
        [FacAtrAdquirente] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_ComprobantesEmisores] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesImpuestos] (
        [Id] int NOT NULL IDENTITY,
        [TotalImpuestosRetenidos] decimal(18,6) NOT NULL,
        [TotalImpuestosRetenidosSpecified] bit NOT NULL,
        [TotalImpuestosTrasladados] decimal(18,6) NOT NULL,
        [TotalImpuestosTrasladadosSpecified] bit NOT NULL,
        CONSTRAINT [PK_ComprobantesImpuestos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesInformacionesGlobales] (
        [Id] int NOT NULL IDENTITY,
        [Periodicidad] nvarchar(max) NOT NULL,
        [Meses] nvarchar(max) NOT NULL,
        [Año] smallint NOT NULL,
        CONSTRAINT [PK_ComprobantesInformacionesGlobales] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesReceptores] (
        [Id] int NOT NULL IDENTITY,
        [Rfc] nvarchar(max) NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        [DomicilioFiscalReceptor] nvarchar(max) NOT NULL,
        [ResidenciaFiscal] nvarchar(max) NOT NULL,
        [ResidenciaFiscalSpecified] bit NOT NULL,
        [NumRegIdTrib] nvarchar(max) NOT NULL,
        [RegimenFiscalReceptor] nvarchar(max) NOT NULL,
        [UsoCFDI] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_ComprobantesReceptores] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesConceptosImpuestosRetenciones] (
        [Id] int NOT NULL IDENTITY,
        [Base] decimal(18,6) NOT NULL,
        [Impuesto] nvarchar(max) NOT NULL,
        [TipoFactor] nvarchar(max) NOT NULL,
        [TasaOCuota] decimal(18,6) NOT NULL,
        [Importe] decimal(18,6) NOT NULL,
        [ComprobanteConceptoImpuestosId] int NULL,
        CONSTRAINT [PK_ComprobantesConceptosImpuestosRetenciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComprobantesConceptosImpuestosRetenciones_ComprobantesConceptosImpuestos_ComprobanteConceptoImpuestosId] FOREIGN KEY ([ComprobanteConceptoImpuestosId]) REFERENCES [ComprobantesConceptosImpuestos] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesConceptosImpuestosTraslados] (
        [Id] int NOT NULL IDENTITY,
        [Base] decimal(18,6) NOT NULL,
        [Impuesto] nvarchar(max) NOT NULL,
        [TipoFactor] nvarchar(max) NOT NULL,
        [TasaOCuota] decimal(18,6) NOT NULL,
        [TasaOCuotaSpecified] bit NOT NULL,
        [Importe] decimal(18,6) NOT NULL,
        [ImporteSpecified] bit NOT NULL,
        [ComprobanteConceptoImpuestosId] int NULL,
        CONSTRAINT [PK_ComprobantesConceptosImpuestosTraslados] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComprobantesConceptosImpuestosTraslados_ComprobantesConceptosImpuestos_ComprobanteConceptoImpuestosId] FOREIGN KEY ([ComprobanteConceptoImpuestosId]) REFERENCES [ComprobantesConceptosImpuestos] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesImpuestosRetenciones] (
        [Id] int NOT NULL IDENTITY,
        [Impuesto] nvarchar(max) NOT NULL,
        [Importe] decimal(18,6) NOT NULL,
        [ComprobanteImpuestosId] int NULL,
        CONSTRAINT [PK_ComprobantesImpuestosRetenciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComprobantesImpuestosRetenciones_ComprobantesImpuestos_ComprobanteImpuestosId] FOREIGN KEY ([ComprobanteImpuestosId]) REFERENCES [ComprobantesImpuestos] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesImpuestosTraslados] (
        [Id] int NOT NULL IDENTITY,
        [Base] decimal(18,6) NOT NULL,
        [Impuesto] nvarchar(max) NOT NULL,
        [TipoFactor] nvarchar(max) NOT NULL,
        [TasaOCuota] decimal(18,6) NOT NULL,
        [TasaOCuotaSpecified] bit NOT NULL,
        [Importe] decimal(18,6) NOT NULL,
        [ImporteSpecified] bit NOT NULL,
        [ComprobanteImpuestosId] int NULL,
        CONSTRAINT [PK_ComprobantesImpuestosTraslados] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComprobantesImpuestosTraslados_ComprobantesImpuestos_ComprobanteImpuestosId] FOREIGN KEY ([ComprobanteImpuestosId]) REFERENCES [ComprobantesImpuestos] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [Comprobantes] (
        [Id] int NOT NULL IDENTITY,
        [InformacionGlobalId] int NULL,
        [EmisorId] int NULL,
        [ReceptorId] int NULL,
        [ImpuestosId] int NULL,
        [Version] nvarchar(max) NOT NULL,
        [Serie] nvarchar(max) NOT NULL,
        [Folio] nvarchar(max) NOT NULL,
        [Fecha] datetime2 NOT NULL,
        [Sello] nvarchar(max) NOT NULL,
        [FormaPago] nvarchar(max) NOT NULL,
        [FormaPagoSpecified] bit NOT NULL,
        [NoCertificado] nvarchar(max) NOT NULL,
        [Certificado] nvarchar(max) NOT NULL,
        [CondicionesDePago] nvarchar(max) NOT NULL,
        [SubTotal] decimal(18,6) NOT NULL,
        [Descuento] decimal(18,6) NOT NULL,
        [DescuentoSpecified] bit NOT NULL,
        [Moneda] nvarchar(max) NOT NULL,
        [TipoCambio] decimal(18,6) NOT NULL,
        [TipoCambioSpecified] bit NOT NULL,
        [Total] decimal(18,6) NOT NULL,
        [TipoDeComprobante] nvarchar(max) NOT NULL,
        [Exportacion] nvarchar(max) NOT NULL,
        [MetodoPago] nvarchar(max) NOT NULL,
        [MetodoPagoSpecified] bit NOT NULL,
        [LugarExpedicion] nvarchar(max) NOT NULL,
        [Confirmacion] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_Comprobantes] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Comprobantes_ComprobantesEmisores_EmisorId] FOREIGN KEY ([EmisorId]) REFERENCES [ComprobantesEmisores] ([Id]),
        CONSTRAINT [FK_Comprobantes_ComprobantesImpuestos_ImpuestosId] FOREIGN KEY ([ImpuestosId]) REFERENCES [ComprobantesImpuestos] ([Id]),
        CONSTRAINT [FK_Comprobantes_ComprobantesInformacionesGlobales_InformacionGlobalId] FOREIGN KEY ([InformacionGlobalId]) REFERENCES [ComprobantesInformacionesGlobales] ([Id]),
        CONSTRAINT [FK_Comprobantes_ComprobantesReceptores_ReceptorId] FOREIGN KEY ([ReceptorId]) REFERENCES [ComprobantesReceptores] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesCfdisRelacionados] (
        [Id] int NOT NULL IDENTITY,
        [TipoRelacion] nvarchar(max) NOT NULL,
        [ComprobanteId] int NULL,
        CONSTRAINT [PK_ComprobantesCfdisRelacionados] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComprobantesCfdisRelacionados_Comprobantes_ComprobanteId] FOREIGN KEY ([ComprobanteId]) REFERENCES [Comprobantes] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesConceptos] (
        [Id] int NOT NULL IDENTITY,
        [ImpuestosId] int NULL,
        [ACuentaTercerosId] int NULL,
        [ClaveProdServ] nvarchar(max) NOT NULL,
        [NoIdentificacion] nvarchar(max) NOT NULL,
        [Cantidad] decimal(18,6) NOT NULL,
        [ClaveUnidad] nvarchar(max) NOT NULL,
        [Unidad] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [ValorUnitario] decimal(18,6) NOT NULL,
        [Importe] decimal(18,6) NOT NULL,
        [Descuento] decimal(18,6) NOT NULL,
        [DescuentoSpecified] bit NOT NULL,
        [ObjetoImp] nvarchar(max) NOT NULL,
        [ComprobanteId] int NULL,
        CONSTRAINT [PK_ComprobantesConceptos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComprobantesConceptos_ComprobantesConceptosACuentaTerceros_ACuentaTercerosId] FOREIGN KEY ([ACuentaTercerosId]) REFERENCES [ComprobantesConceptosACuentaTerceros] ([Id]),
        CONSTRAINT [FK_ComprobantesConceptos_ComprobantesConceptosImpuestos_ImpuestosId] FOREIGN KEY ([ImpuestosId]) REFERENCES [ComprobantesConceptosImpuestos] ([Id]),
        CONSTRAINT [FK_ComprobantesConceptos_Comprobantes_ComprobanteId] FOREIGN KEY ([ComprobanteId]) REFERENCES [Comprobantes] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobanteCfdiRelacionadosCfdiRelacionado] (
        [Id] int NOT NULL IDENTITY,
        [UUID] nvarchar(max) NOT NULL,
        [ComprobanteCfdiRelacionadosId] int NULL,
        CONSTRAINT [PK_ComprobanteCfdiRelacionadosCfdiRelacionado] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComprobanteCfdiRelacionadosCfdiRelacionado_ComprobantesCfdisRelacionados_ComprobanteCfdiRelacionadosId] FOREIGN KEY ([ComprobanteCfdiRelacionadosId]) REFERENCES [ComprobantesCfdisRelacionados] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesConceptosCuentasPrediales] (
        [Id] int NOT NULL IDENTITY,
        [Numero] nvarchar(max) NOT NULL,
        [ComprobanteConceptoId] int NULL,
        CONSTRAINT [PK_ComprobantesConceptosCuentasPrediales] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComprobantesConceptosCuentasPrediales_ComprobantesConceptos_ComprobanteConceptoId] FOREIGN KEY ([ComprobanteConceptoId]) REFERENCES [ComprobantesConceptos] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesConceptosInformacionesAduaneras] (
        [Id] int NOT NULL IDENTITY,
        [NumeroPedimento] nvarchar(max) NOT NULL,
        [ComprobanteConceptoId] int NULL,
        CONSTRAINT [PK_ComprobantesConceptosInformacionesAduaneras] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComprobantesConceptosInformacionesAduaneras_ComprobantesConceptos_ComprobanteConceptoId] FOREIGN KEY ([ComprobanteConceptoId]) REFERENCES [ComprobantesConceptos] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesConceptosPartes] (
        [Id] int NOT NULL IDENTITY,
        [ClaveProdServ] nvarchar(max) NOT NULL,
        [NoIdentificacion] nvarchar(max) NOT NULL,
        [Cantidad] decimal(18,6) NOT NULL,
        [Unidad] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [ValorUnitario] decimal(18,6) NOT NULL,
        [ValorUnitarioSpecified] bit NOT NULL,
        [Importe] decimal(18,6) NOT NULL,
        [ImporteSpecified] bit NOT NULL,
        [ComprobanteConceptoId] int NULL,
        CONSTRAINT [PK_ComprobantesConceptosPartes] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComprobantesConceptosPartes_ComprobantesConceptos_ComprobanteConceptoId] FOREIGN KEY ([ComprobanteConceptoId]) REFERENCES [ComprobantesConceptos] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE TABLE [ComprobantesConceptosPartesInformacionesAduaneras] (
        [Id] int NOT NULL IDENTITY,
        [NumeroPedimento] nvarchar(max) NOT NULL,
        [ComprobanteConceptoParteId] int NULL,
        CONSTRAINT [PK_ComprobantesConceptosPartesInformacionesAduaneras] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComprobantesConceptosPartesInformacionesAduaneras_ComprobantesConceptosPartes_ComprobanteConceptoParteId] FOREIGN KEY ([ComprobanteConceptoParteId]) REFERENCES [ComprobantesConceptosPartes] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobanteCfdiRelacionadosCfdiRelacionado_ComprobanteCfdiRelacionadosId] ON [ComprobanteCfdiRelacionadosCfdiRelacionado] ([ComprobanteCfdiRelacionadosId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_Comprobantes_EmisorId] ON [Comprobantes] ([EmisorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_Comprobantes_ImpuestosId] ON [Comprobantes] ([ImpuestosId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_Comprobantes_InformacionGlobalId] ON [Comprobantes] ([InformacionGlobalId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_Comprobantes_ReceptorId] ON [Comprobantes] ([ReceptorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobantesCfdisRelacionados_ComprobanteId] ON [ComprobantesCfdisRelacionados] ([ComprobanteId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobantesConceptos_ACuentaTercerosId] ON [ComprobantesConceptos] ([ACuentaTercerosId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobantesConceptos_ComprobanteId] ON [ComprobantesConceptos] ([ComprobanteId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobantesConceptos_ImpuestosId] ON [ComprobantesConceptos] ([ImpuestosId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobantesConceptosCuentasPrediales_ComprobanteConceptoId] ON [ComprobantesConceptosCuentasPrediales] ([ComprobanteConceptoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobantesConceptosImpuestosRetenciones_ComprobanteConceptoImpuestosId] ON [ComprobantesConceptosImpuestosRetenciones] ([ComprobanteConceptoImpuestosId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobantesConceptosImpuestosTraslados_ComprobanteConceptoImpuestosId] ON [ComprobantesConceptosImpuestosTraslados] ([ComprobanteConceptoImpuestosId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobantesConceptosInformacionesAduaneras_ComprobanteConceptoId] ON [ComprobantesConceptosInformacionesAduaneras] ([ComprobanteConceptoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobantesConceptosPartes_ComprobanteConceptoId] ON [ComprobantesConceptosPartes] ([ComprobanteConceptoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobantesConceptosPartesInformacionesAduaneras_ComprobanteConceptoParteId] ON [ComprobantesConceptosPartesInformacionesAduaneras] ([ComprobanteConceptoParteId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobantesImpuestosRetenciones_ComprobanteImpuestosId] ON [ComprobantesImpuestosRetenciones] ([ComprobanteImpuestosId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    CREATE INDEX [IX_ComprobantesImpuestosTraslados_ComprobanteImpuestosId] ON [ComprobantesImpuestosTraslados] ([ComprobanteImpuestosId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801071857_entidadesCfdi40'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240801071857_entidadesCfdi40', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801203102_cambiosAsistenciaJorge'
)
BEGIN
    DECLARE @var20 sysname;
    SELECT @var20 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Asistencias]') AND [c].[name] = N'Horario');
    IF @var20 IS NOT NULL EXEC(N'ALTER TABLE [Asistencias] DROP CONSTRAINT [' + @var20 + '];');
    ALTER TABLE [Asistencias] DROP COLUMN [Horario];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801203102_cambiosAsistenciaJorge'
)
BEGIN
    DECLARE @var21 sysname;
    SELECT @var21 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Asistencias]') AND [c].[name] = N'NombreEmpleado');
    IF @var21 IS NOT NULL EXEC(N'ALTER TABLE [Asistencias] DROP CONSTRAINT [' + @var21 + '];');
    ALTER TABLE [Asistencias] DROP COLUMN [NombreEmpleado];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801203102_cambiosAsistenciaJorge'
)
BEGIN
    DECLARE @var22 sysname;
    SELECT @var22 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Asistencias]') AND [c].[name] = N'HorarioId');
    IF @var22 IS NOT NULL EXEC(N'ALTER TABLE [Asistencias] DROP CONSTRAINT [' + @var22 + '];');
    ALTER TABLE [Asistencias] ALTER COLUMN [HorarioId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801203102_cambiosAsistenciaJorge'
)
BEGIN
    ALTER TABLE [Asistencias] ADD [EmpleadoId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801203102_cambiosAsistenciaJorge'
)
BEGIN
    CREATE INDEX [IX_Asistencias_EmpleadoId] ON [Asistencias] ([EmpleadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801203102_cambiosAsistenciaJorge'
)
BEGIN
    CREATE INDEX [IX_Asistencias_HorarioId] ON [Asistencias] ([HorarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801203102_cambiosAsistenciaJorge'
)
BEGIN
    ALTER TABLE [Asistencias] ADD CONSTRAINT [FK_Asistencias_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801203102_cambiosAsistenciaJorge'
)
BEGIN
    ALTER TABLE [Asistencias] ADD CONSTRAINT [FK_Asistencias_Horarios_HorarioId] FOREIGN KEY ([HorarioId]) REFERENCES [Horarios] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240801203102_cambiosAsistenciaJorge'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240801203102_cambiosAsistenciaJorge', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    ALTER TABLE [Prefacturas] DROP CONSTRAINT [FK_Prefacturas_AspNetUsers_UsuarioAutorizadorId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    ALTER TABLE [Prefacturas] DROP CONSTRAINT [FK_Prefacturas_AspNetUsers_UsuarioFinalizadorId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    DROP INDEX [IX_Prefacturas_UsuarioAutorizadorId] ON [Prefacturas];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    DECLARE @var23 sysname;
    SELECT @var23 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Prefacturas]') AND [c].[name] = N'UsuarioAutorizadorId');
    IF @var23 IS NOT NULL EXEC(N'ALTER TABLE [Prefacturas] DROP CONSTRAINT [' + @var23 + '];');
    ALTER TABLE [Prefacturas] DROP COLUMN [UsuarioAutorizadorId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    EXEC sp_rename N'[Prefacturas].[UsuarioFinalizadorId]', N'UsuarioTimbradorId', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    EXEC sp_rename N'[Prefacturas].[IX_Prefacturas_UsuarioFinalizadorId]', N'IX_Prefacturas_UsuarioTimbradorId', N'INDEX';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    ALTER TABLE [Prefacturas] ADD [FechaHoraCreacion] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    ALTER TABLE [Prefacturas] ADD [FechaHoraTimbrado] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    ALTER TABLE [Prefacturas] ADD [RequiereAutorizacion] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    CREATE TABLE [AutorizacionesPrefactura] (
        [Id] int NOT NULL,
        [PrefacturaId] int NOT NULL,
        [UsuarioId] nvarchar(450) NOT NULL,
        [FechaHoraAutorizacion] datetime2 NULL,
        CONSTRAINT [PK_AutorizacionesPrefactura] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AutorizacionesPrefactura_AspNetUsers_UsuarioId] FOREIGN KEY ([UsuarioId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_AutorizacionesPrefactura_Prefacturas_PrefacturaId] FOREIGN KEY ([PrefacturaId]) REFERENCES [Prefacturas] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    EXEC(N'UPDATE [EstatusPrefactura] SET [Descripcion] = N''Timbrada''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    CREATE INDEX [IX_AutorizacionesPrefactura_PrefacturaId] ON [AutorizacionesPrefactura] ([PrefacturaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    CREATE INDEX [IX_AutorizacionesPrefactura_UsuarioId] ON [AutorizacionesPrefactura] ([UsuarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    ALTER TABLE [Prefacturas] ADD CONSTRAINT [FK_Prefacturas_AspNetUsers_UsuarioTimbradorId] FOREIGN KEY ([UsuarioTimbradorId]) REFERENCES [AspNetUsers] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808003231_cambiosPrefacturas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240808003231_cambiosPrefacturas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808234951_modificacionesPrefacturas'
)
BEGIN
    ALTER TABLE [AutorizacionesPrefactura] DROP CONSTRAINT [FK_AutorizacionesPrefactura_AspNetUsers_UsuarioId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808234951_modificacionesPrefacturas'
)
BEGIN
    ALTER TABLE [AutorizacionesPrefactura] DROP CONSTRAINT [FK_AutorizacionesPrefactura_Prefacturas_PrefacturaId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808234951_modificacionesPrefacturas'
)
BEGIN
    ALTER TABLE [AutorizacionesPrefactura] DROP CONSTRAINT [PK_AutorizacionesPrefactura];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808234951_modificacionesPrefacturas'
)
BEGIN
    EXEC sp_rename N'[AutorizacionesPrefactura]', N'AutorizacionesPrefacturas';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808234951_modificacionesPrefacturas'
)
BEGIN
    EXEC sp_rename N'[AutorizacionesPrefacturas].[IX_AutorizacionesPrefactura_UsuarioId]', N'IX_AutorizacionesPrefacturas_UsuarioId', N'INDEX';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808234951_modificacionesPrefacturas'
)
BEGIN
    EXEC sp_rename N'[AutorizacionesPrefacturas].[IX_AutorizacionesPrefactura_PrefacturaId]', N'IX_AutorizacionesPrefacturas_PrefacturaId', N'INDEX';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808234951_modificacionesPrefacturas'
)
BEGIN
    ALTER TABLE [AutorizacionesPrefacturas] ADD CONSTRAINT [PK_AutorizacionesPrefacturas] PRIMARY KEY ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808234951_modificacionesPrefacturas'
)
BEGIN
    ALTER TABLE [AutorizacionesPrefacturas] ADD CONSTRAINT [FK_AutorizacionesPrefacturas_AspNetUsers_UsuarioId] FOREIGN KEY ([UsuarioId]) REFERENCES [AspNetUsers] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808234951_modificacionesPrefacturas'
)
BEGIN
    ALTER TABLE [AutorizacionesPrefacturas] ADD CONSTRAINT [FK_AutorizacionesPrefacturas_Prefacturas_PrefacturaId] FOREIGN KEY ([PrefacturaId]) REFERENCES [Prefacturas] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808234951_modificacionesPrefacturas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240808234951_modificacionesPrefacturas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240814211108_cambiosPrefacturas2'
)
BEGIN
    DECLARE @var24 sysname;
    SELECT @var24 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'Fecha');
    IF @var24 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var24 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [Fecha] nvarchar(max) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240814211108_cambiosPrefacturas2'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240814211108_cambiosPrefacturas2', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240823223450_firmaElectronicaEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [PFESAT] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240823223450_firmaElectronicaEmpresas'
)
BEGIN
    DECLARE @var25 sysname;
    SELECT @var25 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Asistencias]') AND [c].[name] = N'Salida');
    IF @var25 IS NOT NULL EXEC(N'ALTER TABLE [Asistencias] DROP CONSTRAINT [' + @var25 + '];');
    ALTER TABLE [Asistencias] ALTER COLUMN [Salida] time NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240823223450_firmaElectronicaEmpresas'
)
BEGIN
    DECLARE @var26 sysname;
    SELECT @var26 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Asistencias]') AND [c].[name] = N'ResultadoS');
    IF @var26 IS NOT NULL EXEC(N'ALTER TABLE [Asistencias] DROP CONSTRAINT [' + @var26 + '];');
    ALTER TABLE [Asistencias] ALTER COLUMN [ResultadoS] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240823223450_firmaElectronicaEmpresas'
)
BEGIN
    DECLARE @var27 sysname;
    SELECT @var27 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Asistencias]') AND [c].[name] = N'ResultadoE');
    IF @var27 IS NOT NULL EXEC(N'ALTER TABLE [Asistencias] DROP CONSTRAINT [' + @var27 + '];');
    ALTER TABLE [Asistencias] ALTER COLUMN [ResultadoE] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240823223450_firmaElectronicaEmpresas'
)
BEGIN
    DECLARE @var28 sysname;
    SELECT @var28 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Asistencias]') AND [c].[name] = N'Fecha');
    IF @var28 IS NOT NULL EXEC(N'ALTER TABLE [Asistencias] DROP CONSTRAINT [' + @var28 + '];');
    ALTER TABLE [Asistencias] ALTER COLUMN [Fecha] date NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240823223450_firmaElectronicaEmpresas'
)
BEGIN
    DECLARE @var29 sysname;
    SELECT @var29 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Asistencias]') AND [c].[name] = N'Dia');
    IF @var29 IS NOT NULL EXEC(N'ALTER TABLE [Asistencias] DROP CONSTRAINT [' + @var29 + '];');
    ALTER TABLE [Asistencias] ALTER COLUMN [Dia] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240823223450_firmaElectronicaEmpresas'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivoEmpresa]'))
        SET IDENTITY_INSERT [TipoArchivoEmpresa] ON;
    EXEC(N'INSERT INTO [TipoArchivoEmpresa] ([Id], [Description])
    VALUES (6, N''CER''),
    (7, N''KEY''),
    (8, N''Logo'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivoEmpresa]'))
        SET IDENTITY_INSERT [TipoArchivoEmpresa] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240823223450_firmaElectronicaEmpresas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240823223450_firmaElectronicaEmpresas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var30 sysname;
    SELECT @var30 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ComprobantesReceptores]') AND [c].[name] = N'UsoCFDI');
    IF @var30 IS NOT NULL EXEC(N'ALTER TABLE [ComprobantesReceptores] DROP CONSTRAINT [' + @var30 + '];');
    ALTER TABLE [ComprobantesReceptores] ALTER COLUMN [UsoCFDI] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var31 sysname;
    SELECT @var31 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ComprobantesReceptores]') AND [c].[name] = N'Rfc');
    IF @var31 IS NOT NULL EXEC(N'ALTER TABLE [ComprobantesReceptores] DROP CONSTRAINT [' + @var31 + '];');
    ALTER TABLE [ComprobantesReceptores] ALTER COLUMN [Rfc] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var32 sysname;
    SELECT @var32 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ComprobantesReceptores]') AND [c].[name] = N'ResidenciaFiscal');
    IF @var32 IS NOT NULL EXEC(N'ALTER TABLE [ComprobantesReceptores] DROP CONSTRAINT [' + @var32 + '];');
    ALTER TABLE [ComprobantesReceptores] ALTER COLUMN [ResidenciaFiscal] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var33 sysname;
    SELECT @var33 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ComprobantesReceptores]') AND [c].[name] = N'RegimenFiscalReceptor');
    IF @var33 IS NOT NULL EXEC(N'ALTER TABLE [ComprobantesReceptores] DROP CONSTRAINT [' + @var33 + '];');
    ALTER TABLE [ComprobantesReceptores] ALTER COLUMN [RegimenFiscalReceptor] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var34 sysname;
    SELECT @var34 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ComprobantesReceptores]') AND [c].[name] = N'NumRegIdTrib');
    IF @var34 IS NOT NULL EXEC(N'ALTER TABLE [ComprobantesReceptores] DROP CONSTRAINT [' + @var34 + '];');
    ALTER TABLE [ComprobantesReceptores] ALTER COLUMN [NumRegIdTrib] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var35 sysname;
    SELECT @var35 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ComprobantesReceptores]') AND [c].[name] = N'Nombre');
    IF @var35 IS NOT NULL EXEC(N'ALTER TABLE [ComprobantesReceptores] DROP CONSTRAINT [' + @var35 + '];');
    ALTER TABLE [ComprobantesReceptores] ALTER COLUMN [Nombre] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var36 sysname;
    SELECT @var36 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ComprobantesReceptores]') AND [c].[name] = N'DomicilioFiscalReceptor');
    IF @var36 IS NOT NULL EXEC(N'ALTER TABLE [ComprobantesReceptores] DROP CONSTRAINT [' + @var36 + '];');
    ALTER TABLE [ComprobantesReceptores] ALTER COLUMN [DomicilioFiscalReceptor] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var37 sysname;
    SELECT @var37 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ComprobantesEmisores]') AND [c].[name] = N'Rfc');
    IF @var37 IS NOT NULL EXEC(N'ALTER TABLE [ComprobantesEmisores] DROP CONSTRAINT [' + @var37 + '];');
    ALTER TABLE [ComprobantesEmisores] ALTER COLUMN [Rfc] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var38 sysname;
    SELECT @var38 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ComprobantesEmisores]') AND [c].[name] = N'RegimenFiscal');
    IF @var38 IS NOT NULL EXEC(N'ALTER TABLE [ComprobantesEmisores] DROP CONSTRAINT [' + @var38 + '];');
    ALTER TABLE [ComprobantesEmisores] ALTER COLUMN [RegimenFiscal] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var39 sysname;
    SELECT @var39 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ComprobantesEmisores]') AND [c].[name] = N'Nombre');
    IF @var39 IS NOT NULL EXEC(N'ALTER TABLE [ComprobantesEmisores] DROP CONSTRAINT [' + @var39 + '];');
    ALTER TABLE [ComprobantesEmisores] ALTER COLUMN [Nombre] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var40 sysname;
    SELECT @var40 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ComprobantesEmisores]') AND [c].[name] = N'FacAtrAdquirente');
    IF @var40 IS NOT NULL EXEC(N'ALTER TABLE [ComprobantesEmisores] DROP CONSTRAINT [' + @var40 + '];');
    ALTER TABLE [ComprobantesEmisores] ALTER COLUMN [FacAtrAdquirente] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var41 sysname;
    SELECT @var41 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ComprobantesConceptos]') AND [c].[name] = N'Unidad');
    IF @var41 IS NOT NULL EXEC(N'ALTER TABLE [ComprobantesConceptos] DROP CONSTRAINT [' + @var41 + '];');
    ALTER TABLE [ComprobantesConceptos] ALTER COLUMN [Unidad] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var42 sysname;
    SELECT @var42 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'TipoDeComprobante');
    IF @var42 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var42 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [TipoDeComprobante] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var43 sysname;
    SELECT @var43 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'Serie');
    IF @var43 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var43 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [Serie] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var44 sysname;
    SELECT @var44 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'Sello');
    IF @var44 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var44 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [Sello] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var45 sysname;
    SELECT @var45 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'NoCertificado');
    IF @var45 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var45 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [NoCertificado] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var46 sysname;
    SELECT @var46 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'Moneda');
    IF @var46 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var46 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [Moneda] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var47 sysname;
    SELECT @var47 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'MetodoPago');
    IF @var47 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var47 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [MetodoPago] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var48 sysname;
    SELECT @var48 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'LugarExpedicion');
    IF @var48 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var48 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [LugarExpedicion] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var49 sysname;
    SELECT @var49 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'FormaPago');
    IF @var49 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var49 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [FormaPago] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var50 sysname;
    SELECT @var50 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'Folio');
    IF @var50 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var50 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [Folio] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var51 sysname;
    SELECT @var51 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'Fecha');
    IF @var51 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var51 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [Fecha] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var52 sysname;
    SELECT @var52 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'Exportacion');
    IF @var52 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var52 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [Exportacion] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var53 sysname;
    SELECT @var53 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'Confirmacion');
    IF @var53 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var53 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [Confirmacion] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var54 sysname;
    SELECT @var54 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'CondicionesDePago');
    IF @var54 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var54 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [CondicionesDePago] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    DECLARE @var55 sysname;
    SELECT @var55 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'Certificado');
    IF @var55 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var55 + '];');
    ALTER TABLE [Comprobantes] ALTER COLUMN [Certificado] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240827231839_modificacionesComprobantes'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240827231839_modificacionesComprobantes', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    ALTER TABLE [Asistencias] DROP CONSTRAINT [FK_Asistencias_Horarios_HorarioId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    DROP INDEX [IX_Asistencias_HorarioId] ON [Asistencias];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    DECLARE @var56 sysname;
    SELECT @var56 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Horarios]') AND [c].[name] = N'Entrada');
    IF @var56 IS NOT NULL EXEC(N'ALTER TABLE [Horarios] DROP CONSTRAINT [' + @var56 + '];');
    ALTER TABLE [Horarios] DROP COLUMN [Entrada];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    DECLARE @var57 sysname;
    SELECT @var57 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Horarios]') AND [c].[name] = N'Salida');
    IF @var57 IS NOT NULL EXEC(N'ALTER TABLE [Horarios] DROP CONSTRAINT [' + @var57 + '];');
    ALTER TABLE [Horarios] DROP COLUMN [Salida];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    DECLARE @var58 sysname;
    SELECT @var58 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Horarios]') AND [c].[name] = N'ToleranciaEntrada');
    IF @var58 IS NOT NULL EXEC(N'ALTER TABLE [Horarios] DROP CONSTRAINT [' + @var58 + '];');
    ALTER TABLE [Horarios] DROP COLUMN [ToleranciaEntrada];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    DECLARE @var59 sysname;
    SELECT @var59 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Horarios]') AND [c].[name] = N'ToleranciaFalta');
    IF @var59 IS NOT NULL EXEC(N'ALTER TABLE [Horarios] DROP CONSTRAINT [' + @var59 + '];');
    ALTER TABLE [Horarios] DROP COLUMN [ToleranciaFalta];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    DECLARE @var60 sysname;
    SELECT @var60 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Horarios]') AND [c].[name] = N'ToleranciaSalida');
    IF @var60 IS NOT NULL EXEC(N'ALTER TABLE [Horarios] DROP CONSTRAINT [' + @var60 + '];');
    ALTER TABLE [Horarios] DROP COLUMN [ToleranciaSalida];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    DECLARE @var61 sysname;
    SELECT @var61 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Asistencias]') AND [c].[name] = N'HorarioId');
    IF @var61 IS NOT NULL EXEC(N'ALTER TABLE [Asistencias] DROP CONSTRAINT [' + @var61 + '];');
    ALTER TABLE [Asistencias] DROP COLUMN [HorarioId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    EXEC sp_rename N'[Horarios].[NombreHorario]', N'Descripcion', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    ALTER TABLE [Empleados] ADD [HorarioId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    CREATE TABLE [HorariosDetalles] (
        [Id] int NOT NULL,
        [HorarioId] int NOT NULL,
        [NumeroDiaSemana] int NOT NULL,
        [Entrada] time NOT NULL,
        [ToleranciaEntrada] time NOT NULL,
        [ToleranciaFalta] time NOT NULL,
        [Salida] time NOT NULL,
        [ToleranciaSalida] time NOT NULL,
        CONSTRAINT [PK_HorariosDetalles] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_HorariosDetalles_Horarios_HorarioId] FOREIGN KEY ([HorarioId]) REFERENCES [Horarios] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    CREATE INDEX [IX_Empleados_HorarioId] ON [Empleados] ([HorarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    CREATE INDEX [IX_HorariosDetalles_HorarioId] ON [HorariosDetalles] ([HorarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    ALTER TABLE [Empleados] ADD CONSTRAINT [FK_Empleados_Horarios_HorarioId] FOREIGN KEY ([HorarioId]) REFERENCES [Horarios] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240828235314_modificacionesHorariosAsistencias'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240828235314_modificacionesHorariosAsistencias', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240829001010_camposDiasActivosHorarios'
)
BEGIN
    ALTER TABLE [HorariosDetalles] ADD [Activado] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240829001010_camposDiasActivosHorarios'
)
BEGIN
    ALTER TABLE [Horarios] ADD [Deshabilitado] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240829001010_camposDiasActivosHorarios'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240829001010_camposDiasActivosHorarios', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240829152748_switchCalcularAsistenciaEmpleado'
)
BEGIN
    ALTER TABLE [Empleados] ADD [CalcularAsistencia] bit NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240829152748_switchCalcularAsistenciaEmpleado'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240829152748_switchCalcularAsistenciaEmpleado', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240918212553_cambiosModulos'
)
BEGIN
    ALTER TABLE [Comprobantes] ADD [Conciliado] bit NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240918212553_cambiosModulos'
)
BEGIN
    ALTER TABLE [Comprobantes] ADD [UUID] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240918212553_cambiosModulos'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Deshabilitado', N'Nombre', N'NombreNormalizado') AND [object_id] = OBJECT_ID(N'[Modulos]'))
        SET IDENTITY_INSERT [Modulos] ON;
    EXEC(N'INSERT INTO [Modulos] ([Id], [Categoria], [Deshabilitado], [Nombre], [NombreNormalizado])
    VALUES (18, N''erp'', 0, N''Activos Fijos'', N''activosfijos''),
    (19, N''erp'', 0, N''Conciliaciones'', N''conciliaciones''),
    (20, N''erp'', 0, N''Administrador de Comprobantes'', N''administradordecomprobantes'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Deshabilitado', N'Nombre', N'NombreNormalizado') AND [object_id] = OBJECT_ID(N'[Modulos]'))
        SET IDENTITY_INSERT [Modulos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240918212553_cambiosModulos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240918212553_cambiosModulos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE TABLE [Bancos] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(max) NOT NULL,
        [Deshabilitado] bit NOT NULL,
        CONSTRAINT [PK_Bancos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE TABLE [Clientes] (
        [Id] int NOT NULL,
        [RegimenFiscalId] int NOT NULL,
        [UsoCFDIId] int NOT NULL,
        [RazonSocial] nvarchar(max) NOT NULL,
        [RFC] nvarchar(max) NOT NULL,
        [DomicilioFiscal] nvarchar(max) NULL,
        [ResidenciaFiscal] nvarchar(max) NULL,
        [Telefono] nvarchar(max) NULL,
        [Correo] nvarchar(max) NULL,
        [Deshabilitado] bit NOT NULL,
        CONSTRAINT [PK_Clientes] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Clientes_RegimenesFiscales_RegimenFiscalId] FOREIGN KEY ([RegimenFiscalId]) REFERENCES [RegimenesFiscales] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_Clientes_UsosCFDI_UsoCFDIId] FOREIGN KEY ([UsoCFDIId]) REFERENCES [UsosCFDI] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE TABLE [Conciliaciones] (
        [Id] int NOT NULL,
        [Fecha] datetime2 NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Total] decimal(24,6) NULL,
        [BancoId] int NOT NULL,
        [ClienteId] int NOT NULL,
        [EmpresaId] int NOT NULL,
        [UsuarioCreadorId] int NOT NULL,
        [AppUserCId] nvarchar(450) NULL,
        [UsuarioModificadorId] int NOT NULL,
        [AppUserMId] nvarchar(450) NULL,
        [Deshabilitado] bit NOT NULL,
        CONSTRAINT [PK_Conciliaciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Conciliaciones_AspNetUsers_AppUserCId] FOREIGN KEY ([AppUserCId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_Conciliaciones_AspNetUsers_AppUserMId] FOREIGN KEY ([AppUserMId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_Conciliaciones_Bancos_BancoId] FOREIGN KEY ([BancoId]) REFERENCES [Bancos] ([Id]),
        CONSTRAINT [FK_Conciliaciones_Clientes_ClienteId] FOREIGN KEY ([ClienteId]) REFERENCES [Clientes] ([Id]),
        CONSTRAINT [FK_Conciliaciones_Empresas_EmpresaId] FOREIGN KEY ([EmpresaId]) REFERENCES [Empresas] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE TABLE [ConciliacionesDetalles] (
        [Id] int NOT NULL,
        [ConciliacionId] int NULL,
        CONSTRAINT [PK_ConciliacionesDetalles] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ConciliacionesDetalles_Conciliaciones_ConciliacionId] FOREIGN KEY ([ConciliacionId]) REFERENCES [Conciliaciones] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE TABLE [MovimientosBancarios] (
        [Id] int NOT NULL,
        [Fecha] datetime2 NULL,
        [Descripcion] nvarchar(max) NULL,
        [Importe] decimal(24,6) NULL,
        [Conciliado] bit NOT NULL,
        [ConciliacionId] int NULL,
        CONSTRAINT [PK_MovimientosBancarios] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_MovimientosBancarios_Conciliaciones_ConciliacionId] FOREIGN KEY ([ConciliacionId]) REFERENCES [Conciliaciones] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE TABLE [ConciliacionesDetallesComprobantes] (
        [Id] int NOT NULL,
        [ConciliacionDetalleId] int NULL,
        [ComprobanteId] int NULL,
        CONSTRAINT [PK_ConciliacionesDetallesComprobantes] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ConciliacionesDetallesComprobantes_Comprobantes_ComprobanteId] FOREIGN KEY ([ComprobanteId]) REFERENCES [Comprobantes] ([Id]),
        CONSTRAINT [FK_ConciliacionesDetallesComprobantes_ConciliacionesDetalles_ConciliacionDetalleId] FOREIGN KEY ([ConciliacionDetalleId]) REFERENCES [ConciliacionesDetalles] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE TABLE [ConciliacionesDetallesMovimientos] (
        [Id] int NOT NULL,
        [ConciliacionDetalleId] int NULL,
        [MovimientoBancarioId] int NULL,
        CONSTRAINT [PK_ConciliacionesDetallesMovimientos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ConciliacionesDetallesMovimientos_ConciliacionesDetalles_ConciliacionDetalleId] FOREIGN KEY ([ConciliacionDetalleId]) REFERENCES [ConciliacionesDetalles] ([Id]),
        CONSTRAINT [FK_ConciliacionesDetallesMovimientos_MovimientosBancarios_MovimientoBancarioId] FOREIGN KEY ([MovimientoBancarioId]) REFERENCES [MovimientosBancarios] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE INDEX [IX_Clientes_RegimenFiscalId] ON [Clientes] ([RegimenFiscalId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE INDEX [IX_Clientes_UsoCFDIId] ON [Clientes] ([UsoCFDIId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE INDEX [IX_Conciliaciones_AppUserCId] ON [Conciliaciones] ([AppUserCId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE INDEX [IX_Conciliaciones_AppUserMId] ON [Conciliaciones] ([AppUserMId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE INDEX [IX_Conciliaciones_BancoId] ON [Conciliaciones] ([BancoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE INDEX [IX_Conciliaciones_ClienteId] ON [Conciliaciones] ([ClienteId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE INDEX [IX_Conciliaciones_EmpresaId] ON [Conciliaciones] ([EmpresaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE INDEX [IX_ConciliacionesDetalles_ConciliacionId] ON [ConciliacionesDetalles] ([ConciliacionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [IX_ConciliacionesDetallesComprobantes_ComprobanteId] ON [ConciliacionesDetallesComprobantes] ([ComprobanteId]) WHERE [ComprobanteId] IS NOT NULL');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE INDEX [IX_ConciliacionesDetallesComprobantes_ConciliacionDetalleId] ON [ConciliacionesDetallesComprobantes] ([ConciliacionDetalleId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE INDEX [IX_ConciliacionesDetallesMovimientos_ConciliacionDetalleId] ON [ConciliacionesDetallesMovimientos] ([ConciliacionDetalleId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [IX_ConciliacionesDetallesMovimientos_MovimientoBancarioId] ON [ConciliacionesDetallesMovimientos] ([MovimientoBancarioId]) WHERE [MovimientoBancarioId] IS NOT NULL');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    CREATE INDEX [IX_MovimientosBancarios_ConciliacionId] ON [MovimientosBancarios] ([ConciliacionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920174224_conciliaciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240920174224_conciliaciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920180349_registrosBancos'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Deshabilitado', N'Nombre') AND [object_id] = OBJECT_ID(N'[Bancos]'))
        SET IDENTITY_INSERT [Bancos] ON;
    EXEC(N'INSERT INTO [Bancos] ([Id], [Deshabilitado], [Nombre])
    VALUES (1, CAST(0 AS bit), N''Alquimia''),
    (2, CAST(0 AS bit), N''Afirme''),
    (3, CAST(0 AS bit), N''Azteca''),
    (4, CAST(0 AS bit), N''American Express''),
    (5, CAST(0 AS bit), N''Bancomer''),
    (6, CAST(0 AS bit), N''Bancoppel''),
    (7, CAST(0 AS bit), N''Banorte''),
    (8, CAST(0 AS bit), N''Banregio''),
    (9, CAST(0 AS bit), N''Bajio''),
    (10, CAST(0 AS bit), N''Base''),
    (11, CAST(0 AS bit), N''Bx''),
    (12, CAST(0 AS bit), N''Cibanco''),
    (13, CAST(0 AS bit), N''Citibanamex''),
    (14, CAST(0 AS bit), N''Fortuna''),
    (15, CAST(0 AS bit), N''HSBC''),
    (16, CAST(0 AS bit), N''Inbursa''),
    (17, CAST(0 AS bit), N''Intercam''),
    (18, CAST(0 AS bit), N''Invex''),
    (19, CAST(0 AS bit), N''Jeeves''),
    (20, CAST(0 AS bit), N''Konfio''),
    (21, CAST(0 AS bit), N''Mercado Pago''),
    (22, CAST(0 AS bit), N''Mifel''),
    (23, CAST(0 AS bit), N''Monex''),
    (24, CAST(0 AS bit), N''Multiva''),
    (25, CAST(0 AS bit), N''Santander''),
    (26, CAST(0 AS bit), N''Scotiabank'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Deshabilitado', N'Nombre') AND [object_id] = OBJECT_ID(N'[Bancos]'))
        SET IDENTITY_INSERT [Bancos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240920180349_registrosBancos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240920180349_registrosBancos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240924162853_hojaMembretadaEmpresas'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivoEmpresa]'))
        SET IDENTITY_INSERT [TipoArchivoEmpresa] ON;
    EXEC(N'INSERT INTO [TipoArchivoEmpresa] ([Id], [Description])
    VALUES (9, N''HojaMembretada'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivoEmpresa]'))
        SET IDENTITY_INSERT [TipoArchivoEmpresa] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240924162853_hojaMembretadaEmpresas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240924162853_hojaMembretadaEmpresas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    DECLARE @var62 sysname;
    SELECT @var62 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Comprobantes]') AND [c].[name] = N'UUID');
    IF @var62 IS NOT NULL EXEC(N'ALTER TABLE [Comprobantes] DROP CONSTRAINT [' + @var62 + '];');
    ALTER TABLE [Comprobantes] DROP COLUMN [UUID];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    ALTER TABLE [Comprobantes] ADD [ComplementoId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE TABLE [ComprobantesAddendas] (
        [Id] int NOT NULL IDENTITY,
        CONSTRAINT [PK_ComprobantesAddendas] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE TABLE [ComprobantesConceptosComplementosConceptos] (
        [Id] int NOT NULL IDENTITY,
        CONSTRAINT [PK_ComprobantesConceptosComplementosConceptos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE TABLE [NominasDeduccionesDeducciones] (
        [Id] int NOT NULL IDENTITY,
        [Clave] nvarchar(max) NULL,
        [Concepto] nvarchar(max) NULL,
        [Importe] decimal(18,6) NOT NULL,
        [TipoDeduccion] tinyint NOT NULL,
        CONSTRAINT [PK_NominasDeduccionesDeducciones] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE TABLE [NominasPercepcionePercepciones] (
        [Id] int NOT NULL IDENTITY,
        [Clave] nvarchar(max) NULL,
        [Concepto] nvarchar(max) NULL,
        [ImporteExento] decimal(18,6) NOT NULL,
        [ImporteGravado] decimal(18,6) NOT NULL,
        [TipoPercepcion] tinyint NOT NULL,
        CONSTRAINT [PK_NominasPercepcionePercepciones] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE TABLE [NominasReceptores] (
        [Id] int NOT NULL IDENTITY,
        [ClaveEntFed] nvarchar(max) NULL,
        [Curp] nvarchar(max) NULL,
        [NumEmpleado] nvarchar(max) NULL,
        [PeriodicidadPago] tinyint NOT NULL,
        [TipoContrato] tinyint NOT NULL,
        [TipoJornada] tinyint NOT NULL,
        [TipoRegimen] tinyint NOT NULL,
        CONSTRAINT [PK_NominasReceptores] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE TABLE [TimbresFiscalesDigitales] (
        [Id] int NOT NULL IDENTITY,
        [FechaTimbrado] datetime2 NOT NULL,
        [NoCertificadoSAT] decimal(20,0) NOT NULL,
        [RfcProvCertif] nvarchar(max) NULL,
        [SelloCFD] nvarchar(max) NULL,
        [SelloSAT] nvarchar(max) NULL,
        [UUID] nvarchar(max) NULL,
        [Version] decimal(18,6) NOT NULL,
        CONSTRAINT [PK_TimbresFiscalesDigitales] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE TABLE [NominasDeducciones] (
        [Id] int NOT NULL IDENTITY,
        [DeduccionId] int NULL,
        [TotalImpuestosRetenidos] decimal(18,6) NOT NULL,
        [TotalOtrasDeducciones] decimal(18,6) NOT NULL,
        CONSTRAINT [PK_NominasDeducciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NominasDeducciones_NominasDeduccionesDeducciones_DeduccionId] FOREIGN KEY ([DeduccionId]) REFERENCES [NominasDeduccionesDeducciones] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE TABLE [NominasPercepciones] (
        [Id] int NOT NULL IDENTITY,
        [PercepcionId] int NULL,
        [TotalExento] decimal(18,6) NOT NULL,
        [TotalGravado] decimal(18,6) NOT NULL,
        [TotalSueldos] decimal(18,6) NOT NULL,
        CONSTRAINT [PK_NominasPercepciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NominasPercepciones_NominasPercepcionePercepciones_PercepcionId] FOREIGN KEY ([PercepcionId]) REFERENCES [NominasPercepcionePercepciones] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE TABLE [Nominas] (
        [Id] int NOT NULL IDENTITY,
        [ReceptorId] int NULL,
        [PercepcionesId] int NULL,
        [DeduccionesId] int NULL,
        [Version] decimal(18,6) NOT NULL,
        [TipoNomina] nvarchar(max) NULL,
        [FechaPago] datetime2 NOT NULL,
        [FechaInicialPago] datetime2 NOT NULL,
        [FechaFinalPago] datetime2 NOT NULL,
        [NumDiasPagados] decimal(18,6) NOT NULL,
        [TotalPercepciones] decimal(18,6) NOT NULL,
        [TotalDeducciones] decimal(18,6) NOT NULL,
        CONSTRAINT [PK_Nominas] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Nominas_NominasDeducciones_DeduccionesId] FOREIGN KEY ([DeduccionesId]) REFERENCES [NominasDeducciones] ([Id]),
        CONSTRAINT [FK_Nominas_NominasPercepciones_PercepcionesId] FOREIGN KEY ([PercepcionesId]) REFERENCES [NominasPercepciones] ([Id]),
        CONSTRAINT [FK_Nominas_NominasReceptores_ReceptorId] FOREIGN KEY ([ReceptorId]) REFERENCES [NominasReceptores] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE TABLE [ComprobantesComplementos] (
        [Id] int NOT NULL IDENTITY,
        [NominaId] int NULL,
        [TimbreFiscalDigitalId] int NULL,
        CONSTRAINT [PK_ComprobantesComplementos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComprobantesComplementos_Nominas_NominaId] FOREIGN KEY ([NominaId]) REFERENCES [Nominas] ([Id]),
        CONSTRAINT [FK_ComprobantesComplementos_TimbresFiscalesDigitales_TimbreFiscalDigitalId] FOREIGN KEY ([TimbreFiscalDigitalId]) REFERENCES [TimbresFiscalesDigitales] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE INDEX [IX_Comprobantes_ComplementoId] ON [Comprobantes] ([ComplementoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE INDEX [IX_ComprobantesComplementos_NominaId] ON [ComprobantesComplementos] ([NominaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE INDEX [IX_ComprobantesComplementos_TimbreFiscalDigitalId] ON [ComprobantesComplementos] ([TimbreFiscalDigitalId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE INDEX [IX_Nominas_DeduccionesId] ON [Nominas] ([DeduccionesId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE INDEX [IX_Nominas_PercepcionesId] ON [Nominas] ([PercepcionesId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE INDEX [IX_Nominas_ReceptorId] ON [Nominas] ([ReceptorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE INDEX [IX_NominasDeducciones_DeduccionId] ON [NominasDeducciones] ([DeduccionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    CREATE INDEX [IX_NominasPercepciones_PercepcionId] ON [NominasPercepciones] ([PercepcionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    ALTER TABLE [Comprobantes] ADD CONSTRAINT [FK_Comprobantes_ComprobantesComplementos_ComplementoId] FOREIGN KEY ([ComplementoId]) REFERENCES [ComprobantesComplementos] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241014174602_ComprobantesFiscalesUpdate'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241014174602_ComprobantesFiscalesUpdate', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015161512_UpdateConciliacionesJorge'
)
BEGIN
    DECLARE @var63 sysname;
    SELECT @var63 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Conciliaciones]') AND [c].[name] = N'UsuarioModificadorId');
    IF @var63 IS NOT NULL EXEC(N'ALTER TABLE [Conciliaciones] DROP CONSTRAINT [' + @var63 + '];');
    ALTER TABLE [Conciliaciones] ALTER COLUMN [UsuarioModificadorId] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015161512_UpdateConciliacionesJorge'
)
BEGIN
    DECLARE @var64 sysname;
    SELECT @var64 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Conciliaciones]') AND [c].[name] = N'UsuarioCreadorId');
    IF @var64 IS NOT NULL EXEC(N'ALTER TABLE [Conciliaciones] DROP CONSTRAINT [' + @var64 + '];');
    ALTER TABLE [Conciliaciones] ALTER COLUMN [UsuarioCreadorId] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015161512_UpdateConciliacionesJorge'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241015161512_UpdateConciliacionesJorge', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    ALTER TABLE [Conciliaciones] DROP CONSTRAINT [FK_Conciliaciones_AspNetUsers_AppUserCId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    ALTER TABLE [Conciliaciones] DROP CONSTRAINT [FK_Conciliaciones_AspNetUsers_AppUserMId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    DROP INDEX [IX_Conciliaciones_AppUserCId] ON [Conciliaciones];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    DROP INDEX [IX_Conciliaciones_AppUserMId] ON [Conciliaciones];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    DECLARE @var65 sysname;
    SELECT @var65 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Conciliaciones]') AND [c].[name] = N'AppUserCId');
    IF @var65 IS NOT NULL EXEC(N'ALTER TABLE [Conciliaciones] DROP CONSTRAINT [' + @var65 + '];');
    ALTER TABLE [Conciliaciones] DROP COLUMN [AppUserCId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    DECLARE @var66 sysname;
    SELECT @var66 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Conciliaciones]') AND [c].[name] = N'AppUserMId');
    IF @var66 IS NOT NULL EXEC(N'ALTER TABLE [Conciliaciones] DROP CONSTRAINT [' + @var66 + '];');
    ALTER TABLE [Conciliaciones] DROP COLUMN [AppUserMId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    DECLARE @var67 sysname;
    SELECT @var67 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Conciliaciones]') AND [c].[name] = N'UsuarioModificadorId');
    IF @var67 IS NOT NULL EXEC(N'ALTER TABLE [Conciliaciones] DROP CONSTRAINT [' + @var67 + '];');
    ALTER TABLE [Conciliaciones] ALTER COLUMN [UsuarioModificadorId] nvarchar(450) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    DECLARE @var68 sysname;
    SELECT @var68 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Conciliaciones]') AND [c].[name] = N'UsuarioCreadorId');
    IF @var68 IS NOT NULL EXEC(N'ALTER TABLE [Conciliaciones] DROP CONSTRAINT [' + @var68 + '];');
    ALTER TABLE [Conciliaciones] ALTER COLUMN [UsuarioCreadorId] nvarchar(450) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    CREATE INDEX [IX_Conciliaciones_UsuarioCreadorId] ON [Conciliaciones] ([UsuarioCreadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    CREATE INDEX [IX_Conciliaciones_UsuarioModificadorId] ON [Conciliaciones] ([UsuarioModificadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    ALTER TABLE [Conciliaciones] ADD CONSTRAINT [FK_Conciliaciones_AspNetUsers_UsuarioCreadorId] FOREIGN KEY ([UsuarioCreadorId]) REFERENCES [AspNetUsers] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    ALTER TABLE [Conciliaciones] ADD CONSTRAINT [FK_Conciliaciones_AspNetUsers_UsuarioModificadorId] FOREIGN KEY ([UsuarioModificadorId]) REFERENCES [AspNetUsers] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241015163254_usuarioCreadorModificadorConciliaciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241015163254_usuarioCreadorModificadorConciliaciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241016185214_campoComprobanteCancelado'
)
BEGIN
    ALTER TABLE [Comprobantes] ADD [Cancelado] bit NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241016185214_campoComprobanteCancelado'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241016185214_campoComprobanteCancelado', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017150132_columnaClienteCuentaContable'
)
BEGIN
    ALTER TABLE [Clientes] ADD [CuentaContable] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017150132_columnaClienteCuentaContable'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241017150132_columnaClienteCuentaContable', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017210647_catalogoCuentas'
)
BEGIN
    CREATE TABLE [CuentaContableSubtipos] (
        [Id] int NOT NULL IDENTITY,
        [Clave] nvarchar(max) NULL,
        [Descripcion] nvarchar(max) NULL,
        CONSTRAINT [PK_CuentaContableSubtipos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017210647_catalogoCuentas'
)
BEGIN
    CREATE TABLE [CuentaContableTipos] (
        [Id] int NOT NULL IDENTITY,
        [Clave] nvarchar(max) NULL,
        [Descripcion] nvarchar(max) NULL,
        CONSTRAINT [PK_CuentaContableTipos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017210647_catalogoCuentas'
)
BEGIN
    CREATE TABLE [CuentasContables] (
        [Id] int NOT NULL IDENTITY,
        [Cuenta] nvarchar(max) NULL,
        [Nombre] nvarchar(max) NULL,
        [RFC] nvarchar(max) NULL,
        [EmpresaId] int NULL,
        [TipoId] int NULL,
        [SubtipoId] int NULL,
        CONSTRAINT [PK_CuentasContables] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_CuentasContables_CuentaContableSubtipos_SubtipoId] FOREIGN KEY ([SubtipoId]) REFERENCES [CuentaContableSubtipos] ([Id]),
        CONSTRAINT [FK_CuentasContables_CuentaContableTipos_TipoId] FOREIGN KEY ([TipoId]) REFERENCES [CuentaContableTipos] ([Id]),
        CONSTRAINT [FK_CuentasContables_Empresas_EmpresaId] FOREIGN KEY ([EmpresaId]) REFERENCES [Empresas] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017210647_catalogoCuentas'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Clave', N'Descripcion') AND [object_id] = OBJECT_ID(N'[CuentaContableSubtipos]'))
        SET IDENTITY_INSERT [CuentaContableSubtipos] ON;
    EXEC(N'INSERT INTO [CuentaContableSubtipos] ([Id], [Clave], [Descripcion])
    VALUES (1, N''C'', N''Cliente''),
    (2, N''G'', N''Gasto''),
    (3, N''I'', N''IVA''),
    (4, N''P'', N''Proveedor'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Clave', N'Descripcion') AND [object_id] = OBJECT_ID(N'[CuentaContableSubtipos]'))
        SET IDENTITY_INSERT [CuentaContableSubtipos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017210647_catalogoCuentas'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Clave', N'Descripcion') AND [object_id] = OBJECT_ID(N'[CuentaContableTipos]'))
        SET IDENTITY_INSERT [CuentaContableTipos] ON;
    EXEC(N'INSERT INTO [CuentaContableTipos] ([Id], [Clave], [Descripcion])
    VALUES (1, N''E'', N''Egreso''),
    (2, N''I'', N''Ingreso'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Clave', N'Descripcion') AND [object_id] = OBJECT_ID(N'[CuentaContableTipos]'))
        SET IDENTITY_INSERT [CuentaContableTipos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017210647_catalogoCuentas'
)
BEGIN
    CREATE INDEX [IX_CuentasContables_EmpresaId] ON [CuentasContables] ([EmpresaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017210647_catalogoCuentas'
)
BEGIN
    CREATE INDEX [IX_CuentasContables_SubtipoId] ON [CuentasContables] ([SubtipoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017210647_catalogoCuentas'
)
BEGIN
    CREATE INDEX [IX_CuentasContables_TipoId] ON [CuentasContables] ([TipoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017210647_catalogoCuentas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241017210647_catalogoCuentas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017223949_cuentasContablesSubtiposAdded'
)
BEGIN
    EXEC(N'UPDATE [CuentaContableSubtipos] SET [Clave] = N''CL''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017223949_cuentasContablesSubtiposAdded'
)
BEGIN
    EXEC(N'UPDATE [CuentaContableSubtipos] SET [Clave] = N''GA''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017223949_cuentasContablesSubtiposAdded'
)
BEGIN
    EXEC(N'UPDATE [CuentaContableSubtipos] SET [Clave] = N''VA'', [Descripcion] = N''Ventas al 16''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017223949_cuentasContablesSubtiposAdded'
)
BEGIN
    EXEC(N'UPDATE [CuentaContableSubtipos] SET [Clave] = N''PR''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017223949_cuentasContablesSubtiposAdded'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Clave', N'Descripcion') AND [object_id] = OBJECT_ID(N'[CuentaContableSubtipos]'))
        SET IDENTITY_INSERT [CuentaContableSubtipos] ON;
    EXEC(N'INSERT INTO [CuentaContableSubtipos] ([Id], [Clave], [Descripcion])
    VALUES (5, N''VB'', N''Ventas al 0''),
    (6, N''VC'', N''Ventas Exentas''),
    (7, N''IN'', N''I.V.A. No Cobrado''),
    (8, N''IC'', N''I.V.A. Cobrado'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Clave', N'Descripcion') AND [object_id] = OBJECT_ID(N'[CuentaContableSubtipos]'))
        SET IDENTITY_INSERT [CuentaContableSubtipos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241017223949_cuentasContablesSubtiposAdded'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241017223949_cuentasContablesSubtiposAdded', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241022161510_campoComprobanteContabilizado'
)
BEGIN
    ALTER TABLE [Comprobantes] ADD [Contabilizado] bit NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241022161510_campoComprobanteContabilizado'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241022161510_campoComprobanteContabilizado', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241023215308_campoComprobanteValido'
)
BEGIN
    ALTER TABLE [Comprobantes] ADD [Valido] bit NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241023215308_campoComprobanteValido'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241023215308_campoComprobanteValido', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasDeducciones] DROP CONSTRAINT [FK_NominasDeducciones_NominasDeduccionesDeducciones_DeduccionId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepciones] DROP CONSTRAINT [FK_NominasPercepciones_NominasPercepcionePercepciones_PercepcionId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    DROP INDEX [IX_NominasDeducciones_DeduccionId] ON [NominasDeducciones];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepcionePercepciones] DROP CONSTRAINT [PK_NominasPercepcionePercepciones];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    DECLARE @var69 sysname;
    SELECT @var69 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[NominasDeducciones]') AND [c].[name] = N'DeduccionId');
    IF @var69 IS NOT NULL EXEC(N'ALTER TABLE [NominasDeducciones] DROP CONSTRAINT [' + @var69 + '];');
    ALTER TABLE [NominasDeducciones] DROP COLUMN [DeduccionId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    EXEC sp_rename N'[NominasPercepcionePercepciones]', N'NominasPercepcionesPercepciones';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    EXEC sp_rename N'[NominasPercepciones].[PercepcionId]', N'SeparacionIndemnizacionId', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    EXEC sp_rename N'[NominasPercepciones].[IX_NominasPercepciones_PercepcionId]', N'IX_NominasPercepciones_SeparacionIndemnizacionId', N'INDEX';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    DECLARE @var70 sysname;
    SELECT @var70 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[NominasReceptores]') AND [c].[name] = N'TipoRegimen');
    IF @var70 IS NOT NULL EXEC(N'ALTER TABLE [NominasReceptores] DROP CONSTRAINT [' + @var70 + '];');
    ALTER TABLE [NominasReceptores] ALTER COLUMN [TipoRegimen] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    DECLARE @var71 sysname;
    SELECT @var71 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[NominasReceptores]') AND [c].[name] = N'TipoJornada');
    IF @var71 IS NOT NULL EXEC(N'ALTER TABLE [NominasReceptores] DROP CONSTRAINT [' + @var71 + '];');
    ALTER TABLE [NominasReceptores] ALTER COLUMN [TipoJornada] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    DECLARE @var72 sysname;
    SELECT @var72 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[NominasReceptores]') AND [c].[name] = N'TipoContrato');
    IF @var72 IS NOT NULL EXEC(N'ALTER TABLE [NominasReceptores] DROP CONSTRAINT [' + @var72 + '];');
    ALTER TABLE [NominasReceptores] ALTER COLUMN [TipoContrato] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    DECLARE @var73 sysname;
    SELECT @var73 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[NominasReceptores]') AND [c].[name] = N'PeriodicidadPago');
    IF @var73 IS NOT NULL EXEC(N'ALTER TABLE [NominasReceptores] DROP CONSTRAINT [' + @var73 + '];');
    ALTER TABLE [NominasReceptores] ALTER COLUMN [PeriodicidadPago] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [Antigüedad] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [Banco] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [BancoSpecified] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [CuentaBancaria] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [Departamento] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [FechaInicioRelLaboral] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [FechaInicioRelLaboralSpecified] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [NumSeguridadSocial] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [Puesto] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [RiesgoPuesto] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [RiesgoPuestoSpecified] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [SalarioBaseCotApor] decimal(18,6) NOT NULL DEFAULT 0.0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [SalarioBaseCotAporSpecified] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [SalarioDiarioIntegrado] decimal(18,6) NOT NULL DEFAULT 0.0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [SalarioDiarioIntegradoSpecified] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [Sindicalizado] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [SindicalizadoSpecified] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasReceptores] ADD [TipoJornadaSpecified] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepciones] ADD [JubilacionPensionRetiroId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepciones] ADD [TotalJubilacionPensionRetiro] decimal(18,6) NOT NULL DEFAULT 0.0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepciones] ADD [TotalJubilacionPensionRetiroSpecified] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepciones] ADD [TotalSeparacionIndemnizacion] decimal(18,6) NOT NULL DEFAULT 0.0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepciones] ADD [TotalSeparacionIndemnizacionSpecified] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepciones] ADD [TotalSueldosSpecified] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    DECLARE @var74 sysname;
    SELECT @var74 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[NominasDeduccionesDeducciones]') AND [c].[name] = N'TipoDeduccion');
    IF @var74 IS NOT NULL EXEC(N'ALTER TABLE [NominasDeduccionesDeducciones] DROP CONSTRAINT [' + @var74 + '];');
    ALTER TABLE [NominasDeduccionesDeducciones] ALTER COLUMN [TipoDeduccion] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasDeduccionesDeducciones] ADD [NominaDeduccionesId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasDeducciones] ADD [TotalImpuestosRetenidosSpecified] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasDeducciones] ADD [TotalOtrasDeduccionesSpecified] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [Nominas] ADD [EmisorId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [Nominas] ADD [TotalOtrosPagos] decimal(18,6) NOT NULL DEFAULT 0.0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    DECLARE @var75 sysname;
    SELECT @var75 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[NominasPercepcionesPercepciones]') AND [c].[name] = N'TipoPercepcion');
    IF @var75 IS NOT NULL EXEC(N'ALTER TABLE [NominasPercepcionesPercepciones] DROP CONSTRAINT [' + @var75 + '];');
    ALTER TABLE [NominasPercepcionesPercepciones] ALTER COLUMN [TipoPercepcion] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepcionesPercepciones] ADD [AccionesOTitulosId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepcionesPercepciones] ADD [NominaPercepcionesId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepcionesPercepciones] ADD CONSTRAINT [PK_NominasPercepcionesPercepciones] PRIMARY KEY ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [NominasEmisoresEntidadesSNCF] (
        [Id] int NOT NULL IDENTITY,
        [OrigenRecurso] nvarchar(max) NULL,
        [MontoRecursoPropio] decimal(18,6) NOT NULL,
        [MontoRecursoPropioSpecified] bit NOT NULL,
        CONSTRAINT [PK_NominasEmisoresEntidadesSNCF] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [NominasIncapacidades] (
        [Id] int NOT NULL IDENTITY,
        [DiasIncapacidad] int NOT NULL,
        [TipoIncapacidad] nvarchar(max) NULL,
        [ImporteMonetario] decimal(18,6) NOT NULL,
        [ImporteMonetarioSpecified] bit NOT NULL,
        [NominaId] int NULL,
        CONSTRAINT [PK_NominasIncapacidades] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NominasIncapacidades_Nominas_NominaId] FOREIGN KEY ([NominaId]) REFERENCES [Nominas] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [NominasOtrosPagosCompensacionesSaldosAFavor] (
        [Id] int NOT NULL IDENTITY,
        [SaldoAFavor] decimal(18,6) NOT NULL,
        [Año] smallint NOT NULL,
        [RemanenteSalFav] decimal(18,6) NOT NULL,
        CONSTRAINT [PK_NominasOtrosPagosCompensacionesSaldosAFavor] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [NominasOtrosPagosSubsidiosAlEmpleo] (
        [Id] int NOT NULL IDENTITY,
        [SubsidioCausado] decimal(18,6) NOT NULL,
        CONSTRAINT [PK_NominasOtrosPagosSubsidiosAlEmpleo] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [NominasPercepcionesJubilacionesPensionesRetiros] (
        [Id] int NOT NULL IDENTITY,
        [TotalUnaExhibicion] decimal(18,6) NOT NULL,
        [TotalUnaExhibicionSpecified] bit NOT NULL,
        [TotalParcialidad] decimal(18,6) NOT NULL,
        [TotalParcialidadSpecified] bit NOT NULL,
        [MontoDiario] decimal(18,6) NOT NULL,
        [MontoDiarioSpecified] bit NOT NULL,
        [IngresoAcumulable] decimal(18,6) NOT NULL,
        [IngresoNoAcumulable] decimal(18,6) NOT NULL,
        CONSTRAINT [PK_NominasPercepcionesJubilacionesPensionesRetiros] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [NominasPercepcionesPercepcionesAccionesOTitulos] (
        [Id] int NOT NULL IDENTITY,
        [ValorMercado] decimal(18,6) NOT NULL,
        [PrecioAlOtorgarse] decimal(18,6) NOT NULL,
        CONSTRAINT [PK_NominasPercepcionesPercepcionesAccionesOTitulos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [NominasPercepcionesPercepcionesHorasExtras] (
        [Id] int NOT NULL IDENTITY,
        [Dias] int NOT NULL,
        [TipoHoras] nvarchar(max) NULL,
        [HorasExtra] int NOT NULL,
        [ImportePagado] decimal(18,6) NOT NULL,
        [NominaPercepcionesPercepcionId] int NULL,
        CONSTRAINT [PK_NominasPercepcionesPercepcionesHorasExtras] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NominasPercepcionesPercepcionesHorasExtras_NominasPercepcionesPercepciones_NominaPercepcionesPercepcionId] FOREIGN KEY ([NominaPercepcionesPercepcionId]) REFERENCES [NominasPercepcionesPercepciones] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [NominasPercepcionesSeparacionesIndemnizaciones] (
        [Id] int NOT NULL IDENTITY,
        [TotalPagado] decimal(18,6) NOT NULL,
        [NumAñosServicio] int NOT NULL,
        [UltimoSueldoMensOrd] decimal(18,6) NOT NULL,
        [IngresoAcumulable] decimal(18,6) NOT NULL,
        [IngresoNoAcumulable] decimal(18,6) NOT NULL,
        CONSTRAINT [PK_NominasPercepcionesSeparacionesIndemnizaciones] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [NominasReceptoresSubContrataciones] (
        [Id] int NOT NULL IDENTITY,
        [RfcLabora] nvarchar(max) NULL,
        [PorcentajeTiempo] decimal(18,6) NOT NULL,
        [NominaReceptorId] int NULL,
        CONSTRAINT [PK_NominasReceptoresSubContrataciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NominasReceptoresSubContrataciones_NominasReceptores_NominaReceptorId] FOREIGN KEY ([NominaReceptorId]) REFERENCES [NominasReceptores] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [PagosPagosDoctosRelacionadosImpuestosDR] (
        [Id] int NOT NULL IDENTITY,
        CONSTRAINT [PK_PagosPagosDoctosRelacionadosImpuestosDR] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [PagosPagosImpuestosP] (
        [Id] int NOT NULL IDENTITY,
        CONSTRAINT [PK_PagosPagosImpuestosP] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [PagosTotales] (
        [Id] int NOT NULL IDENTITY,
        [TotalRetencionesIVA] decimal(18,6) NOT NULL,
        [TotalRetencionesIVASpecified] bit NOT NULL,
        [TotalRetencionesISR] decimal(18,6) NOT NULL,
        [TotalRetencionesISRSpecified] bit NOT NULL,
        [TotalRetencionesIEPS] decimal(18,6) NOT NULL,
        [TotalRetencionesIEPSSpecified] bit NOT NULL,
        [TotalTrasladosBaseIVA16] decimal(18,6) NOT NULL,
        [TotalTrasladosBaseIVA16Specified] bit NOT NULL,
        [TotalTrasladosImpuestoIVA16] decimal(18,6) NOT NULL,
        [TotalTrasladosImpuestoIVA16Specified] bit NOT NULL,
        [TotalTrasladosBaseIVA8] decimal(18,6) NOT NULL,
        [TotalTrasladosBaseIVA8Specified] bit NOT NULL,
        [TotalTrasladosImpuestoIVA8] decimal(18,6) NOT NULL,
        [TotalTrasladosImpuestoIVA8Specified] bit NOT NULL,
        [TotalTrasladosBaseIVA0] decimal(18,6) NOT NULL,
        [TotalTrasladosBaseIVA0Specified] bit NOT NULL,
        [TotalTrasladosImpuestoIVA0] decimal(18,6) NOT NULL,
        [TotalTrasladosImpuestoIVA0Specified] bit NOT NULL,
        [TotalTrasladosBaseIVAExento] decimal(18,6) NOT NULL,
        [TotalTrasladosBaseIVAExentoSpecified] bit NOT NULL,
        [MontoTotalPagos] decimal(18,6) NOT NULL,
        CONSTRAINT [PK_PagosTotales] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [NominasEmisores] (
        [Id] int NOT NULL IDENTITY,
        [EntidadSNCFId] int NULL,
        [Curp] nvarchar(max) NULL,
        [RegistroPatronal] nvarchar(max) NULL,
        [RfcPatronOrigen] nvarchar(max) NULL,
        CONSTRAINT [PK_NominasEmisores] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NominasEmisores_NominasEmisoresEntidadesSNCF_EntidadSNCFId] FOREIGN KEY ([EntidadSNCFId]) REFERENCES [NominasEmisoresEntidadesSNCF] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [NominasOtrosPagos] (
        [Id] int NOT NULL IDENTITY,
        [SubsidioAlEmpleoId] int NULL,
        [CompensacionSaldosAFavorId] int NULL,
        [TipoOtroPago] nvarchar(max) NULL,
        [Clave] nvarchar(max) NULL,
        [Concepto] nvarchar(max) NULL,
        [Importe] decimal(18,6) NOT NULL,
        [NominaId] int NULL,
        CONSTRAINT [PK_NominasOtrosPagos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NominasOtrosPagos_NominasOtrosPagosCompensacionesSaldosAFavor_CompensacionSaldosAFavorId] FOREIGN KEY ([CompensacionSaldosAFavorId]) REFERENCES [NominasOtrosPagosCompensacionesSaldosAFavor] ([Id]),
        CONSTRAINT [FK_NominasOtrosPagos_NominasOtrosPagosSubsidiosAlEmpleo_SubsidioAlEmpleoId] FOREIGN KEY ([SubsidioAlEmpleoId]) REFERENCES [NominasOtrosPagosSubsidiosAlEmpleo] ([Id]),
        CONSTRAINT [FK_NominasOtrosPagos_Nominas_NominaId] FOREIGN KEY ([NominaId]) REFERENCES [Nominas] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [PagosPagosDoctosRelacionadosImpuestosDRRetencionesDR] (
        [Id] int NOT NULL IDENTITY,
        [BaseDR] decimal(18,6) NOT NULL,
        [ImpuestoDR] nvarchar(max) NULL,
        [TipoFactorDR] nvarchar(max) NULL,
        [TasaOCuotaDR] decimal(18,6) NOT NULL,
        [ImporteDR] decimal(18,6) NOT NULL,
        [PagosPagoDoctoRelacionadoImpuestosDRId] int NULL,
        CONSTRAINT [PK_PagosPagosDoctosRelacionadosImpuestosDRRetencionesDR] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_PagosPagosDoctosRelacionadosImpuestosDRRetencionesDR_PagosPagosDoctosRelacionadosImpuestosDR_PagosPagoDoctoRelacionadoImpues~] FOREIGN KEY ([PagosPagoDoctoRelacionadoImpuestosDRId]) REFERENCES [PagosPagosDoctosRelacionadosImpuestosDR] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [PagosPagosDoctosRelacionadosImpuestosDRTrasladosDR] (
        [Id] int NOT NULL IDENTITY,
        [BaseDR] decimal(18,6) NOT NULL,
        [ImpuestoDR] nvarchar(max) NULL,
        [TipoFactorDR] nvarchar(max) NULL,
        [TasaOCuotaDR] decimal(18,6) NOT NULL,
        [TasaOCuotaDRSpecified] bit NOT NULL,
        [ImporteDR] decimal(18,6) NOT NULL,
        [ImporteDRSpecified] bit NOT NULL,
        [PagosPagoDoctoRelacionadoImpuestosDRId] int NULL,
        CONSTRAINT [PK_PagosPagosDoctosRelacionadosImpuestosDRTrasladosDR] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_PagosPagosDoctosRelacionadosImpuestosDRTrasladosDR_PagosPagosDoctosRelacionadosImpuestosDR_PagosPagoDoctoRelacionadoImpuesto~] FOREIGN KEY ([PagosPagoDoctoRelacionadoImpuestosDRId]) REFERENCES [PagosPagosDoctosRelacionadosImpuestosDR] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [PagosPagosImpuestosPRetencionesP] (
        [Id] int NOT NULL IDENTITY,
        [ImpuestoP] nvarchar(max) NULL,
        [ImporteP] decimal(18,6) NOT NULL,
        [PagosPagoImpuestosPId] int NULL,
        CONSTRAINT [PK_PagosPagosImpuestosPRetencionesP] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_PagosPagosImpuestosPRetencionesP_PagosPagosImpuestosP_PagosPagoImpuestosPId] FOREIGN KEY ([PagosPagoImpuestosPId]) REFERENCES [PagosPagosImpuestosP] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [PagosPagosImpuestosPTrasladosP] (
        [Id] int NOT NULL IDENTITY,
        [BaseP] decimal(18,6) NOT NULL,
        [ImpuestoP] nvarchar(max) NULL,
        [TipoFactorP] nvarchar(max) NULL,
        [TasaOCuotaP] decimal(18,6) NOT NULL,
        [TasaOCuotaPSpecified] bit NOT NULL,
        [ImporteP] decimal(18,6) NOT NULL,
        [ImportePSpecified] bit NOT NULL,
        [PagosPagoImpuestosPId] int NULL,
        CONSTRAINT [PK_PagosPagosImpuestosPTrasladosP] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_PagosPagosImpuestosPTrasladosP_PagosPagosImpuestosP_PagosPagoImpuestosPId] FOREIGN KEY ([PagosPagoImpuestosPId]) REFERENCES [PagosPagosImpuestosP] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [Pagos] (
        [Id] int NOT NULL IDENTITY,
        [TotalesId] int NULL,
        [Version] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_Pagos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Pagos_PagosTotales_TotalesId] FOREIGN KEY ([TotalesId]) REFERENCES [PagosTotales] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [PagosPagos] (
        [Id] int NOT NULL IDENTITY,
        [ImpuestosPId] int NULL,
        [FechaPago] datetime2 NOT NULL,
        [FormaDePagoP] nvarchar(max) NULL,
        [MonedaP] nvarchar(max) NULL,
        [TipoCambioP] decimal(18,6) NOT NULL,
        [TipoCambioPSpecified] bit NOT NULL,
        [Monto] decimal(18,6) NOT NULL,
        [NumOperacion] nvarchar(max) NULL,
        [RfcEmisorCtaOrd] nvarchar(max) NULL,
        [NomBancoOrdExt] nvarchar(max) NULL,
        [CtaOrdenante] nvarchar(max) NULL,
        [RfcEmisorCtaBen] nvarchar(max) NULL,
        [CtaBeneficiario] nvarchar(max) NULL,
        [TipoCadPago] nvarchar(max) NULL,
        [TipoCadPagoSpecified] bit NOT NULL,
        [CertPago] varbinary(max) NULL,
        [CadPago] nvarchar(max) NULL,
        [SelloPago] varbinary(max) NULL,
        [PagosId] int NULL,
        CONSTRAINT [PK_PagosPagos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_PagosPagos_PagosPagosImpuestosP_ImpuestosPId] FOREIGN KEY ([ImpuestosPId]) REFERENCES [PagosPagosImpuestosP] ([Id]),
        CONSTRAINT [FK_PagosPagos_Pagos_PagosId] FOREIGN KEY ([PagosId]) REFERENCES [Pagos] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE TABLE [PagosPagosDoctosRelacionados] (
        [Id] int NOT NULL IDENTITY,
        [ImpuestosDRId] int NULL,
        [IdDocumento] nvarchar(max) NULL,
        [Serie] nvarchar(max) NULL,
        [Folio] nvarchar(max) NULL,
        [MonedaDR] nvarchar(max) NULL,
        [EquivalenciaDR] decimal(18,6) NOT NULL,
        [EquivalenciaDRSpecified] bit NOT NULL,
        [NumParcialidad] nvarchar(max) NULL,
        [ImpSaldoAnt] decimal(18,6) NOT NULL,
        [ImpPagado] decimal(18,6) NOT NULL,
        [ImpSaldoInsoluto] decimal(18,6) NOT NULL,
        [ObjetoImpDR] nvarchar(max) NULL,
        [PagosPagoId] int NULL,
        CONSTRAINT [PK_PagosPagosDoctosRelacionados] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_PagosPagosDoctosRelacionados_PagosPagosDoctosRelacionadosImpuestosDR_ImpuestosDRId] FOREIGN KEY ([ImpuestosDRId]) REFERENCES [PagosPagosDoctosRelacionadosImpuestosDR] ([Id]),
        CONSTRAINT [FK_PagosPagosDoctosRelacionados_PagosPagos_PagosPagoId] FOREIGN KEY ([PagosPagoId]) REFERENCES [PagosPagos] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_NominasPercepciones_JubilacionPensionRetiroId] ON [NominasPercepciones] ([JubilacionPensionRetiroId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_NominasDeduccionesDeducciones_NominaDeduccionesId] ON [NominasDeduccionesDeducciones] ([NominaDeduccionesId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_Nominas_EmisorId] ON [Nominas] ([EmisorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_NominasPercepcionesPercepciones_AccionesOTitulosId] ON [NominasPercepcionesPercepciones] ([AccionesOTitulosId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_NominasPercepcionesPercepciones_NominaPercepcionesId] ON [NominasPercepcionesPercepciones] ([NominaPercepcionesId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_NominasEmisores_EntidadSNCFId] ON [NominasEmisores] ([EntidadSNCFId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_NominasIncapacidades_NominaId] ON [NominasIncapacidades] ([NominaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_NominasOtrosPagos_CompensacionSaldosAFavorId] ON [NominasOtrosPagos] ([CompensacionSaldosAFavorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_NominasOtrosPagos_NominaId] ON [NominasOtrosPagos] ([NominaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_NominasOtrosPagos_SubsidioAlEmpleoId] ON [NominasOtrosPagos] ([SubsidioAlEmpleoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_NominasPercepcionesPercepcionesHorasExtras_NominaPercepcionesPercepcionId] ON [NominasPercepcionesPercepcionesHorasExtras] ([NominaPercepcionesPercepcionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_NominasReceptoresSubContrataciones_NominaReceptorId] ON [NominasReceptoresSubContrataciones] ([NominaReceptorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_Pagos_TotalesId] ON [Pagos] ([TotalesId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_PagosPagos_ImpuestosPId] ON [PagosPagos] ([ImpuestosPId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_PagosPagos_PagosId] ON [PagosPagos] ([PagosId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_PagosPagosDoctosRelacionados_ImpuestosDRId] ON [PagosPagosDoctosRelacionados] ([ImpuestosDRId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_PagosPagosDoctosRelacionados_PagosPagoId] ON [PagosPagosDoctosRelacionados] ([PagosPagoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_PagosPagosDoctosRelacionadosImpuestosDRRetencionesDR_PagosPagoDoctoRelacionadoImpuestosDRId] ON [PagosPagosDoctosRelacionadosImpuestosDRRetencionesDR] ([PagosPagoDoctoRelacionadoImpuestosDRId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_PagosPagosDoctosRelacionadosImpuestosDRTrasladosDR_PagosPagoDoctoRelacionadoImpuestosDRId] ON [PagosPagosDoctosRelacionadosImpuestosDRTrasladosDR] ([PagosPagoDoctoRelacionadoImpuestosDRId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_PagosPagosImpuestosPRetencionesP_PagosPagoImpuestosPId] ON [PagosPagosImpuestosPRetencionesP] ([PagosPagoImpuestosPId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    CREATE INDEX [IX_PagosPagosImpuestosPTrasladosP_PagosPagoImpuestosPId] ON [PagosPagosImpuestosPTrasladosP] ([PagosPagoImpuestosPId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [Nominas] ADD CONSTRAINT [FK_Nominas_NominasEmisores_EmisorId] FOREIGN KEY ([EmisorId]) REFERENCES [NominasEmisores] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasDeduccionesDeducciones] ADD CONSTRAINT [FK_NominasDeduccionesDeducciones_NominasDeducciones_NominaDeduccionesId] FOREIGN KEY ([NominaDeduccionesId]) REFERENCES [NominasDeducciones] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepciones] ADD CONSTRAINT [FK_NominasPercepciones_NominasPercepcionesJubilacionesPensionesRetiros_JubilacionPensionRetiroId] FOREIGN KEY ([JubilacionPensionRetiroId]) REFERENCES [NominasPercepcionesJubilacionesPensionesRetiros] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepciones] ADD CONSTRAINT [FK_NominasPercepciones_NominasPercepcionesSeparacionesIndemnizaciones_SeparacionIndemnizacionId] FOREIGN KEY ([SeparacionIndemnizacionId]) REFERENCES [NominasPercepcionesSeparacionesIndemnizaciones] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepcionesPercepciones] ADD CONSTRAINT [FK_NominasPercepcionesPercepciones_NominasPercepcionesPercepcionesAccionesOTitulos_AccionesOTitulosId] FOREIGN KEY ([AccionesOTitulosId]) REFERENCES [NominasPercepcionesPercepcionesAccionesOTitulos] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    ALTER TABLE [NominasPercepcionesPercepciones] ADD CONSTRAINT [FK_NominasPercepcionesPercepciones_NominasPercepciones_NominaPercepcionesId] FOREIGN KEY ([NominaPercepcionesId]) REFERENCES [NominasPercepciones] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028223218_complementosComprobante'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241028223218_complementosComprobante', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241029235227_comprobanteComplementoPago'
)
BEGIN
    ALTER TABLE [ComprobantesComplementos] ADD [PagoId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241029235227_comprobanteComplementoPago'
)
BEGIN
    CREATE INDEX [IX_ComprobantesComplementos_PagoId] ON [ComprobantesComplementos] ([PagoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241029235227_comprobanteComplementoPago'
)
BEGIN
    ALTER TABLE [ComprobantesComplementos] ADD CONSTRAINT [FK_ComprobantesComplementos_Pagos_PagoId] FOREIGN KEY ([PagoId]) REFERENCES [Pagos] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241029235227_comprobanteComplementoPago'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241029235227_comprobanteComplementoPago', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241111192327_cuentascontablesproductosservicios'
)
BEGIN
    DECLARE @var76 sysname;
    SELECT @var76 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[NominasReceptores]') AND [c].[name] = N'FechaInicioRelLaboral');
    IF @var76 IS NOT NULL EXEC(N'ALTER TABLE [NominasReceptores] DROP CONSTRAINT [' + @var76 + '];');
    EXEC(N'UPDATE [NominasReceptores] SET [FechaInicioRelLaboral] = ''0001-01-01T00:00:00.0000000'' WHERE [FechaInicioRelLaboral] IS NULL');
    ALTER TABLE [NominasReceptores] ALTER COLUMN [FechaInicioRelLaboral] datetime2 NOT NULL;
    ALTER TABLE [NominasReceptores] ADD DEFAULT '0001-01-01T00:00:00.0000000' FOR [FechaInicioRelLaboral];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241111192327_cuentascontablesproductosservicios'
)
BEGIN
    CREATE TABLE [CuentaContableProductosServicios] (
        [Id] int NOT NULL IDENTITY,
        [CuentaContableId] int NULL,
        [ProductoServicioId] int NULL,
        CONSTRAINT [PK_CuentaContableProductosServicios] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_CuentaContableProductosServicios_CuentasContables_CuentaContableId] FOREIGN KEY ([CuentaContableId]) REFERENCES [CuentasContables] ([Id]),
        CONSTRAINT [FK_CuentaContableProductosServicios_ProductosServicios_ProductoServicioId] FOREIGN KEY ([ProductoServicioId]) REFERENCES [ProductosServicios] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241111192327_cuentascontablesproductosservicios'
)
BEGIN
    CREATE INDEX [IX_CuentaContableProductosServicios_CuentaContableId] ON [CuentaContableProductosServicios] ([CuentaContableId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241111192327_cuentascontablesproductosservicios'
)
BEGIN
    CREATE INDEX [IX_CuentaContableProductosServicios_ProductoServicioId] ON [CuentaContableProductosServicios] ([ProductoServicioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241111192327_cuentascontablesproductosservicios'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241111192327_cuentascontablesproductosservicios', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241113164556_campoConciliacionFinalizada'
)
BEGIN
    ALTER TABLE [Conciliaciones] ADD [Finalizada] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241113164556_campoConciliacionFinalizada'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241113164556_campoConciliacionFinalizada', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241206005725_limitesBancosEmpresas'
)
BEGIN
    ALTER TABLE [BancosEmpresa] ADD [Limite] decimal(18,2) NOT NULL DEFAULT 0.0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241206005725_limitesBancosEmpresas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241206005725_limitesBancosEmpresas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Autofin''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Azteca''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''American Express''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Bancomer''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Bancoppel''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Banamex''
    WHERE [Id] = 8;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Bankaool''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Banorte''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Banregio''
    WHERE [Id] = 11;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Bajio''
    WHERE [Id] = 12;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Banbajio''
    WHERE [Id] = 13;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Base''
    WHERE [Id] = 14;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Bx''
    WHERE [Id] = 15;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Cibanco''
    WHERE [Id] = 16;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Citibanamex''
    WHERE [Id] = 17;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Eplata''
    WHERE [Id] = 18;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Fortuna''
    WHERE [Id] = 19;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''HSBC''
    WHERE [Id] = 20;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Inbursa''
    WHERE [Id] = 21;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Intercam''
    WHERE [Id] = 22;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Invex''
    WHERE [Id] = 23;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Jeeves''
    WHERE [Id] = 24;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''KLU''
    WHERE [Id] = 25;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Konfio''
    WHERE [Id] = 26;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Deshabilitado', N'Nombre') AND [object_id] = OBJECT_ID(N'[Bancos]'))
        SET IDENTITY_INSERT [Bancos] ON;
    EXEC(N'INSERT INTO [Bancos] ([Id], [Deshabilitado], [Nombre])
    VALUES (27, CAST(0 AS bit), N''Mercado Pago''),
    (28, CAST(0 AS bit), N''Mifel''),
    (29, CAST(0 AS bit), N''Monex''),
    (30, CAST(0 AS bit), N''Multiva''),
    (31, CAST(0 AS bit), N''PayMax''),
    (32, CAST(0 AS bit), N''Santander''),
    (33, CAST(0 AS bit), N''Scotiabank''),
    (34, CAST(0 AS bit), N''SantanderDig'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Deshabilitado', N'Nombre') AND [object_id] = OBJECT_ID(N'[Bancos]'))
        SET IDENTITY_INSERT [Bancos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241209155113_bancos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241209155113_bancos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241213232032_polizas'
)
BEGIN
    CREATE TABLE [GruposPolizas] (
        [Id] int NOT NULL,
        [UsuarioCreadorId] nvarchar(450) NULL,
        [UsuarioModificadorId] nvarchar(450) NULL,
        [FechaHoraCreacion] datetime2 NULL,
        [FechaHoraModificacion] datetime2 NULL,
        [NumeroImpresion] int NOT NULL,
        [Deshabilitado] bit NOT NULL,
        CONSTRAINT [PK_GruposPolizas] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_GruposPolizas_AspNetUsers_UsuarioCreadorId] FOREIGN KEY ([UsuarioCreadorId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_GruposPolizas_AspNetUsers_UsuarioModificadorId] FOREIGN KEY ([UsuarioModificadorId]) REFERENCES [AspNetUsers] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241213232032_polizas'
)
BEGIN
    CREATE TABLE [PolizasTipos] (
        [Id] int NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Deshabilitado] bit NOT NULL,
        CONSTRAINT [PK_PolizasTipos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241213232032_polizas'
)
BEGIN
    CREATE TABLE [VPolizas] (
        [Id] int NOT NULL,
        [GrupoId] int NOT NULL,
        [TipoId] int NOT NULL,
        [FechaHora] datetime2 NULL,
        [Concepto] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_VPolizas] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_VPolizas_GruposPolizas_GrupoId] FOREIGN KEY ([GrupoId]) REFERENCES [GruposPolizas] ([Id]),
        CONSTRAINT [FK_VPolizas_PolizasTipos_TipoId] FOREIGN KEY ([TipoId]) REFERENCES [PolizasTipos] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241213232032_polizas'
)
BEGIN
    CREATE TABLE [PolizasDetalles] (
        [Id] int NOT NULL,
        [PolizaId] int NOT NULL,
        [CuentaId] int NOT NULL,
        [Concepto] nvarchar(max) NOT NULL,
        [Debe] decimal(24,6) NOT NULL,
        [Haber] decimal(24,6) NOT NULL,
        CONSTRAINT [PK_PolizasDetalles] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_PolizasDetalles_CuentasContables_CuentaId] FOREIGN KEY ([CuentaId]) REFERENCES [CuentasContables] ([Id]),
        CONSTRAINT [FK_PolizasDetalles_VPolizas_PolizaId] FOREIGN KEY ([PolizaId]) REFERENCES [VPolizas] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241213232032_polizas'
)
BEGIN
    CREATE INDEX [IX_GruposPolizas_UsuarioCreadorId] ON [GruposPolizas] ([UsuarioCreadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241213232032_polizas'
)
BEGIN
    CREATE INDEX [IX_GruposPolizas_UsuarioModificadorId] ON [GruposPolizas] ([UsuarioModificadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241213232032_polizas'
)
BEGIN
    CREATE INDEX [IX_PolizasDetalles_CuentaId] ON [PolizasDetalles] ([CuentaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241213232032_polizas'
)
BEGIN
    CREATE INDEX [IX_PolizasDetalles_PolizaId] ON [PolizasDetalles] ([PolizaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241213232032_polizas'
)
BEGIN
    CREATE INDEX [IX_VPolizas_GrupoId] ON [VPolizas] ([GrupoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241213232032_polizas'
)
BEGIN
    CREATE INDEX [IX_VPolizas_TipoId] ON [VPolizas] ([TipoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241213232032_polizas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241213232032_polizas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    ALTER TABLE [Conciliaciones] ADD [PolizaGenerada] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''BBVA''
    WHERE [Id] = 15;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Bx''
    WHERE [Id] = 16;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Cibanco''
    WHERE [Id] = 17;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Citibanamex''
    WHERE [Id] = 18;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Eplata''
    WHERE [Id] = 19;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Fortuna''
    WHERE [Id] = 20;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''HSBC''
    WHERE [Id] = 21;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Inbursa''
    WHERE [Id] = 22;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Intercam''
    WHERE [Id] = 23;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Invex''
    WHERE [Id] = 24;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Jeeves''
    WHERE [Id] = 25;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''KLU''
    WHERE [Id] = 26;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Konfio''
    WHERE [Id] = 27;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Mercado Pago''
    WHERE [Id] = 28;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Mifel''
    WHERE [Id] = 29;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Monex''
    WHERE [Id] = 30;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Multiva''
    WHERE [Id] = 31;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''PayMax''
    WHERE [Id] = 32;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Santander''
    WHERE [Id] = 33;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    EXEC(N'UPDATE [Bancos] SET [Nombre] = N''Scotiabank''
    WHERE [Id] = 34;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Deshabilitado', N'Nombre') AND [object_id] = OBJECT_ID(N'[Bancos]'))
        SET IDENTITY_INSERT [Bancos] ON;
    EXEC(N'INSERT INTO [Bancos] ([Id], [Deshabilitado], [Nombre])
    VALUES (35, CAST(0 AS bit), N''SantanderDig'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Deshabilitado', N'Nombre') AND [object_id] = OBJECT_ID(N'[Bancos]'))
        SET IDENTITY_INSERT [Bancos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241219210645_CampoPolizaGeneradaConciliaciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241219210645_CampoPolizaGeneradaConciliaciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507213832_AgregarNuevosArchivosEmpresa'
)
BEGIN
    DECLARE @var77 sysname;
    SELECT @var77 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[VPolizas]') AND [c].[name] = N'GrupoId');
    IF @var77 IS NOT NULL EXEC(N'ALTER TABLE [VPolizas] DROP CONSTRAINT [' + @var77 + '];');
    ALTER TABLE [VPolizas] ALTER COLUMN [GrupoId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507213832_AgregarNuevosArchivosEmpresa'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''INE2''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507213832_AgregarNuevosArchivosEmpresa'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''INE3''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507213832_AgregarNuevosArchivosEmpresa'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''RFC''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507213832_AgregarNuevosArchivosEmpresa'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''ComprobanteDomicilio''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507213832_AgregarNuevosArchivosEmpresa'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''Otro''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507213832_AgregarNuevosArchivosEmpresa'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''CER''
    WHERE [Id] = 8;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507213832_AgregarNuevosArchivosEmpresa'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''KEY''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507213832_AgregarNuevosArchivosEmpresa'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivoEmpresa]'))
        SET IDENTITY_INSERT [TipoArchivoEmpresa] ON;
    EXEC(N'INSERT INTO [TipoArchivoEmpresa] ([Id], [Description])
    VALUES (10, N''Logo''),
    (11, N''HojaMembretada''),
    (12, N''ActaConstitutiva''),
    (13, N''Organigrama'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivoEmpresa]'))
        SET IDENTITY_INSERT [TipoArchivoEmpresa] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507213832_AgregarNuevosArchivosEmpresa'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250507213832_AgregarNuevosArchivosEmpresa', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250512225110_AgregarCampoTelefonoClientes'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250512225110_AgregarCampoTelefonoClientes', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250512231530_CambioINE2y3Design'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''RFC''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250512231530_CambioINE2y3Design'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''ComprobanteDomicilio''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250512231530_CambioINE2y3Design'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''Otro''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250512231530_CambioINE2y3Design'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''CER''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250512231530_CambioINE2y3Design'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''KEY''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250512231530_CambioINE2y3Design'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''Logo''
    WHERE [Id] = 8;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250512231530_CambioINE2y3Design'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''HojaMembretada''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250512231530_CambioINE2y3Design'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''INE2''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250512231530_CambioINE2y3Design'
)
BEGIN
    EXEC(N'UPDATE [TipoArchivoEmpresa] SET [Description] = N''INE3''
    WHERE [Id] = 11;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250512231530_CambioINE2y3Design'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250512231530_CambioINE2y3Design', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250517074414_InitActivosFijos'
)
BEGIN
    CREATE TABLE [CategoriasActivosFijos] (
        [Id] int NOT NULL,
        [Descripcion] nvarchar(200) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_CategoriasActivosFijos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250517074414_InitActivosFijos'
)
BEGIN
    CREATE TABLE [TiposActivosFijos] (
        [Id] int NOT NULL,
        [Descripcion] nvarchar(200) NOT NULL,
        [PermiteMultiplesAsignaciones] int NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_TiposActivosFijos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250517074414_InitActivosFijos'
)
BEGIN
    CREATE TABLE [ActivosFijos] (
        [Id] int NOT NULL,
        [EmpleadoId] int NOT NULL,
        [CategoriaId] int NOT NULL,
        [TipoId] int NOT NULL,
        [Folio] nvarchar(max) NOT NULL,
        [Marca] nvarchar(max) NOT NULL,
        [NumeroSerie] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Ubicacion] nvarchar(max) NOT NULL,
        [FechaCompra] datetime2 NULL,
        [Precio] decimal(18,2) NOT NULL,
        [Comentarios] nvarchar(max) NOT NULL,
        [FechaRenovacion] datetime2 NULL,
        [LinkFacturaCompra] nvarchar(max) NOT NULL,
        [Deshabilitado] int NOT NULL,
        CONSTRAINT [PK_ActivosFijos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ActivosFijos_CategoriasActivosFijos_CategoriaId] FOREIGN KEY ([CategoriaId]) REFERENCES [CategoriasActivosFijos] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ActivosFijos_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ActivosFijos_TiposActivosFijos_TipoId] FOREIGN KEY ([TipoId]) REFERENCES [TiposActivosFijos] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250517074414_InitActivosFijos'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado') AND [object_id] = OBJECT_ID(N'[CategoriasActivosFijos]'))
        SET IDENTITY_INSERT [CategoriasActivosFijos] ON;
    EXEC(N'INSERT INTO [CategoriasActivosFijos] ([Id], [Descripcion], [Deshabilitado])
    VALUES (1, N''Software'', 0),
    (2, N''Hardware'', 0),
    (3, N''Inmobiliario'', 0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado') AND [object_id] = OBJECT_ID(N'[CategoriasActivosFijos]'))
        SET IDENTITY_INSERT [CategoriasActivosFijos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250517074414_InitActivosFijos'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado', N'PermiteMultiplesAsignaciones') AND [object_id] = OBJECT_ID(N'[TiposActivosFijos]'))
        SET IDENTITY_INSERT [TiposActivosFijos] ON;
    EXEC(N'INSERT INTO [TiposActivosFijos] ([Id], [Descripcion], [Deshabilitado], [PermiteMultiplesAsignaciones])
    VALUES (1, N''Laptop'', 0, 0),
    (2, N''Monitor'', 0, 0),
    (3, N''Licencia'', 0, 1),
    (4, N''Programa'', 0, 1),
    (5, N''Mesa'', 0, 0),
    (6, N''Silla'', 0, 0),
    (7, N''Escritorio'', 0, 0),
    (8, N''Unidad de Almacenamiento'', 0, 0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado', N'PermiteMultiplesAsignaciones') AND [object_id] = OBJECT_ID(N'[TiposActivosFijos]'))
        SET IDENTITY_INSERT [TiposActivosFijos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250517074414_InitActivosFijos'
)
BEGIN
    CREATE INDEX [IX_ActivosFijos_CategoriaId] ON [ActivosFijos] ([CategoriaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250517074414_InitActivosFijos'
)
BEGIN
    CREATE INDEX [IX_ActivosFijos_EmpleadoId] ON [ActivosFijos] ([EmpleadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250517074414_InitActivosFijos'
)
BEGIN
    CREATE INDEX [IX_ActivosFijos_TipoId] ON [ActivosFijos] ([TipoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250517074414_InitActivosFijos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250517074414_InitActivosFijos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250527214921_AddArchivoActivoFijo'
)
BEGIN
    CREATE TABLE [ArchivosActivosFijos] (
        [Id] int NOT NULL IDENTITY,
        [ActivoFijoId] int NOT NULL,
        [NombreArchivo] nvarchar(300) NOT NULL,
        [Extension] nvarchar(10) NOT NULL,
        [MimeType] nvarchar(50) NOT NULL,
        [Contenido] varbinary(max) NULL,
        [RutaArchivo] nvarchar(500) NULL,
        [FechaSubida] datetime2 NOT NULL,
        CONSTRAINT [PK_ArchivosActivosFijos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ArchivosActivosFijos_ActivosFijos_ActivoFijoId] FOREIGN KEY ([ActivoFijoId]) REFERENCES [ActivosFijos] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250527214921_AddArchivoActivoFijo'
)
BEGIN
    CREATE INDEX [IX_ArchivosActivosFijos_ActivoFijoId] ON [ArchivosActivosFijos] ([ActivoFijoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250527214921_AddArchivoActivoFijo'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250527214921_AddArchivoActivoFijo', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201307_AgregarModuloPathVacaciones'
)
BEGIN
    CREATE TABLE [DiasFestivos] (
        [Id] int NOT NULL IDENTITY,
        [Fecha] datetime2 NOT NULL,
        [Descripcion] nvarchar(max) NULL,
        CONSTRAINT [PK_DiasFestivos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201307_AgregarModuloPathVacaciones'
)
BEGIN
    CREATE TABLE [PeriodosVacacionales] (
        [Id] int NOT NULL IDENTITY,
        [EmpleadoId] int NOT NULL,
        [FechaInicioPeriodo] datetime2 NOT NULL,
        [FechaFinPeriodo] datetime2 NOT NULL,
        [DiasDisponibles] int NOT NULL,
        [DiasTomados] int NOT NULL,
        [Activo] bit NOT NULL,
        CONSTRAINT [PK_PeriodosVacacionales] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_PeriodosVacacionales_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201307_AgregarModuloPathVacaciones'
)
BEGIN
    CREATE TABLE [SolicitudesVacaciones] (
        [Id] int NOT NULL IDENTITY,
        [EmpleadoId] int NOT NULL,
        [FechaSolicitud] datetime2 NOT NULL,
        [FechaInicio] datetime2 NOT NULL,
        [FechaFin] datetime2 NOT NULL,
        [DiasSolicitados] int NOT NULL,
        [ComentarioEmpleado] nvarchar(max) NULL,
        [ComentarioAutorizador] nvarchar(max) NULL,
        [Estado] int NOT NULL,
        [AutorizadorId] int NULL,
        [FechaRespuesta] datetime2 NULL,
        CONSTRAINT [PK_SolicitudesVacaciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_SolicitudesVacaciones_Empleados_AutorizadorId] FOREIGN KEY ([AutorizadorId]) REFERENCES [Empleados] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SolicitudesVacaciones_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201307_AgregarModuloPathVacaciones'
)
BEGIN
    CREATE TABLE [HistorialesVacaciones] (
        [Id] int NOT NULL IDENTITY,
        [EmpleadoId] int NOT NULL,
        [FechaInicio] datetime2 NOT NULL,
        [FechaFin] datetime2 NOT NULL,
        [DiasTomados] int NOT NULL,
        [Observaciones] nvarchar(max) NULL,
        [SolicitudVacacionesId] int NOT NULL,
        CONSTRAINT [PK_HistorialesVacaciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_HistorialesVacaciones_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_HistorialesVacaciones_SolicitudesVacaciones_SolicitudVacacionesId] FOREIGN KEY ([SolicitudVacacionesId]) REFERENCES [SolicitudesVacaciones] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201307_AgregarModuloPathVacaciones'
)
BEGIN
    CREATE INDEX [IX_HistorialesVacaciones_EmpleadoId] ON [HistorialesVacaciones] ([EmpleadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201307_AgregarModuloPathVacaciones'
)
BEGIN
    CREATE INDEX [IX_HistorialesVacaciones_SolicitudVacacionesId] ON [HistorialesVacaciones] ([SolicitudVacacionesId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201307_AgregarModuloPathVacaciones'
)
BEGIN
    CREATE INDEX [IX_PeriodosVacacionales_EmpleadoId] ON [PeriodosVacacionales] ([EmpleadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201307_AgregarModuloPathVacaciones'
)
BEGIN
    CREATE INDEX [IX_SolicitudesVacaciones_AutorizadorId] ON [SolicitudesVacaciones] ([AutorizadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201307_AgregarModuloPathVacaciones'
)
BEGIN
    CREATE INDEX [IX_SolicitudesVacaciones_EmpleadoId] ON [SolicitudesVacaciones] ([EmpleadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201307_AgregarModuloPathVacaciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250602201307_AgregarModuloPathVacaciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201859_actualizacionRelacionVacaciones'
)
BEGIN
    ALTER TABLE [HistorialesVacaciones] DROP CONSTRAINT [FK_HistorialesVacaciones_Empleados_EmpleadoId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201859_actualizacionRelacionVacaciones'
)
BEGIN
    ALTER TABLE [PeriodosVacacionales] DROP CONSTRAINT [FK_PeriodosVacacionales_Empleados_EmpleadoId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201859_actualizacionRelacionVacaciones'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] DROP CONSTRAINT [FK_SolicitudesVacaciones_Empleados_EmpleadoId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201859_actualizacionRelacionVacaciones'
)
BEGIN
    ALTER TABLE [HistorialesVacaciones] ADD CONSTRAINT [FK_HistorialesVacaciones_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]) ON DELETE NO ACTION;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201859_actualizacionRelacionVacaciones'
)
BEGIN
    ALTER TABLE [PeriodosVacacionales] ADD CONSTRAINT [FK_PeriodosVacacionales_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]) ON DELETE NO ACTION;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201859_actualizacionRelacionVacaciones'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD CONSTRAINT [FK_SolicitudesVacaciones_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]) ON DELETE NO ACTION;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250602201859_actualizacionRelacionVacaciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250602201859_actualizacionRelacionVacaciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250624192622_AddAutorizadorIdToHistorialVacaciones'
)
BEGIN
    ALTER TABLE [HistorialesVacaciones] ADD [AutorizadorId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250624192622_AddAutorizadorIdToHistorialVacaciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250624192622_AddAutorizadorIdToHistorialVacaciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250626172210_ActualizacionTablasBDLocalToProd'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250626172210_ActualizacionTablasBDLocalToProd', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250626201256_BaseDatosActual26062025'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250626201256_BaseDatosActual26062025', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250709230250_GeneradorTipoContratosEmpresas'
)
BEGIN
    CREATE TABLE [TipoContratos] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(max) NULL,
        [Descripcion] nvarchar(max) NULL,
        [Deshabilitado] bit NOT NULL,
        CONSTRAINT [PK_TipoContratos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250709230250_GeneradorTipoContratosEmpresas'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado', N'Nombre') AND [object_id] = OBJECT_ID(N'[TipoContratos]'))
        SET IDENTITY_INSERT [TipoContratos] ON;
    EXEC(N'INSERT INTO [TipoContratos] ([Id], [Descripcion], [Deshabilitado], [Nombre])
    VALUES (1, N''Contratos de tipo asimilados a salarios'', CAST(1 AS bit), N''Asimilados''),
    (2, N''Prestación de servicios profesionales o técnicos'', CAST(1 AS bit), N''Servicios''),
    (3, N''Contrato por uso de marca registrada'', CAST(1 AS bit), N''Uso de Marca''),
    (4, N''Arrendamiento de activos generales'', CAST(1 AS bit), N''Arrendamiento Act.''),
    (5, N''Arrendamiento de tecnología e infraestructura'', CAST(1 AS bit), N''Arrendamiento TI''),
    (6, N''Arrendamiento de oficinas físicas'', CAST(1 AS bit), N''Arrendamiento Ofi.'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado', N'Nombre') AND [object_id] = OBJECT_ID(N'[TipoContratos]'))
        SET IDENTITY_INSERT [TipoContratos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250709230250_GeneradorTipoContratosEmpresas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250709230250_GeneradorTipoContratosEmpresas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250710204327_InsertEmpresaClienteContrato'
)
BEGIN
    CREATE TABLE [EmpresaContratos] (
        [Id] int NOT NULL IDENTITY,
        [FechaConstitucion] datetime2 NULL,
        [RazonSocial] nvarchar(max) NULL,
        [DomicilioFiscal] nvarchar(max) NULL,
        [RFC] nvarchar(max) NULL,
        [NoNotario] int NULL,
        [Notario] nvarchar(max) NULL,
        [RepresentanteLegal] nvarchar(max) NULL,
        [Email] nvarchar(max) NULL,
        [PaginaWeb] nvarchar(max) NULL,
        [Deshabilitado] bit NOT NULL,
        [TipoContratoId] int NULL,
        CONSTRAINT [PK_EmpresaContratos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_EmpresaContratos_TipoContratos_TipoContratoId] FOREIGN KEY ([TipoContratoId]) REFERENCES [TipoContratos] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250710204327_InsertEmpresaClienteContrato'
)
BEGIN
    CREATE TABLE [ClienteContratos] (
        [Id] int NOT NULL IDENTITY,
        [FechaConstitucion] datetime2 NULL,
        [RazonSocial] nvarchar(max) NULL,
        [DomicilioFiscal] nvarchar(max) NULL,
        [RFC] nvarchar(max) NULL,
        [NoNotario] int NULL,
        [Notario] nvarchar(max) NULL,
        [RepresentanteLegal] nvarchar(max) NULL,
        [Email] nvarchar(max) NULL,
        [PaginaWeb] nvarchar(max) NULL,
        [Deshabilitado] bit NOT NULL,
        [EmpresaContratoId] int NOT NULL,
        CONSTRAINT [PK_ClienteContratos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ClienteContratos_EmpresaContratos_EmpresaContratoId] FOREIGN KEY ([EmpresaContratoId]) REFERENCES [EmpresaContratos] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250710204327_InsertEmpresaClienteContrato'
)
BEGIN
    CREATE INDEX [IX_ClienteContratos_EmpresaContratoId] ON [ClienteContratos] ([EmpresaContratoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250710204327_InsertEmpresaClienteContrato'
)
BEGIN
    CREATE INDEX [IX_EmpresaContratos_TipoContratoId] ON [EmpresaContratos] ([TipoContratoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250710204327_InsertEmpresaClienteContrato'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250710204327_InsertEmpresaClienteContrato', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250715192547_AgregarTipoContratoClientes'
)
BEGIN
    ALTER TABLE [ClienteContratos] ADD [TipoContratoId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250715192547_AgregarTipoContratoClientes'
)
BEGIN
    CREATE INDEX [IX_ClienteContratos_TipoContratoId] ON [ClienteContratos] ([TipoContratoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250715192547_AgregarTipoContratoClientes'
)
BEGIN
    ALTER TABLE [ClienteContratos] ADD CONSTRAINT [FK_ClienteContratos_TipoContratos_TipoContratoId] FOREIGN KEY ([TipoContratoId]) REFERENCES [TipoContratos] ([Id]) ON DELETE NO ACTION;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250715192547_AgregarTipoContratoClientes'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250715192547_AgregarTipoContratoClientes', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250729170149_InsertarFechaInicioFechaFinContratos'
)
BEGIN
    ALTER TABLE [EmpresaContratos] ADD [FechaFin] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250729170149_InsertarFechaInicioFechaFinContratos'
)
BEGIN
    ALTER TABLE [EmpresaContratos] ADD [FechaInicio] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250729170149_InsertarFechaInicioFechaFinContratos'
)
BEGIN
    ALTER TABLE [ClienteContratos] ADD [FechaFin] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250729170149_InsertarFechaInicioFechaFinContratos'
)
BEGIN
    ALTER TABLE [ClienteContratos] ADD [FechaInicio] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250729170149_InsertarFechaInicioFechaFinContratos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250729170149_InsertarFechaInicioFechaFinContratos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250730195646_HistorialContratoGenerado'
)
BEGIN
    ALTER TABLE [EmpresaContratos] ADD [Estatus] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250730195646_HistorialContratoGenerado'
)
BEGIN
    ALTER TABLE [ClienteContratos] ADD [Estatus] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250730195646_HistorialContratoGenerado'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250730195646_HistorialContratoGenerado', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250730195925_ContratoGeneradoHistorial'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250730195925_ContratoGeneradoHistorial', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250730200949_ContratosHistorialesGenerados'
)
BEGIN
    CREATE TABLE [HistorialContratoGenerados] (
        [Id] int NOT NULL IDENTITY,
        [UsuarioGenerador] nvarchar(max) NOT NULL,
        [FechaGeneracion] datetime2 NOT NULL,
        [EmpresaContratoId] int NOT NULL,
        [ClienteContratoId] int NOT NULL,
        [NumeroContrato] nvarchar(max) NULL,
        [ArchivoGenerado] nvarchar(max) NULL,
        [Activo] bit NOT NULL,
        CONSTRAINT [PK_HistorialContratoGenerados] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_HistorialContratoGenerados_ClienteContratos_ClienteContratoId] FOREIGN KEY ([ClienteContratoId]) REFERENCES [ClienteContratos] ([Id]),
        CONSTRAINT [FK_HistorialContratoGenerados_EmpresaContratos_EmpresaContratoId] FOREIGN KEY ([EmpresaContratoId]) REFERENCES [EmpresaContratos] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250730200949_ContratosHistorialesGenerados'
)
BEGIN
    CREATE INDEX [IX_HistorialContratoGenerados_ClienteContratoId] ON [HistorialContratoGenerados] ([ClienteContratoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250730200949_ContratosHistorialesGenerados'
)
BEGIN
    CREATE INDEX [IX_HistorialContratoGenerados_EmpresaContratoId] ON [HistorialContratoGenerados] ([EmpresaContratoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250730200949_ContratosHistorialesGenerados'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250730200949_ContratosHistorialesGenerados', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801202119_SubTipoContrato'
)
BEGIN
    CREATE TABLE [SubTiposContrato] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(max) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Deshabilitado] bit NOT NULL,
        [TipoContratoId] int NOT NULL,
        CONSTRAINT [PK_SubTiposContrato] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_SubTiposContrato_TipoContratos_TipoContratoId] FOREIGN KEY ([TipoContratoId]) REFERENCES [TipoContratos] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801202119_SubTipoContrato'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado', N'Nombre', N'TipoContratoId') AND [object_id] = OBJECT_ID(N'[SubTiposContrato]'))
        SET IDENTITY_INSERT [SubTiposContrato] ON;
    EXEC(N'INSERT INTO [SubTiposContrato] ([Id], [Descripcion], [Deshabilitado], [Nombre], [TipoContratoId])
    VALUES (1, N'''', CAST(0 AS bit), N''Servicios de diseño de presentaciones'', 3),
    (2, N'''', CAST(0 AS bit), N''Servicios de evaluación de clientes y proveedores'', 3),
    (3, N'''', CAST(0 AS bit), N''Servicios profesionales'', 3),
    (4, N'''', CAST(0 AS bit), N''Servicios profesionales independientes'', 3),
    (5, N'''', CAST(0 AS bit), N''Servicios (“El Contrato”)'', 3),
    (6, N'''', CAST(0 AS bit), N''Servicios profesionales de asesoria en inversiones'', 3),
    (7, N'''', CAST(0 AS bit), N''Servicios profesionales de mantenimiento de software'', 3),
    (8, N'''', CAST(0 AS bit), N''Servicios profesionales de integración de expedientes para licitaciones'', 3),
    (9, N'''', CAST(0 AS bit), N''Servicios profesionales de asesoria legal'', 3),
    (10, N'''', CAST(0 AS bit), N''Asesoria Financiera'', 2),
    (11, N'''', CAST(0 AS bit), N''Asesoria en Recursos Humanos'', 2),
    (12, N'''', CAST(0 AS bit), N''Asesoría financiera y revisión fiscal'', 2),
    (13, N'''', CAST(0 AS bit), N''Capacitación y asesoria por la venta a clientes'', 2)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado', N'Nombre', N'TipoContratoId') AND [object_id] = OBJECT_ID(N'[SubTiposContrato]'))
        SET IDENTITY_INSERT [SubTiposContrato] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801202119_SubTipoContrato'
)
BEGIN
    EXEC(N'UPDATE [TipoContratos] SET [Descripcion] = N'''', [Nombre] = N''Asesoría''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801202119_SubTipoContrato'
)
BEGIN
    EXEC(N'UPDATE [TipoContratos] SET [Descripcion] = N''Prestación de servicios profesionales o técnicos'', [Nombre] = N''Servicios''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801202119_SubTipoContrato'
)
BEGIN
    EXEC(N'UPDATE [TipoContratos] SET [Descripcion] = N''Contrato por uso de marca registrada'', [Nombre] = N''Uso de Marca''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801202119_SubTipoContrato'
)
BEGIN
    EXEC(N'UPDATE [TipoContratos] SET [Descripcion] = N''Arrendamiento de activos generales'', [Nombre] = N''Arrendamiento Act.''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801202119_SubTipoContrato'
)
BEGIN
    EXEC(N'UPDATE [TipoContratos] SET [Descripcion] = N''Arrendamiento de tecnología e infraestructura'', [Nombre] = N''Arrendamiento TI''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801202119_SubTipoContrato'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado', N'Nombre') AND [object_id] = OBJECT_ID(N'[TipoContratos]'))
        SET IDENTITY_INSERT [TipoContratos] ON;
    EXEC(N'INSERT INTO [TipoContratos] ([Id], [Descripcion], [Deshabilitado], [Nombre])
    VALUES (7, N''Arrendamiento de oficinas físicas'', CAST(1 AS bit), N''Arrendamiento Ofi.'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado', N'Nombre') AND [object_id] = OBJECT_ID(N'[TipoContratos]'))
        SET IDENTITY_INSERT [TipoContratos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801202119_SubTipoContrato'
)
BEGIN
    CREATE INDEX [IX_SubTiposContrato_TipoContratoId] ON [SubTiposContrato] ([TipoContratoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801202119_SubTipoContrato'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250801202119_SubTipoContrato', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801223231_SubTipoContratoGeneradorContratosEmpresaCliente'
)
BEGIN
    ALTER TABLE [EmpresaContratos] ADD [SubTipoContratoId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801223231_SubTipoContratoGeneradorContratosEmpresaCliente'
)
BEGIN
    ALTER TABLE [ClienteContratos] ADD [SubTipoContratoId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250801223231_SubTipoContratoGeneradorContratosEmpresaCliente'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250801223231_SubTipoContratoGeneradorContratosEmpresaCliente', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250805023137_AddRelacionTipoRepresentacion'
)
BEGIN
    ALTER TABLE [EmpresaContratos] ADD [TipoRepresentacionId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250805023137_AddRelacionTipoRepresentacion'
)
BEGIN
    ALTER TABLE [ClienteContratos] ADD [TipoRepresentacionId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250805023137_AddRelacionTipoRepresentacion'
)
BEGIN
    CREATE TABLE [TipoRepresentaciones] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_TipoRepresentaciones] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250805023137_AddRelacionTipoRepresentacion'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[TipoRepresentaciones]'))
        SET IDENTITY_INSERT [TipoRepresentaciones] ON;
    EXEC(N'INSERT INTO [TipoRepresentaciones] ([Id], [Nombre])
    VALUES (1, N''Representante Legal''),
    (2, N''Apoderado Legal'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre') AND [object_id] = OBJECT_ID(N'[TipoRepresentaciones]'))
        SET IDENTITY_INSERT [TipoRepresentaciones] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250805023137_AddRelacionTipoRepresentacion'
)
BEGIN
    CREATE INDEX [IX_EmpresaContratos_TipoRepresentacionId] ON [EmpresaContratos] ([TipoRepresentacionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250805023137_AddRelacionTipoRepresentacion'
)
BEGIN
    CREATE INDEX [IX_ClienteContratos_TipoRepresentacionId] ON [ClienteContratos] ([TipoRepresentacionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250805023137_AddRelacionTipoRepresentacion'
)
BEGIN
    ALTER TABLE [ClienteContratos] ADD CONSTRAINT [FK_ClienteContratos_TipoRepresentaciones_TipoRepresentacionId] FOREIGN KEY ([TipoRepresentacionId]) REFERENCES [TipoRepresentaciones] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250805023137_AddRelacionTipoRepresentacion'
)
BEGIN
    ALTER TABLE [EmpresaContratos] ADD CONSTRAINT [FK_EmpresaContratos_TipoRepresentaciones_TipoRepresentacionId] FOREIGN KEY ([TipoRepresentacionId]) REFERENCES [TipoRepresentaciones] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250805023137_AddRelacionTipoRepresentacion'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250805023137_AddRelacionTipoRepresentacion', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251128195603_AddOficinaNullable'
)
BEGIN
    DECLARE @var78 sysname;
    SELECT @var78 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Empresas]') AND [c].[name] = N'RazonSocial');
    IF @var78 IS NOT NULL EXEC(N'ALTER TABLE [Empresas] DROP CONSTRAINT [' + @var78 + '];');
    ALTER TABLE [Empresas] ALTER COLUMN [RazonSocial] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251128195603_AddOficinaNullable'
)
BEGIN
    ALTER TABLE [ActivosFijos] ADD [OficinaId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251128195603_AddOficinaNullable'
)
BEGIN
    CREATE INDEX [IX_ActivosFijos_OficinaId] ON [ActivosFijos] ([OficinaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251128195603_AddOficinaNullable'
)
BEGIN
    ALTER TABLE [ActivosFijos] ADD CONSTRAINT [FK_ActivosFijos_Oficinas_OficinaId] FOREIGN KEY ([OficinaId]) REFERENCES [Oficinas] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251128195603_AddOficinaNullable'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251128195603_AddOficinaNullable', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE TABLE [TiposDocumento] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(100) NOT NULL,
        [Descripcion] nvarchar(max) NULL,
        CONSTRAINT [PK_TiposDocumento] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE TABLE [Documentos] (
        [Id] int NOT NULL IDENTITY,
        [AreaId] int NOT NULL,
        [TipoDocumentoId] int NOT NULL,
        [Titulo] nvarchar(200) NOT NULL,
        [Descripcion] nvarchar(max) NULL,
        [PalabrasClave] nvarchar(max) NULL,
        [RutaArchivo] nvarchar(max) NOT NULL,
        [VersionActual] nvarchar(max) NOT NULL,
        [Estatus] nvarchar(max) NOT NULL,
        [ResponsableId] nvarchar(max) NULL,
        [FechaPublicacion] datetime2 NOT NULL,
        [FechaRegistro] datetime2 NOT NULL,
        [ProximaRevision] datetime2 NULL,
        [Activo] bit NOT NULL,
        CONSTRAINT [PK_Documentos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Documentos_Areas_AreaId] FOREIGN KEY ([AreaId]) REFERENCES [Areas] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_Documentos_TiposDocumento_TipoDocumentoId] FOREIGN KEY ([TipoDocumentoId]) REFERENCES [TiposDocumento] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE TABLE [AuditoriasDocumentos] (
        [Id] int NOT NULL IDENTITY,
        [DocumentoId] int NOT NULL,
        [UsuarioId] nvarchar(max) NOT NULL,
        [Accion] nvarchar(max) NOT NULL,
        [Fecha] datetime2 NOT NULL,
        [Ip] nvarchar(max) NULL,
        CONSTRAINT [PK_AuditoriasDocumentos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AuditoriasDocumentos_Documentos_DocumentoId] FOREIGN KEY ([DocumentoId]) REFERENCES [Documentos] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE TABLE [DocumentosAdjuntos] (
        [Id] int NOT NULL IDENTITY,
        [DocumentoId] int NOT NULL,
        [NombreArchivo] nvarchar(max) NOT NULL,
        [RutaArchivo] nvarchar(max) NOT NULL,
        [Tipo] nvarchar(max) NOT NULL,
        [Fecha] datetime2 NOT NULL,
        CONSTRAINT [PK_DocumentosAdjuntos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DocumentosAdjuntos_Documentos_DocumentoId] FOREIGN KEY ([DocumentoId]) REFERENCES [Documentos] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE TABLE [DocumentosEtiquetas] (
        [Id] int NOT NULL IDENTITY,
        [DocumentoId] int NOT NULL,
        [Etiqueta] nvarchar(max) NOT NULL,
        CONSTRAINT [PK_DocumentosEtiquetas] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DocumentosEtiquetas_Documentos_DocumentoId] FOREIGN KEY ([DocumentoId]) REFERENCES [Documentos] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE TABLE [DocumentosRelaciones] (
        [Id] int NOT NULL IDENTITY,
        [DocumentoId] int NOT NULL,
        [RelacionadoId] int NOT NULL,
        [TipoRelacion] nvarchar(50) NOT NULL,
        CONSTRAINT [PK_DocumentosRelaciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DocumentosRelaciones_Documentos_DocumentoId] FOREIGN KEY ([DocumentoId]) REFERENCES [Documentos] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_DocumentosRelaciones_Documentos_RelacionadoId] FOREIGN KEY ([RelacionadoId]) REFERENCES [Documentos] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE TABLE [DocumentosVersiones] (
        [Id] int NOT NULL IDENTITY,
        [DocumentoId] int NOT NULL,
        [Version] nvarchar(max) NOT NULL,
        [RutaArchivo] nvarchar(max) NOT NULL,
        [Comentarios] nvarchar(max) NULL,
        [UsuarioId] nvarchar(max) NULL,
        [Fecha] datetime2 NOT NULL,
        CONSTRAINT [PK_DocumentosVersiones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DocumentosVersiones_Documentos_DocumentoId] FOREIGN KEY ([DocumentoId]) REFERENCES [Documentos] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE INDEX [IX_AuditoriasDocumentos_DocumentoId] ON [AuditoriasDocumentos] ([DocumentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE INDEX [IX_Documentos_AreaId] ON [Documentos] ([AreaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE INDEX [IX_Documentos_TipoDocumentoId] ON [Documentos] ([TipoDocumentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE INDEX [IX_DocumentosAdjuntos_DocumentoId] ON [DocumentosAdjuntos] ([DocumentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE INDEX [IX_DocumentosEtiquetas_DocumentoId] ON [DocumentosEtiquetas] ([DocumentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE INDEX [IX_DocumentosRelaciones_DocumentoId] ON [DocumentosRelaciones] ([DocumentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE INDEX [IX_DocumentosRelaciones_RelacionadoId] ON [DocumentosRelaciones] ([RelacionadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    CREATE INDEX [IX_DocumentosVersiones_DocumentoId] ON [DocumentosVersiones] ([DocumentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251201220428_ModuloPoliticas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251201220428_ModuloPoliticas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251203174304_AjustarColumnPrecio'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251203174304_AjustarColumnPrecio', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260108211520_NewFieldCantidades'
)
BEGIN
    ALTER TABLE [ActivosFijos] ADD [Cantidades] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260108211520_NewFieldCantidades'
)
BEGIN
    CREATE INDEX [IX_ClienteContratos_SubTipoContratoId] ON [ClienteContratos] ([SubTipoContratoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260108211520_NewFieldCantidades'
)
BEGIN
    ALTER TABLE [ClienteContratos] ADD CONSTRAINT [FK_ClienteContratos_SubTiposContrato_SubTipoContratoId] FOREIGN KEY ([SubTipoContratoId]) REFERENCES [SubTiposContrato] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260108211520_NewFieldCantidades'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260108211520_NewFieldCantidades', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    CREATE TABLE [EstatusDocumento] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(80) NOT NULL,
        [EsPublicable] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        CONSTRAINT [PK_EstatusDocumento] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    CREATE TABLE [TiposDocumento] (
        [Id] int NOT NULL,
        [Nombre] nvarchar(150) NOT NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_TiposDocumento] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    CREATE TABLE [Documentos] (
        [Id] int NOT NULL IDENTITY,
        [AreaId] int NOT NULL,
        [TipoDocumentoId] int NOT NULL,
        [Titulo] nvarchar(250) NOT NULL,
        [Descripcion] nvarchar(1000) NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [CreadoPorId] nvarchar(max) NULL,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [ModificadoPorId] nvarchar(max) NULL,
        [FechaModificacion] datetime2 NULL,
        CONSTRAINT [PK_Documentos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Documentos_Areas_AreaId] FOREIGN KEY ([AreaId]) REFERENCES [Areas] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_Documentos_TiposDocumento_TipoDocumentoId] FOREIGN KEY ([TipoDocumentoId]) REFERENCES [TiposDocumento] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    CREATE TABLE [DocumentoPalabrasClave] (
        [Id] int NOT NULL IDENTITY,
        [DocumentoId] int NOT NULL,
        [Palabra] nvarchar(80) NOT NULL,
        CONSTRAINT [PK_DocumentoPalabrasClave] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DocumentoPalabrasClave_Documentos_DocumentoId] FOREIGN KEY ([DocumentoId]) REFERENCES [Documentos] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    CREATE TABLE [DocumentoVersiones] (
        [Id] int NOT NULL IDENTITY,
        [DocumentoId] int NOT NULL,
        [Version] nvarchar(20) NOT NULL,
        [EstatusDocumentoId] int NOT NULL,
        [FechaPublicacion] datetime2 NULL,
        [Comentarios] nvarchar(1000) NULL,
        [NombreArchivo] nvarchar(260) NULL,
        [RutaArchivo] nvarchar(800) NULL,
        [MimeType] nvarchar(100) NULL,
        [TamanoBytes] bigint NULL,
        [EsActual] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [CreadoPorId] nvarchar(max) NULL,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_DocumentoVersiones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DocumentoVersiones_Documentos_DocumentoId] FOREIGN KEY ([DocumentoId]) REFERENCES [Documentos] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_DocumentoVersiones_EstatusDocumento_EstatusDocumentoId] FOREIGN KEY ([EstatusDocumentoId]) REFERENCES [EstatusDocumento] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    CREATE INDEX [IX_Documentos_AreaId] ON [Documentos] ([AreaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    CREATE INDEX [IX_Documentos_TipoDocumentoId] ON [Documentos] ([TipoDocumentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    CREATE INDEX [IX_Documentos_Titulo] ON [Documentos] ([Titulo]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    CREATE UNIQUE INDEX [IX_DocumentoPalabrasClave_DocumentoId_Palabra] ON [DocumentoPalabrasClave] ([DocumentoId], [Palabra]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    CREATE INDEX [IX_DocumentoPalabrasClave_Palabra] ON [DocumentoPalabrasClave] ([Palabra]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    CREATE UNIQUE INDEX [IX_DocumentoVersiones_DocumentoId_Version] ON [DocumentoVersiones] ([DocumentoId], [Version]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [IX_DocumentoVersiones_DocumentoId_EsActual] ON [DocumentoVersiones] ([DocumentoId], [EsActual]) WHERE [EsActual] = 1');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    CREATE INDEX [IX_DocumentoVersiones_EstatusDocumentoId] ON [DocumentoVersiones] ([EstatusDocumentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre', N'EsPublicable', N'Activo') AND [object_id] = OBJECT_ID(N'[EstatusDocumento]'))
        SET IDENTITY_INSERT [EstatusDocumento] ON;
    EXEC(N'INSERT INTO [EstatusDocumento] ([Id], [Nombre], [EsPublicable], [Activo])
    VALUES (1, N''Vigente'', CAST(1 AS bit), CAST(1 AS bit)),
    (2, N''Obsoleto'', CAST(0 AS bit), CAST(1 AS bit)),
    (3, N''En Revisión'', CAST(0 AS bit), CAST(1 AS bit))');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre', N'EsPublicable', N'Activo') AND [object_id] = OBJECT_ID(N'[EstatusDocumento]'))
        SET IDENTITY_INSERT [EstatusDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre', N'Activo') AND [object_id] = OBJECT_ID(N'[TiposDocumento]'))
        SET IDENTITY_INSERT [TiposDocumento] ON;
    EXEC(N'INSERT INTO [TiposDocumento] ([Id], [Nombre], [Activo])
    VALUES (1, N''Manuales'', CAST(1 AS bit)),
    (2, N''Procedimientos'', CAST(1 AS bit)),
    (3, N''Políticas'', CAST(1 AS bit)),
    (4, N''Reglamentos'', CAST(1 AS bit)),
    (5, N''Formatos'', CAST(1 AS bit)),
    (6, N''Diagramas'', CAST(1 AS bit)),
    (7, N''Referencias Normativas'', CAST(1 AS bit)),
    (8, N''Requerimientos'', CAST(1 AS bit)),
    (9, N''Manuales de Capacitación'', CAST(1 AS bit)),
    (10, N''Otros'', CAST(1 AS bit))');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Nombre', N'Activo') AND [object_id] = OBJECT_ID(N'[TiposDocumento]'))
        SET IDENTITY_INSERT [TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260112201254_InitDocumentos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260112201254_InitDocumentos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    ALTER TABLE [Documentos] ADD [EstatusDocumentoId] int NOT NULL DEFAULT 1;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    ALTER TABLE [Documentos] ADD [NombreArchivo] nvarchar(300) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    ALTER TABLE [Documentos] ADD [Observaciones] nvarchar(500) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    ALTER TABLE [Documentos] ADD [Responsable] nvarchar(150) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    ALTER TABLE [Documentos] ADD [RutaArchivo] nvarchar(500) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    ALTER TABLE [Documentos] ADD [Ubicacion] nvarchar(300) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-01-16T18:11:49.4218447-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-01-16T18:11:49.4218478-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-01-16T18:11:49.4218482-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-01-16T18:11:49.4218486-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-01-16T18:11:49.4218490-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-01-16T18:11:49.4218493-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-01-16T18:11:49.4218497-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-01-16T18:11:49.4218501-06:00''
    WHERE [Id] = 8;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-01-16T18:11:49.4218505-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-01-16T18:11:49.4218508-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    CREATE INDEX [IX_Documentos_AreaId_TipoDocumentoId_EstatusDocumentoId_Activo] ON [Documentos] ([AreaId], [TipoDocumentoId], [EstatusDocumentoId], [Activo]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    CREATE INDEX [IX_Documentos_EstatusDocumentoId] ON [Documentos] ([EstatusDocumentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    ALTER TABLE [Documentos] ADD CONSTRAINT [FK_Documentos_EstatusDocumento_EstatusDocumentoId] FOREIGN KEY ([EstatusDocumentoId]) REFERENCES [EstatusDocumento] ([Id]) ON DELETE NO ACTION;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260117001159_NuevosCamposDocumentos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260117001159_NuevosCamposDocumentos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    EXEC(N'DELETE FROM [TiposDocumento]
    WHERE [Id] = 8;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    CREATE TABLE [DocumentosAutorizaciones] (
        [Id] int NOT NULL IDENTITY,
        [DocumentoId] int NOT NULL,
        [Rol] nvarchar(20) NOT NULL,
        [Estado] nvarchar(20) NOT NULL DEFAULT N'PENDIENTE',
        [AutorizadoPorId] nvarchar(450) NULL,
        [Fecha] datetime2 NULL,
        [Comentario] nvarchar(500) NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_DocumentosAutorizaciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DocumentosAutorizaciones_AspNetUsers_AutorizadoPorId] FOREIGN KEY ([AutorizadoPorId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_DocumentosAutorizaciones_Documentos_DocumentoId] FOREIGN KEY ([DocumentoId]) REFERENCES [Documentos] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-02-06T18:43:11.4453481-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-02-06T18:43:11.4453497-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-02-06T18:43:11.4453499-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-02-06T18:43:11.4453500-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-02-06T18:43:11.4453501-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-02-06T18:43:11.4453503-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-02-06T18:43:11.4453504-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-02-06T18:43:11.4453505-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-02-06T18:43:11.4453507-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    CREATE INDEX [IX_DocumentosAutorizaciones_AutorizadoPorId] ON [DocumentosAutorizaciones] ([AutorizadoPorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    CREATE UNIQUE INDEX [IX_DocumentosAutorizaciones_DocumentoId_Rol] ON [DocumentosAutorizaciones] ([DocumentoId], [Rol]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260207004314_AddDocumentoAutorizaciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260207004314_AddDocumentoAutorizaciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305175342_AddModuloBanners'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Deshabilitado', N'Nombre', N'NombreNormalizado') AND [object_id] = OBJECT_ID(N'[Modulos]'))
        SET IDENTITY_INSERT [Modulos] ON;
    EXEC(N'INSERT INTO [Modulos] ([Id], [Categoria], [Deshabilitado], [Nombre], [NombreNormalizado])
    VALUES (25, N''erp'', 0, N''Banners'', N''banners'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Deshabilitado', N'Nombre', N'NombreNormalizado') AND [object_id] = OBJECT_ID(N'[Modulos]'))
        SET IDENTITY_INSERT [Modulos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305175342_AddModuloBanners'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T11:53:40.4798264-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305175342_AddModuloBanners'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T11:53:40.4798278-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305175342_AddModuloBanners'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T11:53:40.4798279-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305175342_AddModuloBanners'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T11:53:40.4798280-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305175342_AddModuloBanners'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T11:53:40.4798281-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305175342_AddModuloBanners'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T11:53:40.4798282-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305175342_AddModuloBanners'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T11:53:40.4798284-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305175342_AddModuloBanners'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T11:53:40.4798285-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305175342_AddModuloBanners'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T11:53:40.4798286-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305175342_AddModuloBanners'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260305175342_AddModuloBanners', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    CREATE TABLE [Banners] (
        [Id] int NOT NULL IDENTITY,
        [Titulo] nvarchar(150) NULL,
        [Descripcion] nvarchar(500) NULL,
        [NombreArchivo] nvarchar(300) NOT NULL,
        [RutaArchivo] nvarchar(500) NOT NULL,
        [VigenciaInicio] datetime2 NULL,
        [VigenciaFin] datetime2 NULL,
        [EsPermanente] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Orden] int NOT NULL DEFAULT 1,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [UsuarioCreadorId] nvarchar(450) NULL,
        CONSTRAINT [PK_Banners] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Banners_AspNetUsers_UsuarioCreadorId] FOREIGN KEY ([UsuarioCreadorId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T12:43:09.8232164-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T12:43:09.8232178-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T12:43:09.8232179-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T12:43:09.8232180-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T12:43:09.8232181-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T12:43:09.8232182-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T12:43:09.8232183-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T12:43:09.8232184-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T12:43:09.8232185-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    CREATE INDEX [IX_Banners_Activo_EsPermanente_Orden] ON [Banners] ([Activo], [EsPermanente], [Orden]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    CREATE INDEX [IX_Banners_UsuarioCreadorId] ON [Banners] ([UsuarioCreadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    CREATE INDEX [IX_Banners_VigenciaFin] ON [Banners] ([VigenciaFin]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    CREATE INDEX [IX_Banners_VigenciaInicio] ON [Banners] ([VigenciaInicio]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305184311_CreateBannersTable'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260305184311_CreateBannersTable', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    CREATE TABLE [HeaderImagenes] (
        [Id] int NOT NULL IDENTITY,
        [Temporada] nvarchar(80) NOT NULL,
        [Titulo] nvarchar(150) NULL,
        [Descripcion] nvarchar(500) NULL,
        [NombreArchivo] nvarchar(300) NOT NULL,
        [RutaArchivo] nvarchar(500) NOT NULL,
        [VigenciaInicio] datetime2 NULL,
        [VigenciaFin] datetime2 NULL,
        [EsPermanente] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Orden] int NOT NULL DEFAULT 1,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [UsuarioCreadorId] nvarchar(450) NULL,
        CONSTRAINT [PK_HeaderImagenes] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_HeaderImagenes_AspNetUsers_UsuarioCreadorId] FOREIGN KEY ([UsuarioCreadorId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T15:41:26.1824050-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T15:41:26.1824062-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T15:41:26.1824063-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T15:41:26.1824064-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T15:41:26.1824065-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T15:41:26.1824066-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T15:41:26.1824067-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T15:41:26.1824068-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-05T15:41:26.1824070-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    CREATE INDEX [IX_HeaderImagenes_Activo_EsPermanente_Orden_Temporada] ON [HeaderImagenes] ([Activo], [EsPermanente], [Orden], [Temporada]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    CREATE INDEX [IX_HeaderImagenes_UsuarioCreadorId] ON [HeaderImagenes] ([UsuarioCreadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    CREATE INDEX [IX_HeaderImagenes_VigenciaFin] ON [HeaderImagenes] ([VigenciaFin]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    CREATE INDEX [IX_HeaderImagenes_VigenciaInicio] ON [HeaderImagenes] ([VigenciaInicio]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260305214128_AddHeaderImagenes'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260305214128_AddHeaderImagenes', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260306200837_BuildManualesPoliticasIntranet'
)
BEGIN
    CREATE TABLE [ManualesPoliticasIntranet] (
        [Id] int NOT NULL IDENTITY,
        [Titulo] nvarchar(250) NOT NULL,
        [Descripcion] nvarchar(1000) NULL,
        [Tipo] nvarchar(50) NOT NULL,
        [ModoVisualizacion] nvarchar(50) NOT NULL,
        [CodigoHtml] nvarchar(max) NULL,
        [UrlExterna] nvarchar(500) NULL,
        [NombreArchivoPdf] nvarchar(250) NULL,
        [RutaArchivoPdf] nvarchar(500) NULL,
        [NombrePortada] nvarchar(250) NULL,
        [RutaPortada] nvarchar(500) NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Publicado] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Orden] int NOT NULL DEFAULT 1,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [UsuarioCreadorId] nvarchar(450) NULL,
        CONSTRAINT [PK_ManualesPoliticasIntranet] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ManualesPoliticasIntranet_AspNetUsers_UsuarioCreadorId] FOREIGN KEY ([UsuarioCreadorId]) REFERENCES [AspNetUsers] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260306200837_BuildManualesPoliticasIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-06T14:08:35.3099419-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260306200837_BuildManualesPoliticasIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-06T14:08:35.3099536-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260306200837_BuildManualesPoliticasIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-06T14:08:35.3099537-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260306200837_BuildManualesPoliticasIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-06T14:08:35.3099538-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260306200837_BuildManualesPoliticasIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-06T14:08:35.3099539-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260306200837_BuildManualesPoliticasIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-06T14:08:35.3099540-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260306200837_BuildManualesPoliticasIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-06T14:08:35.3099542-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260306200837_BuildManualesPoliticasIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-06T14:08:35.3099543-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260306200837_BuildManualesPoliticasIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-06T14:08:35.3099544-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260306200837_BuildManualesPoliticasIntranet'
)
BEGIN
    CREATE INDEX [IX_ManualesPoliticasIntranet_UsuarioCreadorId] ON [ManualesPoliticasIntranet] ([UsuarioCreadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260306200837_BuildManualesPoliticasIntranet'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260306200837_BuildManualesPoliticasIntranet', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    CREATE TABLE [PoliticasVacaciones] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(150) NOT NULL,
        [TipoVacacion] nvarchar(50) NOT NULL,
        [Descripcion] nvarchar(250) NULL,
        [Activo] bit NOT NULL,
        [FechaCreacion] datetime2 NOT NULL,
        CONSTRAINT [PK_PoliticasVacaciones] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    CREATE TABLE [PoliticasVacacionesDetalles] (
        [Id] int NOT NULL IDENTITY,
        [PoliticaVacacionId] int NOT NULL,
        [AniosAntiguedad] decimal(5,1) NOT NULL,
        [DiasVacaciones] decimal(5,1) NOT NULL,
        [PrimaVacacional] decimal(5,2) NOT NULL,
        [DiasAguinaldo] decimal(5,1) NOT NULL,
        [Orden] int NOT NULL,
        CONSTRAINT [PK_PoliticasVacacionesDetalles] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_PoliticasVacacionesDetalles_PoliticasVacaciones_PoliticaVacacionId] FOREIGN KEY ([PoliticaVacacionId]) REFERENCES [PoliticasVacaciones] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Descripcion', N'FechaCreacion', N'Nombre', N'TipoVacacion') AND [object_id] = OBJECT_ID(N'[PoliticasVacaciones]'))
        SET IDENTITY_INSERT [PoliticasVacaciones] ON;
    EXEC(N'INSERT INTO [PoliticasVacaciones] ([Id], [Activo], [Descripcion], [FechaCreacion], [Nombre], [TipoVacacion])
    VALUES (1, CAST(1 AS bit), N''Política legal vigente 2023'', ''2026-03-17T00:00:00.0000000'', N''Legal 2023'', N''Legales''),
    (2, CAST(1 AS bit), N''Política anual interna 2023'', ''2026-03-17T00:00:00.0000000'', N''Anual 2023'', N''Anuales'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Descripcion', N'FechaCreacion', N'Nombre', N'TipoVacacion') AND [object_id] = OBJECT_ID(N'[PoliticasVacaciones]'))
        SET IDENTITY_INSERT [PoliticasVacaciones] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T14:13:10.8118407-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T14:13:10.8118417-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T14:13:10.8118418-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T14:13:10.8118419-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T14:13:10.8118421-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T14:13:10.8118422-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T14:13:10.8118423-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T14:13:10.8118424-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T14:13:10.8118425-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'AniosAntiguedad', N'DiasAguinaldo', N'DiasVacaciones', N'Orden', N'PoliticaVacacionId', N'PrimaVacacional') AND [object_id] = OBJECT_ID(N'[PoliticasVacacionesDetalles]'))
        SET IDENTITY_INSERT [PoliticasVacacionesDetalles] ON;
    EXEC(N'INSERT INTO [PoliticasVacacionesDetalles] ([Id], [AniosAntiguedad], [DiasAguinaldo], [DiasVacaciones], [Orden], [PoliticaVacacionId], [PrimaVacacional])
    VALUES (1, 1.0, 15.0, 12.0, 1, 1, 0.25),
    (2, 2.0, 15.0, 14.0, 2, 1, 0.25),
    (3, 3.0, 15.0, 16.0, 3, 1, 0.25),
    (4, 4.0, 15.0, 18.0, 4, 1, 0.25),
    (5, 5.0, 15.0, 20.0, 5, 1, 0.25),
    (6, 6.0, 15.0, 22.0, 6, 1, 0.25),
    (7, 11.0, 15.0, 24.0, 7, 1, 0.25),
    (8, 16.0, 15.0, 26.0, 8, 1, 0.25),
    (9, 21.0, 15.0, 28.0, 9, 1, 0.25),
    (10, 26.0, 15.0, 30.0, 10, 1, 0.25),
    (11, 31.0, 15.0, 32.0, 11, 1, 0.25),
    (12, 36.0, 15.0, 34.0, 12, 1, 0.25),
    (13, 1.0, 15.0, 12.0, 1, 2, 0.25),
    (14, 2.0, 15.0, 12.0, 2, 2, 0.25),
    (15, 3.0, 15.0, 12.0, 3, 2, 0.25)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'AniosAntiguedad', N'DiasAguinaldo', N'DiasVacaciones', N'Orden', N'PoliticaVacacionId', N'PrimaVacacional') AND [object_id] = OBJECT_ID(N'[PoliticasVacacionesDetalles]'))
        SET IDENTITY_INSERT [PoliticasVacacionesDetalles] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    CREATE INDEX [IX_PoliticasVacacionesDetalles_PoliticaVacacionId] ON [PoliticasVacacionesDetalles] ([PoliticaVacacionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260317201313_AddPoliticasVacaciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260317201313_AddPoliticasVacaciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260318023102_ConfiguracionVacacion'
)
BEGIN
    CREATE TABLE [ConfiguracionesVacaciones] (
        [Id] int NOT NULL IDENTITY,
        [TipoVisualizacion] nvarchar(50) NOT NULL,
        [FechaActualizacion] datetime2 NOT NULL,
        CONSTRAINT [PK_ConfiguracionesVacaciones] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260318023102_ConfiguracionVacacion'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'FechaActualizacion', N'TipoVisualizacion') AND [object_id] = OBJECT_ID(N'[ConfiguracionesVacaciones]'))
        SET IDENTITY_INSERT [ConfiguracionesVacaciones] ON;
    EXEC(N'INSERT INTO [ConfiguracionesVacaciones] ([Id], [FechaActualizacion], [TipoVisualizacion])
    VALUES (1, ''2026-03-17T00:00:00.0000000'', N''LegalesProporcionales'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'FechaActualizacion', N'TipoVisualizacion') AND [object_id] = OBJECT_ID(N'[ConfiguracionesVacaciones]'))
        SET IDENTITY_INSERT [ConfiguracionesVacaciones] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260318023102_ConfiguracionVacacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T20:30:58.3196760-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260318023102_ConfiguracionVacacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T20:30:58.3196779-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260318023102_ConfiguracionVacacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T20:30:58.3196781-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260318023102_ConfiguracionVacacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T20:30:58.3196784-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260318023102_ConfiguracionVacacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T20:30:58.3196786-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260318023102_ConfiguracionVacacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T20:30:58.3196788-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260318023102_ConfiguracionVacacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T20:30:58.3196791-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260318023102_ConfiguracionVacacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T20:30:58.3196793-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260318023102_ConfiguracionVacacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-17T20:30:58.3196795-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260318023102_ConfiguracionVacacion'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260318023102_ConfiguracionVacacion', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    CREATE TABLE [Ausencias] (
        [Id] int NOT NULL IDENTITY,
        [EmpleadoId] int NULL,
        [TipoRegistro] nvarchar(20) NOT NULL,
        [Categoria] nvarchar(50) NOT NULL,
        [TipoAusencia] nvarchar(250) NULL,
        [TipoIncapacidad] nvarchar(100) NULL,
        [NumeroFolio] nvarchar(100) NULL,
        [FechaInicio] datetime2 NULL,
        [FechaFin] datetime2 NULL,
        [HoraInicio] time NULL,
        [HoraTermino] time NULL,
        [Horas] decimal(10,2) NULL,
        [DiasAporte] decimal(10,2) NULL,
        [FechaAplicacion] datetime2 NULL,
        [Suplencia] bit NOT NULL,
        [Estado] nvarchar(30) NOT NULL,
        [Comentario] nvarchar(1000) NULL,
        [FechaCreacion] datetime2 NOT NULL,
        [UsuarioCreadorId] nvarchar(450) NULL,
        CONSTRAINT [PK_Ausencias] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Ausencias_AspNetUsers_UsuarioCreadorId] FOREIGN KEY ([UsuarioCreadorId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_Ausencias_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T15:38:42.7079039-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T15:38:42.7079053-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T15:38:42.7079055-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T15:38:42.7079056-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T15:38:42.7079058-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T15:38:42.7079059-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T15:38:42.7079060-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T15:38:42.7079062-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T15:38:42.7079063-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    CREATE INDEX [IX_Ausencias_EmpleadoId] ON [Ausencias] ([EmpleadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    CREATE INDEX [IX_Ausencias_UsuarioCreadorId] ON [Ausencias] ([UsuarioCreadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319213847_AddAusencias'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260319213847_AddAusencias', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    DECLARE @var79 sysname;
    SELECT @var79 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Ausencias]') AND [c].[name] = N'TipoAusencia');
    IF @var79 IS NOT NULL EXEC(N'ALTER TABLE [Ausencias] DROP CONSTRAINT [' + @var79 + '];');
    ALTER TABLE [Ausencias] DROP COLUMN [TipoAusencia];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    DECLARE @var80 sysname;
    SELECT @var80 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Ausencias]') AND [c].[name] = N'TipoIncapacidad');
    IF @var80 IS NOT NULL EXEC(N'ALTER TABLE [Ausencias] DROP CONSTRAINT [' + @var80 + '];');
    ALTER TABLE [Ausencias] DROP COLUMN [TipoIncapacidad];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    EXEC sp_rename N'[Ausencias].[TipoRegistro]', N'TipoCaptura', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    EXEC sp_rename N'[Ausencias].[DiasAporte]', N'Dias', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    ALTER TABLE [Ausencias] ADD [TipoAusenciaId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    ALTER TABLE [Ausencias] ADD [TipoIncapacidadId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    CREATE TABLE [TiposAusencias] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(250) NOT NULL,
        [Activo] bit NOT NULL,
        [ManejaHoras] bit NOT NULL,
        [ManejaDias] bit NOT NULL,
        [Orden] int NOT NULL,
        CONSTRAINT [PK_TiposAusencias] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    CREATE TABLE [TiposIncapacidades] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(150) NOT NULL,
        [Activo] bit NOT NULL,
        [Orden] int NOT NULL,
        CONSTRAINT [PK_TiposIncapacidades] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'ManejaDias', N'ManejaHoras', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[TiposAusencias]'))
        SET IDENTITY_INSERT [TiposAusencias] ON;
    EXEC(N'INSERT INTO [TiposAusencias] ([Id], [Activo], [ManejaDias], [ManejaHoras], [Nombre], [Orden])
    VALUES (1, CAST(1 AS bit), CAST(0 AS bit), CAST(1 AS bit), N''Checada fuera de tiempo por instalación cerrada'', 1),
    (2, CAST(1 AS bit), CAST(0 AS bit), CAST(1 AS bit), N''Permiso llegada tardía'', 2),
    (3, CAST(1 AS bit), CAST(0 AS bit), CAST(1 AS bit), N''Permiso salida temprana'', 3),
    (4, CAST(1 AS bit), CAST(1 AS bit), CAST(0 AS bit), N''Permiso de ausencia'', 4),
    (5, CAST(1 AS bit), CAST(0 AS bit), CAST(1 AS bit), N''Permiso salida diligencia con regreso'', 5),
    (6, CAST(1 AS bit), CAST(0 AS bit), CAST(1 AS bit), N''Omisión de checada (no aplica para casos en donde se incumplan horarios laborales)'', 6),
    (7, CAST(1 AS bit), CAST(1 AS bit), CAST(0 AS bit), N''Permiso de paternidad'', 7),
    (8, CAST(1 AS bit), CAST(0 AS bit), CAST(1 AS bit), N''Cambio de hora de comida (especificar razón y horario tomado)'', 8),
    (9, CAST(1 AS bit), CAST(1 AS bit), CAST(0 AS bit), N''Permiso de ausencia por Fallecimiento de familiar'', 9),
    (10, CAST(1 AS bit), CAST(1 AS bit), CAST(0 AS bit), N''Permiso de ausencia médica justificada'', 10),
    (11, CAST(1 AS bit), CAST(0 AS bit), CAST(1 AS bit), N''Permiso diligencia sin regreso'', 11),
    (12, CAST(1 AS bit), CAST(1 AS bit), CAST(0 AS bit), N''Permiso de ausencia personal justificada'', 12),
    (13, CAST(1 AS bit), CAST(1 AS bit), CAST(0 AS bit), N''Permiso de ausencia por accidente justificado'', 13),
    (14, CAST(1 AS bit), CAST(1 AS bit), CAST(0 AS bit), N''Permiso para trabajar desde casa (HO)'', 14),
    (15, CAST(1 AS bit), CAST(0 AS bit), CAST(1 AS bit), N''Sin registro por falla de biométrico (sin luz y/o descompuesto)'', 15),
    (16, CAST(1 AS bit), CAST(1 AS bit), CAST(0 AS bit), N''Permiso sin goce de sueldo'', 16)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'ManejaDias', N'ManejaHoras', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[TiposAusencias]'))
        SET IDENTITY_INSERT [TiposAusencias] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T16:39:45.4048568-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T16:39:45.4048583-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T16:39:45.4048584-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T16:39:45.4048585-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T16:39:45.4048587-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T16:39:45.4048588-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T16:39:45.4048589-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T16:39:45.4048591-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-19T16:39:45.4048592-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[TiposIncapacidades]'))
        SET IDENTITY_INSERT [TiposIncapacidades] ON;
    EXEC(N'INSERT INTO [TiposIncapacidades] ([Id], [Activo], [Nombre], [Orden])
    VALUES (1, CAST(1 AS bit), N''Riesgo de trabajo'', 1),
    (2, CAST(1 AS bit), N''Enfermedad en general'', 2),
    (3, CAST(1 AS bit), N''Maternidad'', 3),
    (4, CAST(1 AS bit), N''Licencia por cuidados médicos de hijos diagnosticados con cáncer'', 4)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[TiposIncapacidades]'))
        SET IDENTITY_INSERT [TiposIncapacidades] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    CREATE INDEX [IX_Ausencias_TipoAusenciaId] ON [Ausencias] ([TipoAusenciaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    CREATE INDEX [IX_Ausencias_TipoIncapacidadId] ON [Ausencias] ([TipoIncapacidadId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    ALTER TABLE [Ausencias] ADD CONSTRAINT [FK_Ausencias_TiposAusencias_TipoAusenciaId] FOREIGN KEY ([TipoAusenciaId]) REFERENCES [TiposAusencias] ([Id]) ON DELETE NO ACTION;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    ALTER TABLE [Ausencias] ADD CONSTRAINT [FK_Ausencias_TiposIncapacidades_TipoIncapacidadId] FOREIGN KEY ([TipoIncapacidadId]) REFERENCES [TiposIncapacidades] ([Id]) ON DELETE NO ACTION;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319223948_AddAusenciasModule'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260319223948_AddAusenciasModule', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    EXEC sp_rename N'[Ausencias].[Estado]', N'EstadoTH', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    ALTER TABLE [Ausencias] ADD [EstadoJefeDirecto] nvarchar(30) NOT NULL DEFAULT N'';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    ALTER TABLE [Ausencias] ADD [FechaRevisionJefeDirecto] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    ALTER TABLE [Ausencias] ADD [FechaRevisionTH] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    ALTER TABLE [Ausencias] ADD [UsuarioJefeDirectoId] nvarchar(450) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    ALTER TABLE [Ausencias] ADD [UsuarioTHId] nvarchar(450) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T12:36:05.2310792-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T12:36:05.2310814-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T12:36:05.2310817-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T12:36:05.2310819-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T12:36:05.2310822-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T12:36:05.2310825-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T12:36:05.2310827-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T12:36:05.2310830-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T12:36:05.2310833-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    CREATE INDEX [IX_Ausencias_UsuarioJefeDirectoId] ON [Ausencias] ([UsuarioJefeDirectoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    CREATE INDEX [IX_Ausencias_UsuarioTHId] ON [Ausencias] ([UsuarioTHId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    ALTER TABLE [Ausencias] ADD CONSTRAINT [FK_Ausencias_AspNetUsers_UsuarioJefeDirectoId] FOREIGN KEY ([UsuarioJefeDirectoId]) REFERENCES [AspNetUsers] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    ALTER TABLE [Ausencias] ADD CONSTRAINT [FK_Ausencias_AspNetUsers_UsuarioTHId] FOREIGN KEY ([UsuarioTHId]) REFERENCES [AspNetUsers] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320183610_UpdateAusenciasFlujoAprobacion'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260320183610_UpdateAusenciasFlujoAprobacion', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    ALTER TABLE [Ausencias] ADD [JefeDirectoEmpleadoId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T14:10:13.0630116-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T14:10:13.0630134-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T14:10:13.0630136-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T14:10:13.0630137-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T14:10:13.0630139-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T14:10:13.0630141-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T14:10:13.0630143-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T14:10:13.0630145-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-20T14:10:13.0630146-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    CREATE INDEX [IX_Empleados_JefeId] ON [Empleados] ([JefeId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    CREATE INDEX [IX_Ausencias_JefeDirectoEmpleadoId] ON [Ausencias] ([JefeDirectoEmpleadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    ALTER TABLE [Ausencias] ADD CONSTRAINT [FK_Ausencias_Empleados_JefeDirectoEmpleadoId] FOREIGN KEY ([JefeDirectoEmpleadoId]) REFERENCES [Empleados] ([Id]) ON DELETE NO ACTION;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    ALTER TABLE [Empleados] ADD CONSTRAINT [FK_Empleados_Empleados_JefeId] FOREIGN KEY ([JefeId]) REFERENCES [Empleados] ([Id]) ON DELETE NO ACTION;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260320201020_RelacionEmpleadoJefeAusencias'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260320201020_RelacionEmpleadoJefeAusencias', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [EstadoJefeDirecto] nvarchar(max) NOT NULL DEFAULT N'';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [EstadoTH] nvarchar(max) NOT NULL DEFAULT N'';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [FechaRevisionJefeDirecto] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [FechaRevisionTH] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [JefeDirectoEmpleadoId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [UsuarioJefeDirectoId] nvarchar(450) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [UsuarioTHId] nvarchar(450) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-24T13:18:21.4168541-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-24T13:18:21.4168554-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-24T13:18:21.4168554-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-24T13:18:21.4168555-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-24T13:18:21.4168556-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-24T13:18:21.4168557-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-24T13:18:21.4168558-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-24T13:18:21.4168559-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-24T13:18:21.4168560-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    CREATE INDEX [IX_SolicitudesVacaciones_JefeDirectoEmpleadoId] ON [SolicitudesVacaciones] ([JefeDirectoEmpleadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    CREATE INDEX [IX_SolicitudesVacaciones_UsuarioJefeDirectoId] ON [SolicitudesVacaciones] ([UsuarioJefeDirectoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    CREATE INDEX [IX_SolicitudesVacaciones_UsuarioTHId] ON [SolicitudesVacaciones] ([UsuarioTHId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD CONSTRAINT [FK_SolicitudesVacaciones_AspNetUsers_UsuarioJefeDirectoId] FOREIGN KEY ([UsuarioJefeDirectoId]) REFERENCES [AspNetUsers] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD CONSTRAINT [FK_SolicitudesVacaciones_AspNetUsers_UsuarioTHId] FOREIGN KEY ([UsuarioTHId]) REFERENCES [AspNetUsers] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD CONSTRAINT [FK_SolicitudesVacaciones_Empleados_JefeDirectoEmpleadoId] FOREIGN KEY ([JefeDirectoEmpleadoId]) REFERENCES [Empleados] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260324191823_FixSolicitudesVacaciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260324191823_FixSolicitudesVacaciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [DescuentoAnticipadoAplicado] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [DiasAnticipadosPendientesDescuento] decimal(18,2) NOT NULL DEFAULT 0.0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [EsVacacionAnticipada] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [FechaAplicacionDescuentoAnticipado] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T13:22:14.1555133-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T13:22:14.1555151-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T13:22:14.1555153-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T13:22:14.1555155-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T13:22:14.1555156-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T13:22:14.1555158-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T13:22:14.1555159-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T13:22:14.1555161-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T13:22:14.1555162-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327192217_VacacionesAnticipadasSolicitud'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260327192217_VacacionesAnticipadasSolicitud', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327212124_DocumentosAusencias'
)
BEGIN
    CREATE TABLE [AusenciasDocumentos] (
        [Id] int NOT NULL IDENTITY,
        [AusenciaId] int NOT NULL,
        [NombreOriginal] nvarchar(max) NOT NULL,
        [NombreGuardado] nvarchar(max) NOT NULL,
        [RutaArchivo] nvarchar(max) NOT NULL,
        [Extension] nvarchar(max) NOT NULL,
        [TamanioBytes] bigint NOT NULL,
        [UsuarioCreadorId] nvarchar(max) NOT NULL,
        [FechaCreacion] datetime2 NOT NULL,
        CONSTRAINT [PK_AusenciasDocumentos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AusenciasDocumentos_Ausencias_AusenciaId] FOREIGN KEY ([AusenciaId]) REFERENCES [Ausencias] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327212124_DocumentosAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:21:12.3053856-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327212124_DocumentosAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:21:12.3053866-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327212124_DocumentosAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:21:12.3053867-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327212124_DocumentosAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:21:12.3053868-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327212124_DocumentosAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:21:12.3053869-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327212124_DocumentosAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:21:12.3053870-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327212124_DocumentosAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:21:12.3053872-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327212124_DocumentosAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:21:12.3053873-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327212124_DocumentosAusencias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:21:12.3053874-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327212124_DocumentosAusencias'
)
BEGIN
    CREATE INDEX [IX_AusenciasDocumentos_AusenciaId] ON [AusenciasDocumentos] ([AusenciaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327212124_DocumentosAusencias'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260327212124_DocumentosAusencias', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    DECLARE @var81 sysname;
    SELECT @var81 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[AusenciasDocumentos]') AND [c].[name] = N'UsuarioCreadorId');
    IF @var81 IS NOT NULL EXEC(N'ALTER TABLE [AusenciasDocumentos] DROP CONSTRAINT [' + @var81 + '];');
    ALTER TABLE [AusenciasDocumentos] ALTER COLUMN [UsuarioCreadorId] nvarchar(450) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    DECLARE @var82 sysname;
    SELECT @var82 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[AusenciasDocumentos]') AND [c].[name] = N'RutaArchivo');
    IF @var82 IS NOT NULL EXEC(N'ALTER TABLE [AusenciasDocumentos] DROP CONSTRAINT [' + @var82 + '];');
    ALTER TABLE [AusenciasDocumentos] ALTER COLUMN [RutaArchivo] nvarchar(500) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    DECLARE @var83 sysname;
    SELECT @var83 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[AusenciasDocumentos]') AND [c].[name] = N'NombreOriginal');
    IF @var83 IS NOT NULL EXEC(N'ALTER TABLE [AusenciasDocumentos] DROP CONSTRAINT [' + @var83 + '];');
    ALTER TABLE [AusenciasDocumentos] ALTER COLUMN [NombreOriginal] nvarchar(260) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    DECLARE @var84 sysname;
    SELECT @var84 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[AusenciasDocumentos]') AND [c].[name] = N'NombreGuardado');
    IF @var84 IS NOT NULL EXEC(N'ALTER TABLE [AusenciasDocumentos] DROP CONSTRAINT [' + @var84 + '];');
    ALTER TABLE [AusenciasDocumentos] ALTER COLUMN [NombreGuardado] nvarchar(260) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    DECLARE @var85 sysname;
    SELECT @var85 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[AusenciasDocumentos]') AND [c].[name] = N'Extension');
    IF @var85 IS NOT NULL EXEC(N'ALTER TABLE [AusenciasDocumentos] DROP CONSTRAINT [' + @var85 + '];');
    ALTER TABLE [AusenciasDocumentos] ALTER COLUMN [Extension] nvarchar(10) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:48:34.7602308-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:48:34.7602320-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:48:34.7602321-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:48:34.7602322-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:48:34.7602323-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:48:34.7602324-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:48:34.7602325-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:48:34.7602326-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-03-27T15:48:34.7602327-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260327214837_RelacionDocumentos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260327214837_RelacionDocumentos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    CREATE TABLE [ComunicadosInternos] (
        [Id] int NOT NULL IDENTITY,
        [Titulo] nvarchar(250) NOT NULL,
        [Descripcion] nvarchar(1000) NULL,
        [FechaPublicacion] datetime2 NOT NULL,
        [RutaArchivo] nvarchar(500) NOT NULL,
        [NombreArchivo] nvarchar(255) NULL,
        [ExtensionArchivo] nvarchar(20) NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [CreadoPorId] nvarchar(450) NULL,
        [FechaModificacion] datetime2 NULL,
        [ModificadoPorId] nvarchar(450) NULL,
        CONSTRAINT [PK_ComunicadosInternos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ComunicadosInternos_AspNetUsers_CreadoPorId] FOREIGN KEY ([CreadoPorId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ComunicadosInternos_AspNetUsers_ModificadoPorId] FOREIGN KEY ([ModificadoPorId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T16:27:09.9371785-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T16:27:09.9371795-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T16:27:09.9371796-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T16:27:09.9371797-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T16:27:09.9371798-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T16:27:09.9371799-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T16:27:09.9371800-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T16:27:09.9371801-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T16:27:09.9371802-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    CREATE INDEX [IX_ComunicadosInternos_Activo_FechaPublicacion] ON [ComunicadosInternos] ([Activo], [FechaPublicacion]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    CREATE INDEX [IX_ComunicadosInternos_CreadoPorId] ON [ComunicadosInternos] ([CreadoPorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    CREATE INDEX [IX_ComunicadosInternos_FechaPublicacion] ON [ComunicadosInternos] ([FechaPublicacion]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    CREATE INDEX [IX_ComunicadosInternos_ModificadoPorId] ON [ComunicadosInternos] ([ModificadoPorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    CREATE INDEX [IX_ComunicadosInternos_Titulo] ON [ComunicadosInternos] ([Titulo]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406222712_AddComunicadosInternos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260406222712_AddComunicadosInternos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    DROP INDEX [IX_ComunicadosInternos_Activo_FechaPublicacion] ON [ComunicadosInternos];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    ALTER TABLE [ComunicadosInternos] ADD [HoraPublicacion] time NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    ALTER TABLE [ComunicadosInternos] ADD [Publicado] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:21:23.1360166-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:21:23.1360180-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:21:23.1360181-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:21:23.1360182-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:21:23.1360183-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:21:23.1360183-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:21:23.1360184-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:21:23.1360185-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:21:23.1360186-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    CREATE INDEX [IX_ComunicadosInternos_Activo_Publicado_FechaPublicacion] ON [ComunicadosInternos] ([Activo], [Publicado], [FechaPublicacion]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406232125_AddPublicadoYHoraComunicados'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260406232125_AddPublicadoYHoraComunicados', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406233815_AddEsPermanenteComunicados'
)
BEGIN
    ALTER TABLE [ComunicadosInternos] ADD [EsPermanente] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406233815_AddEsPermanenteComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:38:14.1087329-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406233815_AddEsPermanenteComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:38:14.1087338-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406233815_AddEsPermanenteComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:38:14.1087339-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406233815_AddEsPermanenteComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:38:14.1087340-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406233815_AddEsPermanenteComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:38:14.1087341-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406233815_AddEsPermanenteComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:38:14.1087342-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406233815_AddEsPermanenteComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:38:14.1087343-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406233815_AddEsPermanenteComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:38:14.1087344-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406233815_AddEsPermanenteComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T17:38:14.1087344-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260406233815_AddEsPermanenteComunicados'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260406233815_AddEsPermanenteComunicados', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407001955_AddPortadaComunicados'
)
BEGIN
    ALTER TABLE [ComunicadosInternos] ADD [NombrePortada] nvarchar(255) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407001955_AddPortadaComunicados'
)
BEGIN
    ALTER TABLE [ComunicadosInternos] ADD [RutaPortada] nvarchar(500) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407001955_AddPortadaComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T18:19:53.3994847-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407001955_AddPortadaComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T18:19:53.3994860-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407001955_AddPortadaComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T18:19:53.3994861-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407001955_AddPortadaComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T18:19:53.3994862-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407001955_AddPortadaComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T18:19:53.3994862-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407001955_AddPortadaComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T18:19:53.3994863-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407001955_AddPortadaComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T18:19:53.3994864-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407001955_AddPortadaComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T18:19:53.3994865-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407001955_AddPortadaComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-06T18:19:53.3994866-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407001955_AddPortadaComunicados'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260407001955_AddPortadaComunicados', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    CREATE TABLE [EventosIntranet] (
        [Id] int NOT NULL IDENTITY,
        [Titulo] nvarchar(250) NOT NULL,
        [Descripcion] nvarchar(2000) NULL,
        [TipoEvento] nvarchar(100) NULL,
        [FechaEvento] datetime2 NOT NULL,
        [HoraEvento] time NULL,
        [FechaPublicacionProgramada] datetime2 NULL,
        [Publicado] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [EsProgramado] bit NOT NULL DEFAULT CAST(0 AS bit),
        [RequiereGeolocalizacion] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Region] nvarchar(200) NULL,
        [UrlFormulario] nvarchar(500) NULL,
        [TextoBoton] nvarchar(50) NULL,
        [RutaPortada] nvarchar(500) NULL,
        [NombrePortada] nvarchar(255) NULL,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [CreadoPorId] nvarchar(450) NULL,
        [FechaModificacion] datetime2 NULL,
        [ModificadoPorId] nvarchar(450) NULL,
        CONSTRAINT [PK_EventosIntranet] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_EventosIntranet_AspNetUsers_CreadoPorId] FOREIGN KEY ([CreadoPorId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_EventosIntranet_AspNetUsers_ModificadoPorId] FOREIGN KEY ([ModificadoPorId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-07T15:49:32.9537222-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-07T15:49:32.9537235-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-07T15:49:32.9537236-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-07T15:49:32.9537237-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-07T15:49:32.9537238-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-07T15:49:32.9537239-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-07T15:49:32.9537240-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-07T15:49:32.9537240-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-07T15:49:32.9537241-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    CREATE INDEX [IX_EventosIntranet_Activo_Publicado_FechaEvento] ON [EventosIntranet] ([Activo], [Publicado], [FechaEvento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    CREATE INDEX [IX_EventosIntranet_CreadoPorId] ON [EventosIntranet] ([CreadoPorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    CREATE INDEX [IX_EventosIntranet_ModificadoPorId] ON [EventosIntranet] ([ModificadoPorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260407214935_AddEventosIntranet'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260407214935_AddEventosIntranet', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    ALTER TABLE [EventosIntranet] ADD [FechaNotificacion] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    ALTER TABLE [EventosIntranet] ADD [NotificacionEnviada] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    ALTER TABLE [ComunicadosInternos] ADD [FechaNotificacion] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    ALTER TABLE [ComunicadosInternos] ADD [NotificacionEnviada] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-08T15:56:18.5595166-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-08T15:56:18.5595172-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-08T15:56:18.5595174-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-08T15:56:18.5595175-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-08T15:56:18.5595176-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-08T15:56:18.5595177-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-08T15:56:18.5595178-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-08T15:56:18.5595179-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-08T15:56:18.5595180-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260408215621_AddNotificacionEnviadaToComunicados'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260408215621_AddNotificacionEnviadaToComunicados', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260429231044_AddHistorialVacacionesVencidas'
)
BEGIN
    CREATE TABLE [HistorialVacacionesVencidas] (
        [Id] int NOT NULL IDENTITY,
        [EmpleadoId] int NOT NULL,
        [FechaGeneracion] datetime2 NOT NULL,
        [FechaVencimiento] datetime2 NOT NULL,
        [DiasVencidos] decimal(10,2) NOT NULL,
        [Periodo] nvarchar(150) NOT NULL,
        [Causa] nvarchar(500) NOT NULL,
        CONSTRAINT [PK_HistorialVacacionesVencidas] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_HistorialVacacionesVencidas_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260429231044_AddHistorialVacacionesVencidas'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-29T17:10:41.4921716-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260429231044_AddHistorialVacacionesVencidas'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-29T17:10:41.4921729-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260429231044_AddHistorialVacacionesVencidas'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-29T17:10:41.4921730-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260429231044_AddHistorialVacacionesVencidas'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-29T17:10:41.4921731-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260429231044_AddHistorialVacacionesVencidas'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-29T17:10:41.4921733-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260429231044_AddHistorialVacacionesVencidas'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-29T17:10:41.4921734-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260429231044_AddHistorialVacacionesVencidas'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-29T17:10:41.4921735-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260429231044_AddHistorialVacacionesVencidas'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-29T17:10:41.4921736-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260429231044_AddHistorialVacacionesVencidas'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-04-29T17:10:41.4921737-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260429231044_AddHistorialVacacionesVencidas'
)
BEGIN
    CREATE INDEX [IX_HistorialVacacionesVencidas_EmpleadoId] ON [HistorialVacacionesVencidas] ([EmpleadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260429231044_AddHistorialVacacionesVencidas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260429231044_AddHistorialVacacionesVencidas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    ALTER TABLE [ManualesPoliticasIntranet] ADD [PublicacionGeneral] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    CREATE TABLE [ManualPoliticaAreas] (
        [Id] int NOT NULL IDENTITY,
        [ManualPoliticaIntranetId] int NOT NULL,
        [AreaId] int NOT NULL,
        CONSTRAINT [PK_ManualPoliticaAreas] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ManualPoliticaAreas_Areas_AreaId] FOREIGN KEY ([AreaId]) REFERENCES [Areas] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_ManualPoliticaAreas_ManualesPoliticasIntranet_ManualPoliticaIntranetId] FOREIGN KEY ([ManualPoliticaIntranetId]) REFERENCES [ManualesPoliticasIntranet] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-05T17:06:53.2876551-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-05T17:06:53.2876567-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-05T17:06:53.2876568-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-05T17:06:53.2876569-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-05T17:06:53.2876570-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-05T17:06:53.2876571-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-05T17:06:53.2876572-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-05T17:06:53.2876573-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-05T17:06:53.2876574-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    CREATE INDEX [IX_ManualPoliticaAreas_AreaId] ON [ManualPoliticaAreas] ([AreaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    CREATE INDEX [IX_ManualPoliticaAreas_ManualPoliticaIntranetId] ON [ManualPoliticaAreas] ([ManualPoliticaIntranetId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260505230659_AgregarPublicacionPorAreasManuales'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260505230659_AgregarPublicacionPorAreasManuales', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513181154_AddIntranetActividades'
)
BEGIN
    CREATE TABLE [IntranetActividades] (
        [Id] int NOT NULL IDENTITY,
        [UserId] nvarchar(max) NULL,
        [UserName] nvarchar(max) NULL,
        [NombreEmpleado] nvarchar(max) NULL,
        [TipoEvento] nvarchar(max) NOT NULL,
        [Modulo] nvarchar(max) NOT NULL,
        [Ruta] nvarchar(max) NOT NULL,
        [FechaHora] datetime2 NOT NULL,
        [Ip] nvarchar(max) NULL,
        [UserAgent] nvarchar(max) NULL,
        CONSTRAINT [PK_IntranetActividades] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513181154_AddIntranetActividades'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T12:11:52.6638837-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513181154_AddIntranetActividades'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T12:11:52.6638846-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513181154_AddIntranetActividades'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T12:11:52.6638847-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513181154_AddIntranetActividades'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T12:11:52.6638848-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513181154_AddIntranetActividades'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T12:11:52.6638849-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513181154_AddIntranetActividades'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T12:11:52.6638850-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513181154_AddIntranetActividades'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T12:11:52.6638851-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513181154_AddIntranetActividades'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T12:11:52.6638852-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513181154_AddIntranetActividades'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T12:11:52.6638853-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513181154_AddIntranetActividades'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260513181154_AddIntranetActividades', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514011154_AddIntranetAuditorias'
)
BEGIN
    CREATE TABLE [IntranetAuditorias] (
        [Id] int NOT NULL IDENTITY,
        [UsuarioEjecutorId] nvarchar(max) NULL,
        [UsuarioEjecutor] nvarchar(max) NULL,
        [Modulo] nvarchar(max) NOT NULL,
        [Accion] nvarchar(max) NOT NULL,
        [Entidad] nvarchar(max) NULL,
        [RegistroId] nvarchar(max) NULL,
        [RegistroNombre] nvarchar(max) NULL,
        [CampoModificado] nvarchar(max) NULL,
        [ValorAnterior] nvarchar(max) NULL,
        [ValorNuevo] nvarchar(max) NULL,
        [FechaHora] datetime2 NOT NULL,
        [Ip] nvarchar(max) NULL,
        [UserAgent] nvarchar(max) NULL,
        [Latitud] decimal(18,2) NULL,
        [Longitud] decimal(18,2) NULL,
        CONSTRAINT [PK_IntranetAuditorias] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514011154_AddIntranetAuditorias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T19:11:53.0008184-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514011154_AddIntranetAuditorias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T19:11:53.0008195-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514011154_AddIntranetAuditorias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T19:11:53.0008196-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514011154_AddIntranetAuditorias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T19:11:53.0008197-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514011154_AddIntranetAuditorias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T19:11:53.0008198-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514011154_AddIntranetAuditorias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T19:11:53.0008199-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514011154_AddIntranetAuditorias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T19:11:53.0008200-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514011154_AddIntranetAuditorias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T19:11:53.0008200-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514011154_AddIntranetAuditorias'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-13T19:11:53.0008201-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514011154_AddIntranetAuditorias'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260514011154_AddIntranetAuditorias', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514230457_AddCoordenadasIntranetActividad'
)
BEGIN
    ALTER TABLE [IntranetActividades] ADD [Latitud] decimal(18,2) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514230457_AddCoordenadasIntranetActividad'
)
BEGIN
    ALTER TABLE [IntranetActividades] ADD [Longitud] decimal(18,2) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514230457_AddCoordenadasIntranetActividad'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-14T17:04:51.9647159-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514230457_AddCoordenadasIntranetActividad'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-14T17:04:51.9647186-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514230457_AddCoordenadasIntranetActividad'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-14T17:04:51.9647188-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514230457_AddCoordenadasIntranetActividad'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-14T17:04:51.9647189-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514230457_AddCoordenadasIntranetActividad'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-14T17:04:51.9647191-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514230457_AddCoordenadasIntranetActividad'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-14T17:04:51.9647192-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514230457_AddCoordenadasIntranetActividad'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-14T17:04:51.9647194-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514230457_AddCoordenadasIntranetActividad'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-14T17:04:51.9647195-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514230457_AddCoordenadasIntranetActividad'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-14T17:04:51.9647196-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260514230457_AddCoordenadasIntranetActividad'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260514230457_AddCoordenadasIntranetActividad', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518214126_AgregarCategoriasActivosFijos'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado') AND [object_id] = OBJECT_ID(N'[CategoriasActivosFijos]'))
        SET IDENTITY_INSERT [CategoriasActivosFijos] ON;
    EXEC(N'INSERT INTO [CategoriasActivosFijos] ([Id], [Descripcion], [Deshabilitado])
    VALUES (4, N''Archiveros'', 0),
    (5, N''Escritorios y mesas'', 0),
    (6, N''Estaciones'', 0),
    (7, N''Extintores'', 0),
    (8, N''Línea blanca'', 0),
    (9, N''Pingüinos y ventiladores'', 0),
    (10, N''Sillas'', 0),
    (11, N''Decoración'', 0),
    (12, N''Otros '', 0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Descripcion', N'Deshabilitado') AND [object_id] = OBJECT_ID(N'[CategoriasActivosFijos]'))
        SET IDENTITY_INSERT [CategoriasActivosFijos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518214126_AgregarCategoriasActivosFijos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T15:41:24.0188081-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518214126_AgregarCategoriasActivosFijos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T15:41:24.0188093-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518214126_AgregarCategoriasActivosFijos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T15:41:24.0188094-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518214126_AgregarCategoriasActivosFijos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T15:41:24.0188095-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518214126_AgregarCategoriasActivosFijos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T15:41:24.0188096-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518214126_AgregarCategoriasActivosFijos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T15:41:24.0188097-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518214126_AgregarCategoriasActivosFijos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T15:41:24.0188098-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518214126_AgregarCategoriasActivosFijos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T15:41:24.0188098-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518214126_AgregarCategoriasActivosFijos'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T15:41:24.0188099-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518214126_AgregarCategoriasActivosFijos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260518214126_AgregarCategoriasActivosFijos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518221049_AgregarArchivoAdjuntoActivoFijo'
)
BEGIN
    ALTER TABLE [ActivosFijos] ADD [ArchivoAdjunto] nvarchar(300) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518221049_AgregarArchivoAdjuntoActivoFijo'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T16:10:47.3921073-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518221049_AgregarArchivoAdjuntoActivoFijo'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T16:10:47.3921089-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518221049_AgregarArchivoAdjuntoActivoFijo'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T16:10:47.3921091-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518221049_AgregarArchivoAdjuntoActivoFijo'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T16:10:47.3921092-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518221049_AgregarArchivoAdjuntoActivoFijo'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T16:10:47.3921093-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518221049_AgregarArchivoAdjuntoActivoFijo'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T16:10:47.3921093-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518221049_AgregarArchivoAdjuntoActivoFijo'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T16:10:47.3921094-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518221049_AgregarArchivoAdjuntoActivoFijo'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T16:10:47.3921095-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518221049_AgregarArchivoAdjuntoActivoFijo'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-18T16:10:47.3921096-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260518221049_AgregarArchivoAdjuntoActivoFijo'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260518221049_AgregarArchivoAdjuntoActivoFijo', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    CREATE TABLE [NotificacionesIntranet] (
        [Id] int NOT NULL IDENTITY,
        [Titulo] nvarchar(150) NOT NULL,
        [Descripcion] nvarchar(500) NULL,
        [Tipo] nvarchar(50) NOT NULL,
        [Modulo] nvarchar(100) NULL,
        [Url] nvarchar(300) NULL,
        [Icono] nvarchar(80) NOT NULL,
        [FechaPublicacion] datetime2 NOT NULL,
        [Activa] bit NOT NULL,
        [UserIdCreador] nvarchar(450) NULL,
        CONSTRAINT [PK_NotificacionesIntranet] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NotificacionesIntranet_AspNetUsers_UserIdCreador] FOREIGN KEY ([UserIdCreador]) REFERENCES [AspNetUsers] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    CREATE TABLE [NotificacionesIntranetUsuarios] (
        [Id] int NOT NULL IDENTITY,
        [NotificacionIntranetId] int NOT NULL,
        [UserId] nvarchar(450) NOT NULL,
        [Leida] bit NOT NULL,
        [FechaLectura] datetime2 NULL,
        [FechaCreacion] datetime2 NOT NULL,
        CONSTRAINT [PK_NotificacionesIntranetUsuarios] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NotificacionesIntranetUsuarios_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]),
        CONSTRAINT [FK_NotificacionesIntranetUsuarios_NotificacionesIntranet_NotificacionIntranetId] FOREIGN KEY ([NotificacionIntranetId]) REFERENCES [NotificacionesIntranet] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-19T16:41:12.5616336-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-19T16:41:12.5616346-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-19T16:41:12.5616347-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-19T16:41:12.5616348-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-19T16:41:12.5616348-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-19T16:41:12.5616354-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-19T16:41:12.5616355-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-19T16:41:12.5616356-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-19T16:41:12.5616356-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    CREATE INDEX [IX_NotificacionesIntranet_UserIdCreador] ON [NotificacionesIntranet] ([UserIdCreador]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    CREATE INDEX [IX_NotificacionesIntranetUsuarios_NotificacionIntranetId] ON [NotificacionesIntranetUsuarios] ([NotificacionIntranetId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    CREATE INDEX [IX_NotificacionesIntranetUsuarios_UserId] ON [NotificacionesIntranetUsuarios] ([UserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260519224114_AddNotificacionesIntranet'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260519224114_AddNotificacionesIntranet', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado'
)
BEGIN
    ALTER TABLE [Empleados] ADD [FechaImportacionSaldoVacaciones] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado'
)
BEGIN
    ALTER TABLE [Empleados] ADD [SaldoVacacionesImportado] decimal(18,2) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-26T15:42:24.9098242-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-26T15:42:24.9098251-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-26T15:42:24.9098252-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-26T15:42:24.9098253-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-26T15:42:24.9098253-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-26T15:42:24.9098254-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-26T15:42:24.9098255-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-26T15:42:24.9098256-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-05-26T15:42:24.9098256-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260526214226_AgregarSaldoVacacionesImportadoEmpleado', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602190607_AddCorreosDominios'
)
BEGIN
    CREATE TABLE [CorreosDominios] (
        [Id] int NOT NULL IDENTITY,
        [Correo] nvarchar(max) NULL,
        [Dominio] nvarchar(max) NULL,
        [Descripcion] nvarchar(max) NULL,
        [Responsable] nvarchar(max) NULL,
        [Observaciones] nvarchar(max) NULL,
        [Deshabilitado] bit NOT NULL,
        [FechaCreacion] datetime2 NOT NULL,
        [UsuarioCreador] nvarchar(max) NULL,
        [FechaModificacion] datetime2 NULL,
        [UsuarioModificador] nvarchar(max) NULL,
        CONSTRAINT [PK_CorreosDominios] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602190607_AddCorreosDominios'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:06:04.8864558-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602190607_AddCorreosDominios'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:06:04.8864565-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602190607_AddCorreosDominios'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:06:04.8864566-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602190607_AddCorreosDominios'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:06:04.8864568-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602190607_AddCorreosDominios'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:06:04.8864568-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602190607_AddCorreosDominios'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:06:04.8864569-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602190607_AddCorreosDominios'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:06:04.8864570-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602190607_AddCorreosDominios'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:06:04.8864571-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602190607_AddCorreosDominios'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:06:04.8864572-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602190607_AddCorreosDominios'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260602190607_AddCorreosDominios', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    EXEC sp_rename N'[CorreosDominios].[Responsable]', N'Proveedor', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    EXEC sp_rename N'[CorreosDominios].[Descripcion]', N'PagWeb', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    EXEC sp_rename N'[CorreosDominios].[Correo]', N'Estado', N'COLUMN';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    ALTER TABLE [CorreosDominios] ADD [ContrasenaFiscal] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    ALTER TABLE [CorreosDominios] ADD [ContrasenaOperaciones] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    ALTER TABLE [CorreosDominios] ADD [CorreoFiscal] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    ALTER TABLE [CorreosDominios] ADD [CorreoOperaciones] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    ALTER TABLE [CorreosDominios] ADD [Costos] decimal(18,2) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    ALTER TABLE [CorreosDominios] ADD [Empresa] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    ALTER TABLE [CorreosDominios] ADD [FechaCaducacion] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:57:07.7843502-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:57:07.7843513-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:57:07.7843514-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:57:07.7843516-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:57:07.7843516-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:57:07.7843517-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:57:07.7843518-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:57:07.7843519-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T13:57:07.7843520-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602195709_UpdateCorreosDominiosCamposExcel'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260602195709_UpdateCorreosDominiosCamposExcel', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602230655_AddNotificacion7DiasCorreoDominio'
)
BEGIN
    ALTER TABLE [CorreosDominios] ADD [Notificacion7DiasEnviada] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602230655_AddNotificacion7DiasCorreoDominio'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T17:06:53.8406529-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602230655_AddNotificacion7DiasCorreoDominio'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T17:06:53.8406542-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602230655_AddNotificacion7DiasCorreoDominio'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T17:06:53.8406543-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602230655_AddNotificacion7DiasCorreoDominio'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T17:06:53.8406544-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602230655_AddNotificacion7DiasCorreoDominio'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T17:06:53.8406545-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602230655_AddNotificacion7DiasCorreoDominio'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T17:06:53.8406546-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602230655_AddNotificacion7DiasCorreoDominio'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T17:06:53.8406547-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602230655_AddNotificacion7DiasCorreoDominio'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T17:06:53.8406548-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602230655_AddNotificacion7DiasCorreoDominio'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-06-02T17:06:53.8406548-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602230655_AddNotificacion7DiasCorreoDominio'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260602230655_AddNotificacion7DiasCorreoDominio', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    CREATE TABLE [EB_Empresas] (
        [Id] int NOT NULL IDENTITY,
        [RazonSocial] nvarchar(250) NOT NULL,
        [NombreCorto] nvarchar(150) NOT NULL,
        [Rfc] nvarchar(13) NOT NULL,
        [Nivel] nvarchar(100) NULL,
        [ActividadComercial] nvarchar(500) NULL,
        [TelefonoBancos] nvarchar(30) NULL,
        [CorreoBancos] nvarchar(200) NULL,
        [FechaConstitucion] datetime2 NULL,
        [NumeroEscritura] nvarchar(200) NULL,
        [DomicilioFiscal] nvarchar(500) NULL,
        [Observaciones] nvarchar(1000) NULL,
        [Deshabilitado] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [FechaActualizacion] datetime2 NULL,
        [UsuarioCreacionId] nvarchar(450) NOT NULL,
        [UsuarioActualizacionId] nvarchar(450) NULL,
        CONSTRAINT [PK_EB_Empresas] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    CREATE TABLE [EB_TiposDocumento] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(200) NOT NULL,
        [Categoria] nvarchar(100) NOT NULL,
        [Descripcion] nvarchar(500) NULL,
        [EsObligatorio] bit NOT NULL DEFAULT CAST(1 AS bit),
        [RequiereFechaVencimiento] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PermiteMultiplesArchivos] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Orden] int NOT NULL,
        [Deshabilitado] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [FechaActualizacion] datetime2 NULL,
        [UsuarioCreacionId] nvarchar(450) NOT NULL,
        CONSTRAINT [PK_EB_TiposDocumento] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    CREATE TABLE [EB_Accionistas] (
        [Id] int NOT NULL IDENTITY,
        [EmpresaId] int NOT NULL,
        [NombreCompleto] nvarchar(250) NOT NULL,
        [Rfc] nvarchar(13) NULL,
        [PorcentajeParticipacion] decimal(7,4) NOT NULL,
        [Nacionalidad] nvarchar(100) NULL,
        [EsRepresentanteLegal] bit NOT NULL,
        [Deshabilitado] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [FechaActualizacion] datetime2 NULL,
        [UsuarioCreacionId] nvarchar(450) NOT NULL,
        [UsuarioActualizacionId] nvarchar(450) NULL,
        CONSTRAINT [PK_EB_Accionistas] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_EB_Accionistas_EB_Empresas_EmpresaId] FOREIGN KEY ([EmpresaId]) REFERENCES [EB_Empresas] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    CREATE TABLE [EB_Documentos] (
        [Id] int NOT NULL IDENTITY,
        [EmpresaId] int NOT NULL,
        [TipoDocumentoId] int NOT NULL,
        [NombreOriginal] nvarchar(300) NOT NULL,
        [NombreAlmacenado] nvarchar(300) NOT NULL,
        [RutaArchivo] nvarchar(500) NOT NULL,
        [Extension] nvarchar(20) NOT NULL,
        [MimeType] nvarchar(150) NOT NULL,
        [TamanoBytes] bigint NOT NULL,
        [Version] int NOT NULL DEFAULT 1,
        [FechaCarga] datetime2 NOT NULL DEFAULT (GETDATE()),
        [FechaVencimiento] datetime2 NULL,
        [Estado] nvarchar(50) NOT NULL DEFAULT N'Vigente',
        [Observaciones] nvarchar(1000) NULL,
        [EsVersionActual] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
        [FechaEliminacion] datetime2 NULL,
        [UsuarioCargaId] nvarchar(450) NOT NULL,
        [UsuarioEliminacionId] nvarchar(450) NULL,
        CONSTRAINT [PK_EB_Documentos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_EB_Documentos_EB_Empresas_EmpresaId] FOREIGN KEY ([EmpresaId]) REFERENCES [EB_Empresas] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_EB_Documentos_EB_TiposDocumento_TipoDocumentoId] FOREIGN KEY ([TipoDocumentoId]) REFERENCES [EB_TiposDocumento] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    CREATE INDEX [IX_EB_Accionistas_EmpresaId] ON [EB_Accionistas] ([EmpresaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    CREATE INDEX [IX_EB_Documentos_EmpresaId] ON [EB_Documentos] ([EmpresaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    CREATE INDEX [IX_EB_Documentos_Expediente] ON [EB_Documentos] ([EmpresaId], [TipoDocumentoId], [EsVersionActual]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    CREATE INDEX [IX_EB_Documentos_TipoDocumentoId] ON [EB_Documentos] ([TipoDocumentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    CREATE INDEX [IX_EB_Empresas_NombreCorto] ON [EB_Empresas] ([NombreCorto]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    CREATE INDEX [IX_EB_Empresas_RazonSocial] ON [EB_Empresas] ([RazonSocial]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    CREATE UNIQUE INDEX [UX_EB_Empresas_Rfc] ON [EB_Empresas] ([Rfc]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    CREATE UNIQUE INDEX [UX_EB_TiposDocumento_Nombre_Categoria] ON [EB_TiposDocumento] ([Nombre], [Categoria]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729183246_CrearModuloExpedientesBancarios'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260729183246_CrearModuloExpedientesBancarios', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [EsObligatorio], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [UsuarioCreacionId])
    VALUES (1, N''Fiscal'', N''Constancia de Situación Fiscal vigente de la empresa.'', CAST(1 AS bit), NULL, ''2026-07-29T00:00:00.0000000'', N''Constancia de Situación Fiscal'', 1, N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'RequiereFechaVencimiento', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [EsObligatorio], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [RequiereFechaVencimiento], [UsuarioCreacionId])
    VALUES (2, N''Fiscal'', N''Certificado de firma electrónica vigente.'', CAST(1 AS bit), NULL, ''2026-07-29T00:00:00.0000000'', N''Certificado FIEL'', 2, CAST(1 AS bit), N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'RequiereFechaVencimiento', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'RequiereFechaVencimiento', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [EsObligatorio], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [PermiteMultiplesArchivos], [RequiereFechaVencimiento], [UsuarioCreacionId])
    VALUES (3, N''Domicilio'', N''Comprobante de domicilio fiscal o comercial.'', CAST(1 AS bit), NULL, ''2026-07-29T00:00:00.0000000'', N''Comprobante de domicilio'', 3, CAST(1 AS bit), CAST(1 AS bit), N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'RequiereFechaVencimiento', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [EsObligatorio], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [UsuarioCreacionId])
    VALUES (4, N''Corporativo'', N''Acta constitutiva de la sociedad.'', CAST(1 AS bit), NULL, ''2026-07-29T00:00:00.0000000'', N''Acta constitutiva'', 4, N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [PermiteMultiplesArchivos], [UsuarioCreacionId])
    VALUES (5, N''Corporativo'', N''Reformas, protocolizaciones o instrumentos adicionales.'', NULL, ''2026-07-29T00:00:00.0000000'', N''Actas o instrumentos adicionales'', 5, CAST(1 AS bit), N''SYSTEM''),
    (6, N''Legal'', N''Poderes notariales vigentes de representantes o apoderados.'', NULL, ''2026-07-29T00:00:00.0000000'', N''Poder notarial'', 6, CAST(1 AS bit), N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'RequiereFechaVencimiento', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [EsObligatorio], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [PermiteMultiplesArchivos], [RequiereFechaVencimiento], [UsuarioCreacionId])
    VALUES (7, N''Accionistas'', N''Identificación oficial de los accionistas.'', CAST(1 AS bit), NULL, ''2026-07-29T00:00:00.0000000'', N''INE de accionistas'', 7, CAST(1 AS bit), CAST(1 AS bit), N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'RequiereFechaVencimiento', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [EsObligatorio], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [PermiteMultiplesArchivos], [UsuarioCreacionId])
    VALUES (8, N''Accionistas'', N''Constancia de Situación Fiscal de cada accionista.'', CAST(1 AS bit), NULL, ''2026-07-29T00:00:00.0000000'', N''CSF de accionistas'', 8, CAST(1 AS bit), N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'RequiereFechaVencimiento', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [EsObligatorio], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [PermiteMultiplesArchivos], [RequiereFechaVencimiento], [UsuarioCreacionId])
    VALUES (9, N''Accionistas'', N''Comprobante de domicilio de cada accionista.'', CAST(1 AS bit), NULL, ''2026-07-29T00:00:00.0000000'', N''Comprobante de domicilio de accionistas'', 9, CAST(1 AS bit), CAST(1 AS bit), N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'RequiereFechaVencimiento', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [UsuarioCreacionId])
    VALUES (10, N''Corporativo'', N''Hoja membretada vigente de la empresa.'', NULL, ''2026-07-29T00:00:00.0000000'', N''Hoja membretada'', 10, N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [EsObligatorio], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [UsuarioCreacionId])
    VALUES (11, N''Corporativo'', N''Organigrama actualizado de la empresa.'', CAST(1 AS bit), NULL, ''2026-07-29T00:00:00.0000000'', N''Organigrama'', 11, N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [EsObligatorio], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [PermiteMultiplesArchivos], [UsuarioCreacionId])
    VALUES (12, N''Financiero'', N''Última declaración anual o mensual disponible.'', CAST(1 AS bit), NULL, ''2026-07-29T00:00:00.0000000'', N''Declaración anual o mensual'', 12, CAST(1 AS bit), N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'RequiereFechaVencimiento', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [EsObligatorio], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [RequiereFechaVencimiento], [UsuarioCreacionId])
    VALUES (13, N''Fiscal'', N''Constancia de opinión de cumplimiento emitida por el SAT.'', CAST(1 AS bit), NULL, ''2026-07-29T00:00:00.0000000'', N''Opinión de cumplimiento SAT'', 13, CAST(1 AS bit), N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'EsObligatorio', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'RequiereFechaVencimiento', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] ON;
    EXEC(N'INSERT INTO [EB_TiposDocumento] ([Id], [Categoria], [Descripcion], [FechaActualizacion], [FechaCreacion], [Nombre], [Orden], [PermiteMultiplesArchivos], [UsuarioCreacionId])
    VALUES (14, N''Evidencias'', N''Imágenes o evidencias solicitadas por instituciones bancarias.'', NULL, ''2026-07-29T00:00:00.0000000'', N''Prueba de vida'', 14, CAST(1 AS bit), N''SYSTEM''),
    (15, N''Otros'', N''Documentación adicional requerida por la institución.'', NULL, ''2026-07-29T00:00:00.0000000'', N''Otro documento'', 15, CAST(1 AS bit), N''SYSTEM'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Descripcion', N'FechaActualizacion', N'FechaCreacion', N'Nombre', N'Orden', N'PermiteMultiplesArchivos', N'UsuarioCreacionId') AND [object_id] = OBJECT_ID(N'[EB_TiposDocumento]'))
        SET IDENTITY_INSERT [EB_TiposDocumento] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729184514_AgregarCatalogoInicialExpedientesBancarios'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260729184514_AgregarCatalogoInicialExpedientesBancarios', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260731213951_CrearBitacoraDocumentalExpedientes'
)
BEGIN
    CREATE TABLE [EB_BitacoraDocumentos] (
        [Id] bigint NOT NULL IDENTITY,
        [EmpresaId] int NOT NULL,
        [DocumentoId] int NULL,
        [TipoDocumentoId] int NULL,
        [Accion] nvarchar(50) NOT NULL,
        [UsuarioId] nvarchar(450) NULL,
        [NombreUsuario] nvarchar(250) NULL,
        [NombreDocumento] nvarchar(250) NULL,
        [Banco] nvarchar(50) NULL,
        [FechaEvento] datetime2 NOT NULL,
        [DireccionIp] nvarchar(64) NULL,
        [Navegador] nvarchar(1000) NULL,
        [Exitoso] bit NOT NULL,
        [Detalle] nvarchar(1000) NULL,
        [VersionDocumento] int NULL,
        CONSTRAINT [PK_EB_BitacoraDocumentos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_EB_BitacoraDocumentos_EB_Documentos_DocumentoId] FOREIGN KEY ([DocumentoId]) REFERENCES [EB_Documentos] ([Id]) ON DELETE SET NULL,
        CONSTRAINT [FK_EB_BitacoraDocumentos_EB_Empresas_EmpresaId] FOREIGN KEY ([EmpresaId]) REFERENCES [EB_Empresas] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_EB_BitacoraDocumentos_EB_TiposDocumento_TipoDocumentoId] FOREIGN KEY ([TipoDocumentoId]) REFERENCES [EB_TiposDocumento] ([Id]) ON DELETE SET NULL
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260731213951_CrearBitacoraDocumentalExpedientes'
)
BEGIN
    CREATE INDEX [IX_EB_BitacoraDocumentos_Accion_Fecha] ON [EB_BitacoraDocumentos] ([Accion], [FechaEvento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260731213951_CrearBitacoraDocumentalExpedientes'
)
BEGIN
    CREATE INDEX [IX_EB_BitacoraDocumentos_Banco_Fecha] ON [EB_BitacoraDocumentos] ([Banco], [FechaEvento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260731213951_CrearBitacoraDocumentalExpedientes'
)
BEGIN
    CREATE INDEX [IX_EB_BitacoraDocumentos_DocumentoId] ON [EB_BitacoraDocumentos] ([DocumentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260731213951_CrearBitacoraDocumentalExpedientes'
)
BEGIN
    CREATE INDEX [IX_EB_BitacoraDocumentos_Empresa_Fecha] ON [EB_BitacoraDocumentos] ([EmpresaId], [FechaEvento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260731213951_CrearBitacoraDocumentalExpedientes'
)
BEGIN
    CREATE INDEX [IX_EB_BitacoraDocumentos_FechaEvento] ON [EB_BitacoraDocumentos] ([FechaEvento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260731213951_CrearBitacoraDocumentalExpedientes'
)
BEGIN
    CREATE INDEX [IX_EB_BitacoraDocumentos_TipoDocumentoId] ON [EB_BitacoraDocumentos] ([TipoDocumentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260731213951_CrearBitacoraDocumentalExpedientes'
)
BEGIN
    CREATE INDEX [IX_EB_BitacoraDocumentos_Usuario_Fecha] ON [EB_BitacoraDocumentos] ([UsuarioId], [FechaEvento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260731213951_CrearBitacoraDocumentalExpedientes'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260731213951_CrearBitacoraDocumentalExpedientes', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260804183525_CrearPermisosComplianceUsuarios'
)
BEGIN
    CREATE TABLE [EB_PermisosComplianceUsuarios] (
        [Id] int NOT NULL IDENTITY,
        [UsuarioId] nvarchar(450) NOT NULL,
        [PuedeVisualizar] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeCrearCargar] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeModificar] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeEliminar] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeDescargar] bit NOT NULL DEFAULT CAST(0 AS bit),
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [FechaModificacion] datetime2 NULL,
        [UsuarioModificacionId] nvarchar(450) NULL,
        CONSTRAINT [PK_EB_PermisosComplianceUsuarios] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260804183525_CrearPermisosComplianceUsuarios'
)
BEGIN
    CREATE INDEX [IX_EB_PermisosComplianceUsuarios_FechaModificacion] ON [EB_PermisosComplianceUsuarios] ([FechaModificacion]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260804183525_CrearPermisosComplianceUsuarios'
)
BEGIN
    CREATE UNIQUE INDEX [UX_EB_PermisosComplianceUsuarios_UsuarioId] ON [EB_PermisosComplianceUsuarios] ([UsuarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260804183525_CrearPermisosComplianceUsuarios'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260804183525_CrearPermisosComplianceUsuarios', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805182607_AgregarBitacoraActividadEmpresas'
)
BEGIN
    CREATE TABLE [EB_BitacoraEmpresas] (
        [Id] bigint NOT NULL IDENTITY,
        [EmpresaId] int NOT NULL,
        [Accion] nvarchar(80) NOT NULL,
        [UsuarioId] nvarchar(450) NOT NULL,
        [NombreUsuario] nvarchar(250) NOT NULL,
        [FechaEvento] datetime2 NOT NULL DEFAULT (GETDATE()),
        [DireccionIp] nvarchar(64) NULL,
        [Navegador] nvarchar(1000) NULL,
        [Exitoso] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Detalle] nvarchar(2000) NULL,
        CONSTRAINT [PK_EB_BitacoraEmpresas] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_EB_BitacoraEmpresas_EB_Empresas_EmpresaId] FOREIGN KEY ([EmpresaId]) REFERENCES [EB_Empresas] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805182607_AgregarBitacoraActividadEmpresas'
)
BEGIN
    CREATE INDEX [IX_EB_BitacoraEmpresas_Accion_FechaEvento] ON [EB_BitacoraEmpresas] ([Accion], [FechaEvento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805182607_AgregarBitacoraActividadEmpresas'
)
BEGIN
    CREATE INDEX [IX_EB_BitacoraEmpresas_EmpresaId] ON [EB_BitacoraEmpresas] ([EmpresaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805182607_AgregarBitacoraActividadEmpresas'
)
BEGIN
    CREATE INDEX [IX_EB_BitacoraEmpresas_FechaEvento] ON [EB_BitacoraEmpresas] ([FechaEvento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805182607_AgregarBitacoraActividadEmpresas'
)
BEGIN
    CREATE INDEX [IX_EB_BitacoraEmpresas_UsuarioId] ON [EB_BitacoraEmpresas] ([UsuarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805182607_AgregarBitacoraActividadEmpresas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260805182607_AgregarBitacoraActividadEmpresas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE TABLE [SD_Categorias] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(150) NOT NULL,
        [Descripcion] nvarchar(500) NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Orden] int NOT NULL,
        CONSTRAINT [PK_SD_Categorias] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE TABLE [SD_EquiposSoporte] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(150) NOT NULL,
        [Descripcion] nvarchar(500) NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        CONSTRAINT [PK_SD_EquiposSoporte] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE TABLE [SD_EstadosTicket] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(100) NOT NULL,
        [Codigo] nvarchar(30) NOT NULL,
        [Descripcion] nvarchar(500) NULL,
        [EsFinal] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PausaSla] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Orden] int NOT NULL,
        CONSTRAINT [PK_SD_EstadosTicket] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE TABLE [SD_PrioridadesTicket] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(50) NOT NULL,
        [Codigo] nvarchar(20) NOT NULL,
        [Nivel] int NOT NULL,
        [MinutosRespuesta] int NOT NULL,
        [MinutosResolucion] int NOT NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        CONSTRAINT [PK_SD_PrioridadesTicket] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE TABLE [SD_TiposTicket] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(100) NOT NULL,
        [Codigo] nvarchar(20) NOT NULL,
        [Descripcion] nvarchar(500) NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Orden] int NOT NULL,
        CONSTRAINT [PK_SD_TiposTicket] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE TABLE [SD_Subcategorias] (
        [Id] int NOT NULL IDENTITY,
        [CategoryId] int NOT NULL,
        [Nombre] nvarchar(150) NOT NULL,
        [Descripcion] nvarchar(500) NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Orden] int NOT NULL,
        CONSTRAINT [PK_SD_Subcategorias] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_SD_Subcategorias_SD_Categorias_CategoryId] FOREIGN KEY ([CategoryId]) REFERENCES [SD_Categorias] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE TABLE [SD_EquiposSoporteUsuarios] (
        [Id] int NOT NULL IDENTITY,
        [SupportTeamId] int NOT NULL,
        [UserId] nvarchar(450) NOT NULL,
        [EsResponsable] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [FechaAsignacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_SD_EquiposSoporteUsuarios] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_SD_EquiposSoporteUsuarios_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SD_EquiposSoporteUsuarios_SD_EquiposSoporte_SupportTeamId] FOREIGN KEY ([SupportTeamId]) REFERENCES [SD_EquiposSoporte] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE TABLE [SD_Tickets] (
        [Id] int NOT NULL IDENTITY,
        [Folio] nvarchar(30) NOT NULL,
        [TicketTypeId] int NOT NULL,
        [Titulo] nvarchar(250) NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [UsuarioSolicitanteId] nvarchar(450) NOT NULL,
        [UsuarioAsignadoId] nvarchar(450) NULL,
        [SupportTeamId] int NULL,
        [CategoryId] int NOT NULL,
        [SubcategoryId] int NULL,
        [PriorityId] int NOT NULL,
        [StatusId] int NOT NULL,
        [Origen] nvarchar(30) NOT NULL DEFAULT N'Intranet',
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [FechaActualizacion] datetime2 NULL,
        [FechaAsignacion] datetime2 NULL,
        [FechaPrimeraRespuesta] datetime2 NULL,
        [FechaResolucion] datetime2 NULL,
        [FechaCierre] datetime2 NULL,
        [FechaLimiteRespuestaSla] datetime2 NULL,
        [FechaLimiteResolucionSla] datetime2 NULL,
        [SlaRespuestaVencido] bit NOT NULL DEFAULT CAST(0 AS bit),
        [SlaResolucionVencido] bit NOT NULL DEFAULT CAST(0 AS bit),
        [Resolucion] nvarchar(max) NULL,
        [UsuarioCierreId] nvarchar(450) NULL,
        [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
        [FechaEliminacion] datetime2 NULL,
        CONSTRAINT [PK_SD_Tickets] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_SD_Tickets_AspNetUsers_UsuarioAsignadoId] FOREIGN KEY ([UsuarioAsignadoId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SD_Tickets_AspNetUsers_UsuarioCierreId] FOREIGN KEY ([UsuarioCierreId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SD_Tickets_AspNetUsers_UsuarioSolicitanteId] FOREIGN KEY ([UsuarioSolicitanteId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SD_Tickets_SD_Categorias_CategoryId] FOREIGN KEY ([CategoryId]) REFERENCES [SD_Categorias] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SD_Tickets_SD_EquiposSoporte_SupportTeamId] FOREIGN KEY ([SupportTeamId]) REFERENCES [SD_EquiposSoporte] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SD_Tickets_SD_EstadosTicket_StatusId] FOREIGN KEY ([StatusId]) REFERENCES [SD_EstadosTicket] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SD_Tickets_SD_PrioridadesTicket_PriorityId] FOREIGN KEY ([PriorityId]) REFERENCES [SD_PrioridadesTicket] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SD_Tickets_SD_Subcategorias_SubcategoryId] FOREIGN KEY ([SubcategoryId]) REFERENCES [SD_Subcategorias] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SD_Tickets_SD_TiposTicket_TicketTypeId] FOREIGN KEY ([TicketTypeId]) REFERENCES [SD_TiposTicket] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE TABLE [SD_TicketAdjuntos] (
        [Id] int NOT NULL IDENTITY,
        [TicketId] int NOT NULL,
        [NombreOriginal] nvarchar(300) NOT NULL,
        [NombreAlmacenado] nvarchar(300) NOT NULL,
        [RutaArchivo] nvarchar(500) NOT NULL,
        [Extension] nvarchar(20) NULL,
        [MimeType] nvarchar(150) NULL,
        [TamanoBytes] bigint NOT NULL,
        [UsuarioCargaId] nvarchar(450) NOT NULL,
        [FechaCarga] datetime2 NOT NULL DEFAULT (GETDATE()),
        [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
        CONSTRAINT [PK_SD_TicketAdjuntos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_SD_TicketAdjuntos_AspNetUsers_UsuarioCargaId] FOREIGN KEY ([UsuarioCargaId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SD_TicketAdjuntos_SD_Tickets_TicketId] FOREIGN KEY ([TicketId]) REFERENCES [SD_Tickets] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE TABLE [SD_TicketComentarios] (
        [Id] int NOT NULL IDENTITY,
        [TicketId] int NOT NULL,
        [UsuarioId] nvarchar(450) NOT NULL,
        [Comentario] nvarchar(max) NOT NULL,
        [EsNotaInterna] bit NOT NULL DEFAULT CAST(0 AS bit),
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
        CONSTRAINT [PK_SD_TicketComentarios] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_SD_TicketComentarios_AspNetUsers_UsuarioId] FOREIGN KEY ([UsuarioId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SD_TicketComentarios_SD_Tickets_TicketId] FOREIGN KEY ([TicketId]) REFERENCES [SD_Tickets] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE TABLE [SD_TicketHistorial] (
        [Id] bigint NOT NULL IDENTITY,
        [TicketId] int NOT NULL,
        [UsuarioId] nvarchar(450) NULL,
        [Accion] nvarchar(100) NOT NULL,
        [Campo] nvarchar(150) NULL,
        [ValorAnterior] nvarchar(2000) NULL,
        [ValorNuevo] nvarchar(2000) NULL,
        [Detalle] nvarchar(3000) NULL,
        [FechaHora] datetime2 NOT NULL DEFAULT (GETDATE()),
        [DireccionIp] nvarchar(64) NULL,
        CONSTRAINT [PK_SD_TicketHistorial] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_SD_TicketHistorial_AspNetUsers_UsuarioId] FOREIGN KEY ([UsuarioId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_SD_TicketHistorial_SD_Tickets_TicketId] FOREIGN KEY ([TicketId]) REFERENCES [SD_Tickets] ([Id]) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Deshabilitado', N'Nombre', N'NombreNormalizado') AND [object_id] = OBJECT_ID(N'[Modulos]'))
        SET IDENTITY_INSERT [Modulos] ON;
    EXEC(N'INSERT INTO [Modulos] ([Id], [Categoria], [Deshabilitado], [Nombre], [NombreNormalizado])
    VALUES (26, N''erp'', 0, N''Incidencias'', N''incidencias'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Categoria', N'Deshabilitado', N'Nombre', N'NombreNormalizado') AND [object_id] = OBJECT_ID(N'[Modulos]'))
        SET IDENTITY_INSERT [Modulos] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_Categorias]'))
        SET IDENTITY_INSERT [SD_Categorias] ON;
    EXEC(N'INSERT INTO [SD_Categorias] ([Id], [Activo], [Descripcion], [Nombre], [Orden])
    VALUES (1, CAST(1 AS bit), N''Redes, servidores, VPN, conectividad e infraestructura tecnológica.'', N''Infraestructura'', 1),
    (2, CAST(1 AS bit), N''Aplicaciones y programas utilizados por los usuarios.'', N''Software'', 2),
    (3, CAST(1 AS bit), N''Solicitudes o problemas relacionados con cuentas y permisos.'', N''Accesos'', 3),
    (4, CAST(1 AS bit), N''Equipos de cómputo y periféricos.'', N''Hardware'', 4),
    (5, CAST(1 AS bit), N''Outlook, Teams, OneDrive y servicios Microsoft.'', N''Microsoft 365'', 5),
    (6, CAST(1 AS bit), N''Incidencias y solicitudes relacionadas con la Intranet.'', N''Intranet'', 6),
    (7, CAST(1 AS bit), N''Incidentes relacionados con ciberseguridad.'', N''Seguridad'', 7),
    (8, CAST(1 AS bit), N''Solicitudes que no pertenecen a otra categoría.'', N''Otros'', 8)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_Categorias]'))
        SET IDENTITY_INSERT [SD_Categorias] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Descripcion', N'Nombre') AND [object_id] = OBJECT_ID(N'[SD_EquiposSoporte]'))
        SET IDENTITY_INSERT [SD_EquiposSoporte] ON;
    EXEC(N'INSERT INTO [SD_EquiposSoporte] ([Id], [Activo], [Descripcion], [Nombre])
    VALUES (1, CAST(1 AS bit), N''Equipo principal responsable de la atención de tickets.'', N''Mesa de Servicio TI'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Descripcion', N'Nombre') AND [object_id] = OBJECT_ID(N'[SD_EquiposSoporte]'))
        SET IDENTITY_INSERT [SD_EquiposSoporte] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_EstadosTicket]'))
        SET IDENTITY_INSERT [SD_EstadosTicket] ON;
    EXEC(N'INSERT INTO [SD_EstadosTicket] ([Id], [Activo], [Codigo], [Descripcion], [Nombre], [Orden])
    VALUES (1, CAST(1 AS bit), N''NUEVO'', N''Ticket registrado y pendiente de atención.'', N''Nuevo'', 1),
    (2, CAST(1 AS bit), N''ASIGNADO'', N''Ticket asignado a un administrador o equipo.'', N''Asignado'', 2),
    (3, CAST(1 AS bit), N''EN_PROCESO'', N''Ticket actualmente en atención.'', N''En proceso'', 3)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_EstadosTicket]'))
        SET IDENTITY_INSERT [SD_EstadosTicket] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden', N'PausaSla') AND [object_id] = OBJECT_ID(N'[SD_EstadosTicket]'))
        SET IDENTITY_INSERT [SD_EstadosTicket] ON;
    EXEC(N'INSERT INTO [SD_EstadosTicket] ([Id], [Activo], [Codigo], [Descripcion], [Nombre], [Orden], [PausaSla])
    VALUES (4, CAST(1 AS bit), N''PENDIENTE_USUARIO'', N''Se requiere información o respuesta del solicitante.'', N''Pendiente del usuario'', 4, CAST(1 AS bit))');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden', N'PausaSla') AND [object_id] = OBJECT_ID(N'[SD_EstadosTicket]'))
        SET IDENTITY_INSERT [SD_EstadosTicket] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_EstadosTicket]'))
        SET IDENTITY_INSERT [SD_EstadosTicket] ON;
    EXEC(N'INSERT INTO [SD_EstadosTicket] ([Id], [Activo], [Codigo], [Descripcion], [Nombre], [Orden])
    VALUES (5, CAST(1 AS bit), N''RESUELTO'', N''El administrador ha registrado una solución.'', N''Resuelto'', 5)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_EstadosTicket]'))
        SET IDENTITY_INSERT [SD_EstadosTicket] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'EsFinal', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_EstadosTicket]'))
        SET IDENTITY_INSERT [SD_EstadosTicket] ON;
    EXEC(N'INSERT INTO [SD_EstadosTicket] ([Id], [Activo], [Codigo], [Descripcion], [EsFinal], [Nombre], [Orden])
    VALUES (6, CAST(1 AS bit), N''CERRADO'', N''Ticket finalizado.'', CAST(1 AS bit), N''Cerrado'', 6)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'EsFinal', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_EstadosTicket]'))
        SET IDENTITY_INSERT [SD_EstadosTicket] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_EstadosTicket]'))
        SET IDENTITY_INSERT [SD_EstadosTicket] ON;
    EXEC(N'INSERT INTO [SD_EstadosTicket] ([Id], [Activo], [Codigo], [Descripcion], [Nombre], [Orden])
    VALUES (7, CAST(1 AS bit), N''REABIERTO'', N''Ticket reabierto después de su resolución.'', N''Reabierto'', 7)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_EstadosTicket]'))
        SET IDENTITY_INSERT [SD_EstadosTicket] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'EsFinal', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_EstadosTicket]'))
        SET IDENTITY_INSERT [SD_EstadosTicket] ON;
    EXEC(N'INSERT INTO [SD_EstadosTicket] ([Id], [Activo], [Codigo], [Descripcion], [EsFinal], [Nombre], [Orden])
    VALUES (8, CAST(1 AS bit), N''CANCELADO'', N''Ticket cancelado.'', CAST(1 AS bit), N''Cancelado'', 8)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'EsFinal', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_EstadosTicket]'))
        SET IDENTITY_INSERT [SD_EstadosTicket] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'MinutosResolucion', N'MinutosRespuesta', N'Nivel', N'Nombre') AND [object_id] = OBJECT_ID(N'[SD_PrioridadesTicket]'))
        SET IDENTITY_INSERT [SD_PrioridadesTicket] ON;
    EXEC(N'INSERT INTO [SD_PrioridadesTicket] ([Id], [Activo], [Codigo], [MinutosResolucion], [MinutosRespuesta], [Nivel], [Nombre])
    VALUES (1, CAST(1 AS bit), N''CRITICA'', 120, 15, 1, N''Crítica''),
    (2, CAST(1 AS bit), N''ALTA'', 240, 30, 2, N''Alta''),
    (3, CAST(1 AS bit), N''MEDIA'', 480, 120, 3, N''Media''),
    (4, CAST(1 AS bit), N''BAJA'', 1440, 240, 4, N''Baja'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'MinutosResolucion', N'MinutosRespuesta', N'Nivel', N'Nombre') AND [object_id] = OBJECT_ID(N'[SD_PrioridadesTicket]'))
        SET IDENTITY_INSERT [SD_PrioridadesTicket] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_TiposTicket]'))
        SET IDENTITY_INSERT [SD_TiposTicket] ON;
    EXEC(N'INSERT INTO [SD_TiposTicket] ([Id], [Activo], [Codigo], [Descripcion], [Nombre], [Orden])
    VALUES (1, CAST(1 AS bit), N''INC'', N''Falla, interrupción o afectación de un servicio.'', N''Incidente'', 1),
    (2, CAST(1 AS bit), N''SR'', N''Solicitud de acceso, equipo, software o servicio.'', N''Solicitud de Servicio'', 2),
    (3, CAST(1 AS bit), N''PRB'', N''Análisis de causa raíz de incidentes recurrentes.'', N''Problema'', 3),
    (4, CAST(1 AS bit), N''CHG'', N''Solicitud de cambio controlado en infraestructura o sistemas.'', N''Cambio'', 4)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_TiposTicket]'))
        SET IDENTITY_INSERT [SD_TiposTicket] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'CategoryId', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_Subcategorias]'))
        SET IDENTITY_INSERT [SD_Subcategorias] ON;
    EXEC(N'INSERT INTO [SD_Subcategorias] ([Id], [Activo], [CategoryId], [Descripcion], [Nombre], [Orden])
    VALUES (1, CAST(1 AS bit), 1, NULL, N''VPN'', 1),
    (2, CAST(1 AS bit), 1, NULL, N''Internet'', 2),
    (3, CAST(1 AS bit), 1, NULL, N''Servidor'', 3),
    (4, CAST(1 AS bit), 2, NULL, N''Instalación de software'', 1),
    (5, CAST(1 AS bit), 2, NULL, N''Error de aplicación'', 2),
    (6, CAST(1 AS bit), 3, NULL, N''Alta de usuario'', 1),
    (7, CAST(1 AS bit), 3, NULL, N''Permisos'', 2),
    (8, CAST(1 AS bit), 3, NULL, N''Contraseña'', 3),
    (9, CAST(1 AS bit), 4, NULL, N''Laptop / PC'', 1),
    (10, CAST(1 AS bit), 4, NULL, N''Monitor'', 2),
    (11, CAST(1 AS bit), 4, NULL, N''Impresora'', 3),
    (12, CAST(1 AS bit), 5, NULL, N''Outlook'', 1),
    (13, CAST(1 AS bit), 5, NULL, N''Teams'', 2),
    (14, CAST(1 AS bit), 5, NULL, N''OneDrive'', 3),
    (15, CAST(1 AS bit), 6, NULL, N''Acceso'', 1),
    (16, CAST(1 AS bit), 6, NULL, N''Error funcional'', 2),
    (17, CAST(1 AS bit), 7, NULL, N''Correo sospechoso'', 1),
    (18, CAST(1 AS bit), 7, NULL, N''Malware'', 2)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'CategoryId', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[SD_Subcategorias]'))
        SET IDENTITY_INSERT [SD_Subcategorias] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE UNIQUE INDEX [UX_SD_Categorias_Nombre] ON [SD_Categorias] ([Nombre]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE UNIQUE INDEX [UX_SD_EquiposSoporte_Nombre] ON [SD_EquiposSoporte] ([Nombre]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_EquiposSoporteUsuarios_UserId] ON [SD_EquiposSoporteUsuarios] ([UserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE UNIQUE INDEX [UX_SD_EquiposSoporteUsuarios_Equipo_Usuario] ON [SD_EquiposSoporteUsuarios] ([SupportTeamId], [UserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE UNIQUE INDEX [UX_SD_EstadosTicket_Codigo] ON [SD_EstadosTicket] ([Codigo]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE UNIQUE INDEX [UX_SD_PrioridadesTicket_Codigo] ON [SD_PrioridadesTicket] ([Codigo]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE UNIQUE INDEX [UX_SD_Subcategorias_Categoria_Nombre] ON [SD_Subcategorias] ([CategoryId], [Nombre]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_TicketAdjuntos_Ticket] ON [SD_TicketAdjuntos] ([TicketId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_TicketAdjuntos_UsuarioCargaId] ON [SD_TicketAdjuntos] ([UsuarioCargaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_TicketComentarios_Ticket_Fecha] ON [SD_TicketComentarios] ([TicketId], [FechaCreacion]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_TicketComentarios_UsuarioId] ON [SD_TicketComentarios] ([UsuarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_TicketHistorial_Ticket_Fecha] ON [SD_TicketHistorial] ([TicketId], [FechaHora]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_TicketHistorial_UsuarioId] ON [SD_TicketHistorial] ([UsuarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_Tickets_CategoryId] ON [SD_Tickets] ([CategoryId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_Tickets_FechaCreacion] ON [SD_Tickets] ([FechaCreacion]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_Tickets_Priority] ON [SD_Tickets] ([PriorityId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_Tickets_Status] ON [SD_Tickets] ([StatusId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_Tickets_SubcategoryId] ON [SD_Tickets] ([SubcategoryId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_Tickets_SupportTeamId] ON [SD_Tickets] ([SupportTeamId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_Tickets_TicketTypeId] ON [SD_Tickets] ([TicketTypeId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_Tickets_UsuarioAsignado] ON [SD_Tickets] ([UsuarioAsignadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_Tickets_UsuarioCierreId] ON [SD_Tickets] ([UsuarioCierreId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_Tickets_UsuarioSolicitante] ON [SD_Tickets] ([UsuarioSolicitanteId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE UNIQUE INDEX [UX_SD_Tickets_Folio] ON [SD_Tickets] ([Folio]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE INDEX [IX_SD_TiposTicket_Nombre] ON [SD_TiposTicket] ([Nombre]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    CREATE UNIQUE INDEX [UX_SD_TiposTicket_Codigo] ON [SD_TiposTicket] ([Codigo]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813225720_CrearModuloMesaServicio'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260813225720_CrearModuloMesaServicio', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813233416_RenombrarIncidenciasAMesaDeAyuda'
)
BEGIN
    EXEC(N'UPDATE [Modulos] SET [Nombre] = N''Mesa de Ayuda'', [NombreNormalizado] = N''mesadeayuda''
    WHERE [Id] = 26;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260813233416_RenombrarIncidenciasAMesaDeAyuda'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260813233416_RenombrarIncidenciasAMesaDeAyuda', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260817183118_CrearVinculoDocumentalEmpresasCompliance'
)
BEGIN
    CREATE TABLE [EB_DocumentosVinculosEmpresa] (
        [Id] int NOT NULL IDENTITY,
        [EmpresaMaestraId] int NOT NULL,
        [EmpresaComplianceId] int NOT NULL,
        [TipoArchivoEmpresaId] int NOT NULL,
        [TipoDocumentoComplianceId] int NOT NULL,
        [ArchivoEmpresaId] nvarchar(450) NULL,
        [DocumentoComplianceId] int NULL,
        [HashContenido] nvarchar(64) NOT NULL,
        [Origen] nvarchar(30) NOT NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [FechaActualizacion] datetime2 NULL,
        CONSTRAINT [PK_EB_DocumentosVinculosEmpresa] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260817183118_CrearVinculoDocumentalEmpresasCompliance'
)
BEGIN
    CREATE INDEX [IX_EB_DocumentosVinculosEmpresa_ArchivoEmpresa] ON [EB_DocumentosVinculosEmpresa] ([ArchivoEmpresaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260817183118_CrearVinculoDocumentalEmpresasCompliance'
)
BEGIN
    CREATE INDEX [IX_EB_DocumentosVinculosEmpresa_DocumentoCompliance] ON [EB_DocumentosVinculosEmpresa] ([DocumentoComplianceId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260817183118_CrearVinculoDocumentalEmpresasCompliance'
)
BEGIN
    CREATE INDEX [IX_EB_DocumentosVinculosEmpresa_Hash] ON [EB_DocumentosVinculosEmpresa] ([HashContenido]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260817183118_CrearVinculoDocumentalEmpresasCompliance'
)
BEGIN
    CREATE INDEX [IX_EB_DocumentosVinculosEmpresa_Relacion] ON [EB_DocumentosVinculosEmpresa] ([EmpresaMaestraId], [EmpresaComplianceId], [TipoArchivoEmpresaId], [TipoDocumentoComplianceId], [Activo]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260817183118_CrearVinculoDocumentalEmpresasCompliance'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260817183118_CrearVinculoDocumentalEmpresasCompliance', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260818181957_CrearAlcanceEmpresasUsuariosCompliance'
)
BEGIN
    CREATE TABLE [EB_AlcanceComplianceUsuarios] (
        [UsuarioId] nvarchar(450) NOT NULL,
        [RestringirEmpresas] bit NOT NULL,
        [FechaCreacion] datetime2 NOT NULL,
        [FechaModificacion] datetime2 NULL,
        [UsuarioModificacionId] nvarchar(450) NULL,
        CONSTRAINT [PK_EB_AlcanceComplianceUsuarios] PRIMARY KEY ([UsuarioId])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260818181957_CrearAlcanceEmpresasUsuariosCompliance'
)
BEGIN
    CREATE TABLE [EB_PermisosComplianceEmpresasUsuario] (
        [Id] int NOT NULL IDENTITY,
        [UsuarioId] nvarchar(450) NOT NULL,
        [EmpresaId] int NOT NULL,
        [FechaCreacion] datetime2 NOT NULL,
        [UsuarioCreacionId] nvarchar(450) NULL,
        CONSTRAINT [PK_EB_PermisosComplianceEmpresasUsuario] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260818181957_CrearAlcanceEmpresasUsuariosCompliance'
)
BEGIN
    CREATE UNIQUE INDEX [IX_EB_PermisosComplianceEmpresasUsuario_UsuarioId_EmpresaId] ON [EB_PermisosComplianceEmpresasUsuario] ([UsuarioId], [EmpresaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260818181957_CrearAlcanceEmpresasUsuariosCompliance'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260818181957_CrearAlcanceEmpresasUsuariosCompliance', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_Estatus] (
        [Id] int NOT NULL IDENTITY,
        [Nombre] nvarchar(100) NOT NULL,
        [Codigo] nvarchar(50) NOT NULL,
        [Descripcion] nvarchar(500) NULL,
        [Orden] int NOT NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        CONSTRAINT [PK_ADQ_Estatus] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_PermisosUsuarios] (
        [Id] int NOT NULL IDENTITY,
        [UsuarioId] nvarchar(450) NOT NULL,
        [PuedeVisualizar] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeCrearSolicitud] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeGestionarSolicitudes] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeAprobar] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeAsignar] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeCotizar] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeGestionarProveedores] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeGenerarSolicitudPago] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeVerReportes] bit NOT NULL DEFAULT CAST(0 AS bit),
        [PuedeAdministrar] bit NOT NULL DEFAULT CAST(0 AS bit),
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [FechaModificacion] datetime2 NULL,
        [UsuarioModificacionId] nvarchar(450) NULL,
        CONSTRAINT [PK_ADQ_PermisosUsuarios] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_PermisosUsuarios_AspNetUsers_UsuarioId] FOREIGN KEY ([UsuarioId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_Solicitudes] (
        [Id] int NOT NULL IDENTITY,
        [Folio] nvarchar(30) NOT NULL,
        [Titulo] nvarchar(250) NOT NULL,
        [FechaSolicitud] datetime2 NOT NULL,
        [UsuarioSolicitanteId] nvarchar(450) NOT NULL,
        [EmpleadoSolicitanteId] int NULL,
        [AreaId] int NOT NULL,
        [Descripcion] nvarchar(max) NOT NULL,
        [Justificacion] nvarchar(max) NOT NULL,
        [EstatusId] int NOT NULL,
        [UsuarioAsignadoId] nvarchar(450) NULL,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [FechaModificacion] datetime2 NULL,
        [FechaEnvio] datetime2 NULL,
        [FechaFinalizacion] datetime2 NULL,
        [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
        CONSTRAINT [PK_ADQ_Solicitudes] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_Solicitudes_ADQ_Estatus_EstatusId] FOREIGN KEY ([EstatusId]) REFERENCES [ADQ_Estatus] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_Solicitudes_Areas_AreaId] FOREIGN KEY ([AreaId]) REFERENCES [Areas] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_Solicitudes_AspNetUsers_UsuarioAsignadoId] FOREIGN KEY ([UsuarioAsignadoId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_Solicitudes_AspNetUsers_UsuarioSolicitanteId] FOREIGN KEY ([UsuarioSolicitanteId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_Solicitudes_Empleados_EmpleadoSolicitanteId] FOREIGN KEY ([EmpleadoSolicitanteId]) REFERENCES [Empleados] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_Adjuntos] (
        [Id] int NOT NULL IDENTITY,
        [SolicitudId] int NOT NULL,
        [NombreOriginal] nvarchar(260) NOT NULL,
        [NombreGuardado] nvarchar(260) NOT NULL,
        [RutaArchivo] nvarchar(1000) NOT NULL,
        [Extension] nvarchar(20) NULL,
        [MimeType] nvarchar(150) NULL,
        [TamanoBytes] bigint NOT NULL,
        [UsuarioCargaId] nvarchar(450) NOT NULL,
        [FechaCarga] datetime2 NOT NULL DEFAULT (GETDATE()),
        [TipoDocumento] nvarchar(100) NOT NULL DEFAULT N'General',
        [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
        CONSTRAINT [PK_ADQ_Adjuntos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_Adjuntos_ADQ_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [ADQ_Solicitudes] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_Adjuntos_AspNetUsers_UsuarioCargaId] FOREIGN KEY ([UsuarioCargaId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_Aprobaciones] (
        [Id] int NOT NULL IDENTITY,
        [SolicitudId] int NOT NULL,
        [TipoAprobacion] nvarchar(100) NOT NULL,
        [Orden] int NOT NULL,
        [UsuarioAprobadorId] nvarchar(450) NOT NULL,
        [Estatus] nvarchar(50) NOT NULL DEFAULT N'Pendiente',
        [Comentario] nvarchar(2000) NULL,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [FechaRespuesta] datetime2 NULL,
        CONSTRAINT [PK_ADQ_Aprobaciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_Aprobaciones_ADQ_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [ADQ_Solicitudes] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_Aprobaciones_AspNetUsers_UsuarioAprobadorId] FOREIGN KEY ([UsuarioAprobadorId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_Asignaciones] (
        [Id] int NOT NULL IDENTITY,
        [SolicitudId] int NOT NULL,
        [UsuarioAsignadoId] nvarchar(450) NOT NULL,
        [UsuarioAsignadorId] nvarchar(450) NOT NULL,
        [FechaAsignacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [FechaFin] datetime2 NULL,
        [Activa] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Observaciones] nvarchar(2000) NULL,
        CONSTRAINT [PK_ADQ_Asignaciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_Asignaciones_ADQ_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [ADQ_Solicitudes] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_Asignaciones_AspNetUsers_UsuarioAsignadoId] FOREIGN KEY ([UsuarioAsignadoId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_Asignaciones_AspNetUsers_UsuarioAsignadorId] FOREIGN KEY ([UsuarioAsignadorId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_Comentarios] (
        [Id] int NOT NULL IDENTITY,
        [SolicitudId] int NOT NULL,
        [UsuarioId] nvarchar(450) NOT NULL,
        [Comentario] nvarchar(max) NOT NULL,
        [EsNotaInterna] bit NOT NULL DEFAULT CAST(0 AS bit),
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
        CONSTRAINT [PK_ADQ_Comentarios] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_Comentarios_ADQ_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [ADQ_Solicitudes] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_Comentarios_AspNetUsers_UsuarioId] FOREIGN KEY ([UsuarioId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_Historial] (
        [Id] int NOT NULL IDENTITY,
        [SolicitudId] int NOT NULL,
        [UsuarioId] nvarchar(450) NOT NULL,
        [TipoEvento] nvarchar(100) NOT NULL,
        [Descripcion] nvarchar(2000) NOT NULL,
        [EstatusAnteriorId] int NULL,
        [EstatusNuevoId] int NULL,
        [FechaEvento] datetime2 NOT NULL DEFAULT (GETDATE()),
        [DireccionIp] nvarchar(64) NULL,
        CONSTRAINT [PK_ADQ_Historial] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_Historial_ADQ_Estatus_EstatusAnteriorId] FOREIGN KEY ([EstatusAnteriorId]) REFERENCES [ADQ_Estatus] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_Historial_ADQ_Estatus_EstatusNuevoId] FOREIGN KEY ([EstatusNuevoId]) REFERENCES [ADQ_Estatus] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_Historial_ADQ_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [ADQ_Solicitudes] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_Historial_AspNetUsers_UsuarioId] FOREIGN KEY ([UsuarioId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_SolicitudesDetalle] (
        [Id] int NOT NULL IDENTITY,
        [SolicitudId] int NOT NULL,
        [ProductoServicio] nvarchar(500) NOT NULL,
        [Cantidad] decimal(18,4) NOT NULL,
        [Unidad] nvarchar(100) NOT NULL,
        [Descripcion] nvarchar(2000) NULL,
        [Orden] int NOT NULL,
        [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
        CONSTRAINT [PK_ADQ_SolicitudesDetalle] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_SolicitudesDetalle_ADQ_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [ADQ_Solicitudes] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_ComentariosAdjuntos] (
        [Id] int NOT NULL IDENTITY,
        [ComentarioId] int NOT NULL,
        [NombreOriginal] nvarchar(260) NOT NULL,
        [NombreGuardado] nvarchar(260) NOT NULL,
        [RutaArchivo] nvarchar(1000) NOT NULL,
        [Extension] nvarchar(20) NULL,
        [MimeType] nvarchar(150) NULL,
        [TamanoBytes] bigint NOT NULL,
        [FechaCarga] datetime2 NOT NULL DEFAULT (GETDATE()),
        [Eliminado] bit NOT NULL DEFAULT CAST(0 AS bit),
        CONSTRAINT [PK_ADQ_ComentariosAdjuntos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_ComentariosAdjuntos_ADQ_Comentarios_ComentarioId] FOREIGN KEY ([ComentarioId]) REFERENCES [ADQ_Comentarios] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[ADQ_Estatus]'))
        SET IDENTITY_INSERT [ADQ_Estatus] ON;
    EXEC(N'INSERT INTO [ADQ_Estatus] ([Id], [Activo], [Codigo], [Descripcion], [Nombre], [Orden])
    VALUES (1, CAST(1 AS bit), N''BORRADOR'', N''Solicitud en proceso de captura.'', N''Borrador'', 1),
    (2, CAST(1 AS bit), N''PENDIENTE_GERENTE'', N''Solicitud pendiente de aprobación por el gerente del área.'', N''Pendiente aprobación Gerente'', 2),
    (3, CAST(1 AS bit), N''SOLICITUD_ENVIADA'', N''Solicitud enviada al área de Adquisiciones.'', N''Solicitud enviada'', 3),
    (4, CAST(1 AS bit), N''EN_REVISION'', N''Solicitud siendo revisada por Adquisiciones.'', N''En revisión por Adquisiciones'', 4),
    (5, CAST(1 AS bit), N''APROBADA'', N''Solicitud aprobada por Adquisiciones.'', N''Aprobada'', 5),
    (6, CAST(1 AS bit), N''RECHAZADA'', N''Solicitud rechazada.'', N''Rechazada'', 6),
    (7, CAST(1 AS bit), N''CANCELADA'', N''Solicitud cancelada.'', N''Cancelada'', 7),
    (8, CAST(1 AS bit), N''ASIGNADA'', N''Solicitud asignada a un agente de compras.'', N''Asignada'', 8),
    (9, CAST(1 AS bit), N''EN_COTIZACION'', N''Solicitud en proceso de cotización.'', N''En proceso de cotización'', 9),
    (10, CAST(1 AS bit), N''COTIZACION_FINALIZADA'', N''Proceso de cotización finalizado.'', N''Cotización finalizada'', 10),
    (11, CAST(1 AS bit), N''PENDIENTE_PRESUPUESTO'', N''Solicitud pendiente de iniciar el flujo presupuestal.'', N''Pendiente aprobación presupuestal'', 11),
    (12, CAST(1 AS bit), N''EN_APROBACION_PRESUPUESTAL'', N''Solicitud dentro del flujo de aprobación presupuestal.'', N''En aprobación presupuestal'', 12),
    (13, CAST(1 AS bit), N''PRESUPUESTO_APROBADO'', N''Flujo presupuestal completado.'', N''Aprobación presupuestal completada'', 13),
    (14, CAST(1 AS bit), N''EN_PAGO'', N''Solicitud en proceso de pago.'', N''En proceso de pago'', 14),
    (15, CAST(1 AS bit), N''EN_COMPRA'', N''Compra en proceso.'', N''En proceso de compra'', 15),
    (16, CAST(1 AS bit), N''EN_ENTREGA'', N''Compra en proceso de entrega.'', N''En proceso de entrega'', 16),
    (17, CAST(1 AS bit), N''FINALIZADA'', N''Proceso de adquisición finalizado.'', N''Finalizada'', 17)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[ADQ_Estatus]'))
        SET IDENTITY_INSERT [ADQ_Estatus] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Adjuntos_Solicitud] ON [ADQ_Adjuntos] ([SolicitudId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Adjuntos_Solicitud_Tipo] ON [ADQ_Adjuntos] ([SolicitudId], [TipoDocumento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Adjuntos_UsuarioCargaId] ON [ADQ_Adjuntos] ([UsuarioCargaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Aprobaciones_Solicitud] ON [ADQ_Aprobaciones] ([SolicitudId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Aprobaciones_Solicitud_Tipo_Orden] ON [ADQ_Aprobaciones] ([SolicitudId], [TipoAprobacion], [Orden]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Aprobaciones_Usuario_Estatus] ON [ADQ_Aprobaciones] ([UsuarioAprobadorId], [Estatus]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Asignaciones_Solicitud] ON [ADQ_Asignaciones] ([SolicitudId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Asignaciones_Usuario_Activa] ON [ADQ_Asignaciones] ([UsuarioAsignadoId], [Activa]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Asignaciones_UsuarioAsignadorId] ON [ADQ_Asignaciones] ([UsuarioAsignadorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Comentarios_Solicitud_Fecha] ON [ADQ_Comentarios] ([SolicitudId], [FechaCreacion]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Comentarios_UsuarioId] ON [ADQ_Comentarios] ([UsuarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_ComentariosAdjuntos_Comentario] ON [ADQ_ComentariosAdjuntos] ([ComentarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Estatus_Orden] ON [ADQ_Estatus] ([Orden]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE UNIQUE INDEX [UX_ADQ_Estatus_Codigo] ON [ADQ_Estatus] ([Codigo]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Historial_EstatusAnteriorId] ON [ADQ_Historial] ([EstatusAnteriorId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Historial_EstatusNuevoId] ON [ADQ_Historial] ([EstatusNuevoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Historial_Solicitud] ON [ADQ_Historial] ([SolicitudId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Historial_Solicitud_Fecha] ON [ADQ_Historial] ([SolicitudId], [FechaEvento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Historial_TipoEvento] ON [ADQ_Historial] ([TipoEvento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Historial_UsuarioId] ON [ADQ_Historial] ([UsuarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_PermisosUsuarios_FechaModificacion] ON [ADQ_PermisosUsuarios] ([FechaModificacion]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE UNIQUE INDEX [UX_ADQ_PermisosUsuarios_UsuarioId] ON [ADQ_PermisosUsuarios] ([UsuarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Solicitudes_Area] ON [ADQ_Solicitudes] ([AreaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Solicitudes_EmpleadoSolicitanteId] ON [ADQ_Solicitudes] ([EmpleadoSolicitanteId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Solicitudes_Estatus] ON [ADQ_Solicitudes] ([EstatusId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Solicitudes_Estatus_Fecha] ON [ADQ_Solicitudes] ([EstatusId], [FechaSolicitud]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Solicitudes_FechaSolicitud] ON [ADQ_Solicitudes] ([FechaSolicitud]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Solicitudes_UsuarioAsignado] ON [ADQ_Solicitudes] ([UsuarioAsignadoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Solicitudes_UsuarioSolicitante] ON [ADQ_Solicitudes] ([UsuarioSolicitanteId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE UNIQUE INDEX [UX_ADQ_Solicitudes_Folio] ON [ADQ_Solicitudes] ([Folio]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_SolicitudesDetalle_Solicitud] ON [ADQ_SolicitudesDetalle] ([SolicitudId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_SolicitudesDetalle_Solicitud_Orden] ON [ADQ_SolicitudesDetalle] ([SolicitudId], [Orden]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260824205324_CrearModuloAdquisiciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260824205324_CrearModuloAdquisiciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260826184934_AgregarTiposDocumentalesEmpresasCompliance'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivoEmpresa]'))
        SET IDENTITY_INSERT [TipoArchivoEmpresa] ON;
    EXEC(N'INSERT INTO [TipoArchivoEmpresa] ([Id], [Description])
    VALUES (14, N''ActasAdicionales''),
    (15, N''PoderNotarial''),
    (16, N''INEAccionistas''),
    (17, N''CSFAccionistas''),
    (18, N''ComprobanteDomicilioAccionistas''),
    (19, N''DeclaracionAnualMensual''),
    (20, N''OpinionCumplimientoSAT''),
    (21, N''PruebaVida'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Description') AND [object_id] = OBJECT_ID(N'[TipoArchivoEmpresa]'))
        SET IDENTITY_INSERT [TipoArchivoEmpresa] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260826184934_AgregarTiposDocumentalesEmpresasCompliance'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260826184934_AgregarTiposDocumentalesEmpresasCompliance', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260827220341_CrearCotizacionesAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_Cotizaciones] (
        [Id] int NOT NULL IDENTITY,
        [SolicitudId] int NOT NULL,
        [ProveedorId] int NULL,
        [NombreProveedor] nvarchar(250) NOT NULL,
        [RfcProveedor] nvarchar(50) NULL,
        [ContactoProveedor] nvarchar(250) NULL,
        [EmailProveedor] nvarchar(250) NULL,
        [TelefonoProveedor] nvarchar(50) NULL,
        [Subtotal] decimal(18,2) NOT NULL,
        [AplicaIva] bit NOT NULL,
        [PorcentajeIva] decimal(5,2) NOT NULL,
        [ImporteIva] decimal(18,2) NOT NULL,
        [Total] decimal(18,2) NOT NULL,
        [Observaciones] nvarchar(3000) NULL,
        [EsPrincipal] bit NOT NULL,
        [Finalizada] bit NOT NULL,
        [Eliminado] bit NOT NULL,
        [UsuarioCreadorId] nvarchar(450) NOT NULL,
        [FechaCreacion] datetime2 NOT NULL,
        [FechaModificacion] datetime2 NULL,
        [FechaFinalizacion] datetime2 NULL,
        CONSTRAINT [PK_ADQ_Cotizaciones] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_Cotizaciones_ADQ_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [ADQ_Solicitudes] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260827220341_CrearCotizacionesAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_CotizacionAdjuntos] (
        [Id] int NOT NULL IDENTITY,
        [CotizacionId] int NOT NULL,
        [NombreOriginal] nvarchar(300) NOT NULL,
        [NombreAlmacenado] nvarchar(300) NOT NULL,
        [RutaArchivo] nvarchar(500) NOT NULL,
        [Extension] nvarchar(20) NOT NULL,
        [MimeType] nvarchar(150) NOT NULL,
        [TamanoBytes] bigint NOT NULL,
        [UsuarioCargaId] nvarchar(450) NOT NULL,
        [FechaCarga] datetime2 NOT NULL,
        [Eliminado] bit NOT NULL,
        CONSTRAINT [PK_ADQ_CotizacionAdjuntos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_CotizacionAdjuntos_ADQ_Cotizaciones_CotizacionId] FOREIGN KEY ([CotizacionId]) REFERENCES [ADQ_Cotizaciones] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260827220341_CrearCotizacionesAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_CotizacionDetalles] (
        [Id] int NOT NULL IDENTITY,
        [CotizacionId] int NOT NULL,
        [ProductoServicio] nvarchar(500) NOT NULL,
        [Descripcion] nvarchar(2000) NULL,
        [Cantidad] decimal(18,4) NOT NULL,
        [Unidad] nvarchar(100) NOT NULL,
        [PrecioUnitario] decimal(18,2) NOT NULL,
        [Importe] decimal(18,2) NOT NULL,
        [Orden] int NOT NULL,
        [Eliminado] bit NOT NULL,
        CONSTRAINT [PK_ADQ_CotizacionDetalles] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_CotizacionDetalles_ADQ_Cotizaciones_CotizacionId] FOREIGN KEY ([CotizacionId]) REFERENCES [ADQ_Cotizaciones] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260827220341_CrearCotizacionesAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_CotizacionAdjuntos_CotizacionId] ON [ADQ_CotizacionAdjuntos] ([CotizacionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260827220341_CrearCotizacionesAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_CotizacionDetalles_CotizacionId] ON [ADQ_CotizacionDetalles] ([CotizacionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260827220341_CrearCotizacionesAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_Cotizaciones_SolicitudId] ON [ADQ_Cotizaciones] ([SolicitudId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260827220341_CrearCotizacionesAdquisiciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260827220341_CrearCotizacionesAdquisiciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260828175515_AgregarEvidenciaDetalleCotizacion'
)
BEGIN
    ALTER TABLE [ADQ_CotizacionAdjuntos] ADD [CotizacionDetalleId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260828175515_AgregarEvidenciaDetalleCotizacion'
)
BEGIN
    CREATE INDEX [IX_ADQ_CotizacionAdjuntos_CotizacionDetalleId] ON [ADQ_CotizacionAdjuntos] ([CotizacionDetalleId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260828175515_AgregarEvidenciaDetalleCotizacion'
)
BEGIN
    ALTER TABLE [ADQ_CotizacionAdjuntos] ADD CONSTRAINT [FK_ADQ_CotizacionAdjuntos_ADQ_CotizacionDetalles_CotizacionDetalleId] FOREIGN KEY ([CotizacionDetalleId]) REFERENCES [ADQ_CotizacionDetalles] ([Id]) ON DELETE NO ACTION;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260828175515_AgregarEvidenciaDetalleCotizacion'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260828175515_AgregarEvidenciaDetalleCotizacion', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260831180242_CrearAprobacionesPresupuestalesAdquisiciones'
)
BEGIN
    ALTER TABLE [ADQ_PermisosUsuarios] ADD [PuedeAprobarPresupuesto] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260831180242_CrearAprobacionesPresupuestalesAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_AprobacionesPresupuestales] (
        [Id] int NOT NULL IDENTITY,
        [SolicitudId] int NOT NULL,
        [CotizacionId] int NOT NULL,
        [MontoSolicitado] decimal(18,2) NOT NULL,
        [UsuarioSolicitaId] nvarchar(450) NOT NULL,
        [FechaSolicitud] datetime2 NOT NULL,
        [UsuarioAprobadorId] nvarchar(450) NULL,
        [FechaRespuesta] datetime2 NULL,
        [Estatus] nvarchar(50) NOT NULL,
        [ComentarioSolicitud] nvarchar(3000) NULL,
        [ComentarioRespuesta] nvarchar(3000) NULL,
        [Eliminado] bit NOT NULL,
        CONSTRAINT [PK_ADQ_AprobacionesPresupuestales] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_AprobacionesPresupuestales_ADQ_Cotizaciones_CotizacionId] FOREIGN KEY ([CotizacionId]) REFERENCES [ADQ_Cotizaciones] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_AprobacionesPresupuestales_ADQ_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [ADQ_Solicitudes] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260831180242_CrearAprobacionesPresupuestalesAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_AprobacionesPresupuestales_CotizacionId] ON [ADQ_AprobacionesPresupuestales] ([CotizacionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260831180242_CrearAprobacionesPresupuestalesAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_AprobacionesPresupuestales_SolicitudId] ON [ADQ_AprobacionesPresupuestales] ([SolicitudId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260831180242_CrearAprobacionesPresupuestalesAdquisiciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260831180242_CrearAprobacionesPresupuestalesAdquisiciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260901192400_CrearDetalleAprobacionPresupuestalAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_AprobacionesPresupuestalesDetalle] (
        [Id] int NOT NULL IDENTITY,
        [AprobacionPresupuestalId] int NOT NULL,
        [Orden] int NOT NULL,
        [TipoAprobador] nvarchar(100) NOT NULL,
        [NombreEtapa] nvarchar(150) NOT NULL,
        [UsuarioAprobadorId] nvarchar(450) NULL,
        [Estatus] nvarchar(30) NOT NULL,
        [EsActual] bit NOT NULL,
        [Comentario] nvarchar(3000) NULL,
        [FechaDecision] datetime2 NULL,
        [FechaCreacion] datetime2 NOT NULL,
        [Eliminado] bit NOT NULL,
        CONSTRAINT [PK_ADQ_AprobacionesPresupuestalesDetalle] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_AprobacionesPresupuestalesDetalle_ADQ_AprobacionesPresupuestales_AprobacionPresupuestalId] FOREIGN KEY ([AprobacionPresupuestalId]) REFERENCES [ADQ_AprobacionesPresupuestales] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260901192400_CrearDetalleAprobacionPresupuestalAdquisiciones'
)
BEGIN
    CREATE UNIQUE INDEX [IX_ADQ_AprobacionesPresupuestalesDetalle_AprobacionPresupuestalId_Orden] ON [ADQ_AprobacionesPresupuestalesDetalle] ([AprobacionPresupuestalId], [Orden]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260901192400_CrearDetalleAprobacionPresupuestalAdquisiciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260901192400_CrearDetalleAprobacionPresupuestalAdquisiciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260901195104_AgregarNivelPresupuestalPermisosAdquisiciones'
)
BEGIN
    ALTER TABLE [ADQ_PermisosUsuarios] ADD [NivelPresupuestal] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260901195104_AgregarNivelPresupuestalPermisosAdquisiciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260901195104_AgregarNivelPresupuestalPermisosAdquisiciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260908200231_CrearConfiguracionYObservadoresAprobacionPresupuestal'
)
BEGIN
    CREATE TABLE [ADQ_ConfiguracionAprobacionPresupuestal] (
        [Id] int NOT NULL IDENTITY,
        [Orden] int NOT NULL,
        [TipoEtapa] nvarchar(100) NOT NULL,
        [NombreEtapa] nvarchar(150) NOT NULL,
        [UsuarioResponsableId] nvarchar(450) NOT NULL,
        [UsuarioAsistenteId] nvarchar(450) NULL,
        [AsistenteRecibeCopia] bit NOT NULL,
        [RecibirCopiaDesdeOrden] int NULL,
        [Activo] bit NOT NULL,
        [FechaCreacion] datetime2 NOT NULL,
        [FechaModificacion] datetime2 NULL,
        [UsuarioModificacionId] nvarchar(450) NULL,
        [Eliminado] bit NOT NULL,
        CONSTRAINT [PK_ADQ_ConfiguracionAprobacionPresupuestal] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260908200231_CrearConfiguracionYObservadoresAprobacionPresupuestal'
)
BEGIN
    CREATE TABLE [ADQ_AprobacionesPresupuestalesObservadores] (
        [Id] int NOT NULL IDENTITY,
        [AprobacionPresupuestalId] int NOT NULL,
        [UsuarioId] nvarchar(450) NOT NULL,
        [TipoObservador] nvarchar(100) NOT NULL,
        [NombreOrigen] nvarchar(150) NOT NULL,
        [OrdenActivacion] int NOT NULL,
        [Activo] bit NOT NULL,
        [FechaActivacion] datetime2 NULL,
        [FechaCreacion] datetime2 NOT NULL,
        [Eliminado] bit NOT NULL,
        CONSTRAINT [PK_ADQ_AprobacionesPresupuestalesObservadores] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_AprobacionesPresupuestalesObservadores_ADQ_AprobacionesPresupuestales_AprobacionPresupuestalId] FOREIGN KEY ([AprobacionPresupuestalId]) REFERENCES [ADQ_AprobacionesPresupuestales] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260908200231_CrearConfiguracionYObservadoresAprobacionPresupuestal'
)
BEGIN
    CREATE INDEX [IX_ADQ_ConfiguracionAprobacionPresupuestal_Orden_Activo_Eliminado] ON [ADQ_ConfiguracionAprobacionPresupuestal] ([Orden], [Activo], [Eliminado]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260908200231_CrearConfiguracionYObservadoresAprobacionPresupuestal'
)
BEGIN
    CREATE INDEX [IX_ADQ_AprobacionesPresupuestalesObservadores_AprobacionPresupuestalId_UsuarioId] ON [ADQ_AprobacionesPresupuestalesObservadores] ([AprobacionPresupuestalId], [UsuarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260908200231_CrearConfiguracionYObservadoresAprobacionPresupuestal'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260908200231_CrearConfiguracionYObservadoresAprobacionPresupuestal', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE TABLE [ADQ_AprobacionesPresupuestalesEventos] (
        [Id] bigint NOT NULL IDENTITY,
        [AprobacionPresupuestalId] int NOT NULL,
        [AprobacionPresupuestalDetalleId] int NULL,
        [TipoEvento] nvarchar(100) NOT NULL,
        [Descripcion] nvarchar(500) NOT NULL,
        [UsuarioId] nvarchar(450) NULL,
        [OrdenEtapa] int NULL,
        [NombreEtapa] nvarchar(150) NULL,
        [EstatusAnterior] nvarchar(50) NULL,
        [EstatusNuevo] nvarchar(50) NULL,
        [FechaEvento] datetime2 NOT NULL,
        [DireccionIp] nvarchar(64) NULL,
        [Eliminado] bit NOT NULL,
        CONSTRAINT [PK_ADQ_AprobacionesPresupuestalesEventos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_AprobacionesPresupuestalesEventos_ADQ_AprobacionesPresupuestalesDetalle_AprobacionPresupuestalDetalleId] FOREIGN KEY ([AprobacionPresupuestalDetalleId]) REFERENCES [ADQ_AprobacionesPresupuestalesDetalle] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_AprobacionesPresupuestalesEventos_ADQ_AprobacionesPresupuestales_AprobacionPresupuestalId] FOREIGN KEY ([AprobacionPresupuestalId]) REFERENCES [ADQ_AprobacionesPresupuestales] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE TABLE [ADQ_FirmasUsuario] (
        [Id] int NOT NULL IDENTITY,
        [UsuarioId] nvarchar(450) NOT NULL,
        [NombreFirma] nvarchar(150) NOT NULL,
        [TipoFirma] nvarchar(30) NOT NULL,
        [RutaArchivo] nvarchar(1000) NOT NULL,
        [HashArchivo] nvarchar(128) NOT NULL,
        [EsPredeterminada] bit NOT NULL,
        [TotalUsos] int NOT NULL,
        [FechaUltimoUso] datetime2 NULL,
        [FechaCreacion] datetime2 NOT NULL,
        [FechaModificacion] datetime2 NULL,
        [Activa] bit NOT NULL,
        [Eliminado] bit NOT NULL,
        CONSTRAINT [PK_ADQ_FirmasUsuario] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE TABLE [ADQ_SeguridadFirmaUsuario] (
        [Id] int NOT NULL IDENTITY,
        [UsuarioId] nvarchar(450) NOT NULL,
        [PinHash] nvarchar(1000) NOT NULL,
        [IntentosFallidos] int NOT NULL,
        [BloqueadoHasta] datetime2 NULL,
        [FechaConfiguracion] datetime2 NOT NULL,
        [FechaModificacion] datetime2 NULL,
        [Activo] bit NOT NULL,
        [Eliminado] bit NOT NULL,
        CONSTRAINT [PK_ADQ_SeguridadFirmaUsuario] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE TABLE [ADQ_FirmasAprobacionPresupuestal] (
        [Id] int NOT NULL IDENTITY,
        [AprobacionPresupuestalDetalleId] int NOT NULL,
        [FirmaUsuarioId] int NULL,
        [UsuarioFirmanteId] nvarchar(450) NOT NULL,
        [NombreFirmante] nvarchar(250) NOT NULL,
        [EmailFirmante] nvarchar(256) NULL,
        [OrdenEtapa] int NOT NULL,
        [NombreEtapa] nvarchar(150) NOT NULL,
        [TipoFirma] nvarchar(30) NOT NULL,
        [RutaFirmaSnapshot] nvarchar(1000) NOT NULL,
        [HashFirma] nvarchar(128) NOT NULL,
        [HashContextoFirmado] nvarchar(128) NULL,
        [Decision] nvarchar(30) NOT NULL,
        [FechaFirma] datetime2 NOT NULL,
        [DireccionIp] nvarchar(64) NULL,
        [UserAgent] nvarchar(500) NULL,
        [Eliminado] bit NOT NULL,
        CONSTRAINT [PK_ADQ_FirmasAprobacionPresupuestal] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_FirmasAprobacionPresupuestal_ADQ_AprobacionesPresupuestalesDetalle_AprobacionPresupuestalDetalleId] FOREIGN KEY ([AprobacionPresupuestalDetalleId]) REFERENCES [ADQ_AprobacionesPresupuestalesDetalle] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_FirmasAprobacionPresupuestal_ADQ_FirmasUsuario_FirmaUsuarioId] FOREIGN KEY ([FirmaUsuarioId]) REFERENCES [ADQ_FirmasUsuario] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE INDEX [IX_ADQ_AprobacionesPresupuestalesEventos_AprobacionPresupuestalDetalleId] ON [ADQ_AprobacionesPresupuestalesEventos] ([AprobacionPresupuestalDetalleId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE INDEX [IX_ADQ_AprobacionesPresupuestalesEventos_AprobacionPresupuestalId_FechaEvento] ON [ADQ_AprobacionesPresupuestalesEventos] ([AprobacionPresupuestalId], [FechaEvento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE INDEX [IX_ADQ_AprobacionesPresupuestalesEventos_UsuarioId_FechaEvento] ON [ADQ_AprobacionesPresupuestalesEventos] ([UsuarioId], [FechaEvento]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE INDEX [IX_ADQ_FirmasAprobacionPresupuestal_AprobacionPresupuestalDetalleId_UsuarioFirmanteId] ON [ADQ_FirmasAprobacionPresupuestal] ([AprobacionPresupuestalDetalleId], [UsuarioFirmanteId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE INDEX [IX_ADQ_FirmasAprobacionPresupuestal_FirmaUsuarioId] ON [ADQ_FirmasAprobacionPresupuestal] ([FirmaUsuarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE INDEX [IX_ADQ_FirmasAprobacionPresupuestal_UsuarioFirmanteId_FechaFirma] ON [ADQ_FirmasAprobacionPresupuestal] ([UsuarioFirmanteId], [FechaFirma]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE INDEX [IX_ADQ_FirmasUsuario_UsuarioId_Activa_Eliminado] ON [ADQ_FirmasUsuario] ([UsuarioId], [Activa], [Eliminado]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE INDEX [IX_ADQ_FirmasUsuario_UsuarioId_FechaUltimoUso] ON [ADQ_FirmasUsuario] ([UsuarioId], [FechaUltimoUso]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    CREATE UNIQUE INDEX [IX_ADQ_SeguridadFirmaUsuario_UsuarioId] ON [ADQ_SeguridadFirmaUsuario] ([UsuarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260911175930_AgregarFirmasYAuditoriaAprobacionPresupuestal', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911215727_AgregarTipoDocumentoSolicitudAdquisiciones'
)
BEGIN
    ALTER TABLE [ADQ_Solicitudes] ADD [TipoDocumentoSolicitud] nvarchar(30) NOT NULL DEFAULT N'Cotizaciones';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260911215727_AgregarTipoDocumentoSolicitudAdquisiciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260911215727_AgregarTipoDocumentoSolicitudAdquisiciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260914194640_CrearSolicitudPagoAdquisiciones'
)
BEGIN
    CREATE TABLE [ADQ_SolicitudesPago] (
        [Id] int NOT NULL IDENTITY,
        [SolicitudId] int NOT NULL,
        [AprobacionPresupuestalId] int NOT NULL,
        [CotizacionId] int NOT NULL,
        [Compania] nvarchar(250) NOT NULL,
        [AreaSolicitante] nvarchar(250) NOT NULL,
        [Moneda] nvarchar(30) NOT NULL,
        [FormaPago] nvarchar(30) NOT NULL,
        [ConceptoPago] nvarchar(max) NOT NULL,
        [NombreProveedor] nvarchar(250) NOT NULL,
        [Banco] nvarchar(250) NULL,
        [Cuenta] nvarchar(100) NULL,
        [ClabeInterbancaria] nvarchar(100) NULL,
        [ComprobanteAdjunto] bit NOT NULL,
        [Subtotal] decimal(18,2) NOT NULL,
        [Iva] decimal(18,2) NOT NULL,
        [RetencionIva] decimal(18,2) NOT NULL,
        [RetencionIsr] decimal(18,2) NOT NULL,
        [OtrosImpuestos] decimal(18,2) NOT NULL,
        [OtrosServicios] decimal(18,2) NOT NULL,
        [Total] decimal(18,2) NOT NULL,
        [TipoDocumentoSolicitud] nvarchar(30) NOT NULL,
        [FechaSolicitud] datetime2 NOT NULL,
        [FechaGeneracion] datetime2 NOT NULL,
        [UsuarioGeneracionId] nvarchar(450) NULL,
        [NombreArchivo] nvarchar(260) NULL,
        [RutaArchivo] nvarchar(1000) NULL,
        [HashArchivo] nvarchar(128) NULL,
        [PdfGenerado] bit NOT NULL,
        [Eliminado] bit NOT NULL,
        CONSTRAINT [PK_ADQ_SolicitudesPago] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_ADQ_SolicitudesPago_ADQ_AprobacionesPresupuestales_AprobacionPresupuestalId] FOREIGN KEY ([AprobacionPresupuestalId]) REFERENCES [ADQ_AprobacionesPresupuestales] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_SolicitudesPago_ADQ_Cotizaciones_CotizacionId] FOREIGN KEY ([CotizacionId]) REFERENCES [ADQ_Cotizaciones] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ADQ_SolicitudesPago_ADQ_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [ADQ_Solicitudes] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260914194640_CrearSolicitudPagoAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_SolicitudesPago_AprobacionPresupuestalId] ON [ADQ_SolicitudesPago] ([AprobacionPresupuestalId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260914194640_CrearSolicitudPagoAdquisiciones'
)
BEGIN
    CREATE INDEX [IX_ADQ_SolicitudesPago_CotizacionId] ON [ADQ_SolicitudesPago] ([CotizacionId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260914194640_CrearSolicitudPagoAdquisiciones'
)
BEGIN
    CREATE UNIQUE INDEX [IX_ADQ_SolicitudesPago_SolicitudId] ON [ADQ_SolicitudesPago] ([SolicitudId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260914194640_CrearSolicitudPagoAdquisiciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260914194640_CrearSolicitudPagoAdquisiciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260915180352_AmpliarComentarioAusencias'
)
BEGIN
    DECLARE @var86 sysname;
    SELECT @var86 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Ausencias]') AND [c].[name] = N'Comentario');
    IF @var86 IS NOT NULL EXEC(N'ALTER TABLE [Ausencias] DROP CONSTRAINT [' + @var86 + '];');
    ALTER TABLE [Ausencias] ALTER COLUMN [Comentario] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260915180352_AmpliarComentarioAusencias'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260915180352_AmpliarComentarioAusencias', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260915181627_RestaurarLimiteComentarioAusencias'
)
BEGIN
    DECLARE @var87 sysname;
    SELECT @var87 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Ausencias]') AND [c].[name] = N'Comentario');
    IF @var87 IS NOT NULL EXEC(N'ALTER TABLE [Ausencias] DROP CONSTRAINT [' + @var87 + '];');
    ALTER TABLE [Ausencias] ALTER COLUMN [Comentario] nvarchar(1000) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260915181627_RestaurarLimiteComentarioAusencias'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260915181627_RestaurarLimiteComentarioAusencias', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260921224156_PermitirSolicitudPagoAntesAprobacionPresupuestal'
)
BEGIN
    DECLARE @var88 sysname;
    SELECT @var88 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ADQ_SolicitudesPago]') AND [c].[name] = N'AprobacionPresupuestalId');
    IF @var88 IS NOT NULL EXEC(N'ALTER TABLE [ADQ_SolicitudesPago] DROP CONSTRAINT [' + @var88 + '];');
    ALTER TABLE [ADQ_SolicitudesPago] ALTER COLUMN [AprobacionPresupuestalId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260921224156_PermitirSolicitudPagoAntesAprobacionPresupuestal'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-09-21T16:41:53.3740810-06:00''
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260921224156_PermitirSolicitudPagoAntesAprobacionPresupuestal'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-09-21T16:41:53.3740825-06:00''
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260921224156_PermitirSolicitudPagoAntesAprobacionPresupuestal'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-09-21T16:41:53.3740826-06:00''
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260921224156_PermitirSolicitudPagoAntesAprobacionPresupuestal'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-09-21T16:41:53.3740828-06:00''
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260921224156_PermitirSolicitudPagoAntesAprobacionPresupuestal'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-09-21T16:41:53.3740828-06:00''
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260921224156_PermitirSolicitudPagoAntesAprobacionPresupuestal'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-09-21T16:41:53.3740830-06:00''
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260921224156_PermitirSolicitudPagoAntesAprobacionPresupuestal'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-09-21T16:41:53.3740831-06:00''
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260921224156_PermitirSolicitudPagoAntesAprobacionPresupuestal'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-09-21T16:41:53.3740831-06:00''
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260921224156_PermitirSolicitudPagoAntesAprobacionPresupuestal'
)
BEGIN
    EXEC(N'UPDATE [TiposDocumento] SET [FechaCreacion] = ''2026-09-21T16:41:53.3740832-06:00''
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260921224156_PermitirSolicitudPagoAntesAprobacionPresupuestal'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260921224156_PermitirSolicitudPagoAntesAprobacionPresupuestal', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260922183955_AgregarVacacionesSiguientePeriodo'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [DescuentoSiguientePeriodoAplicado] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260922183955_AgregarVacacionesSiguientePeriodo'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [DiasPendientesSiguientePeriodo] decimal(18,2) NOT NULL DEFAULT 0.0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260922183955_AgregarVacacionesSiguientePeriodo'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [EsVacacionSiguientePeriodo] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260922183955_AgregarVacacionesSiguientePeriodo'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [FechaAplicacionDescuentoSiguientePeriodo] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260922183955_AgregarVacacionesSiguientePeriodo'
)
BEGIN
    ALTER TABLE [SolicitudesVacaciones] ADD [FechaProgramadaDescuentoSiguientePeriodo] datetime2 NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260922183955_AgregarVacacionesSiguientePeriodo'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260922183955_AgregarVacacionesSiguientePeriodo', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260923180010_FixCodePermisosUsuariosAdquisiciones'
)
BEGIN
    ALTER TABLE [ADQ_PermisosUsuarios] ADD [PuedeCrear] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260923180010_FixCodePermisosUsuariosAdquisiciones'
)
BEGIN
    ALTER TABLE [ADQ_PermisosUsuarios] ADD [PuedeDescargar] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260923180010_FixCodePermisosUsuariosAdquisiciones'
)
BEGIN
    ALTER TABLE [ADQ_PermisosUsuarios] ADD [PuedeEditar] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260923180010_FixCodePermisosUsuariosAdquisiciones'
)
BEGIN
    ALTER TABLE [ADQ_PermisosUsuarios] ADD [PuedeEliminar] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260923180010_FixCodePermisosUsuariosAdquisiciones'
)
BEGIN
    ALTER TABLE [ADQ_PermisosUsuarios] ADD [PuedeTodo] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260923180010_FixCodePermisosUsuariosAdquisiciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260923180010_FixCodePermisosUsuariosAdquisiciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260929192543_AgregarImagenActivoFijo'
)
BEGIN
    ALTER TABLE [ActivosFijos] ADD [ImagenActivo] nvarchar(500) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260929192543_AgregarImagenActivoFijo'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260929192543_AgregarImagenActivoFijo', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    IF SCHEMA_ID(N'TimeIntegracion') IS NULL EXEC(N'CREATE SCHEMA [TimeIntegracion];');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    CREATE TABLE [TimeIntegracion].[Actividades] (
        [Id] bigint NOT NULL,
        [PeriodoId] bigint NULL,
        [UsuarioId] bigint NULL,
        [ClaveId] bigint NULL,
        [Actividad] nvarchar(100) NULL,
        [DepartamentoActividadId] bigint NULL,
        [Orden] int NULL,
        [CreatedAt] datetime2 NULL,
        [UpdatedAt] datetime2 NULL,
        CONSTRAINT [PK_Actividades] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    CREATE TABLE [TimeIntegracion].[Claves] (
        [Id] bigint NOT NULL,
        [EmpresaId] bigint NULL,
        [DepartamentoId] bigint NULL,
        [Proyecto] nvarchar(150) NULL,
        [Clave] nvarchar(15) NULL,
        [Incremental] int NULL,
        [Tipo] tinyint NULL,
        [Estatus] tinyint NULL,
        [CreatedAt] datetime2 NULL,
        [UpdatedAt] datetime2 NULL,
        CONSTRAINT [PK_Claves] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    CREATE TABLE [TimeIntegracion].[Departamentos] (
        [Id] bigint NOT NULL,
        [Nombre] nvarchar(100) NULL,
        [Clave] nvarchar(5) NULL,
        [Estatus] tinyint NULL,
        [Incremental] int NULL,
        [CreatedAt] datetime2 NULL,
        [UpdatedAt] datetime2 NULL,
        CONSTRAINT [PK_Departamentos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    CREATE TABLE [TimeIntegracion].[EstadoSincronizacion] (
        [Tabla] nvarchar(100) NOT NULL,
        [UltimoId] bigint NOT NULL DEFAULT CAST(0 AS bigint),
        [UltimoUpperId] bigint NULL,
        [UltimaEjecucion] datetime2 NULL,
        [Estado] nvarchar(30) NULL,
        [RegistrosProcesados] bigint NOT NULL DEFAULT CAST(0 AS bigint),
        [Error] nvarchar(2000) NULL,
        CONSTRAINT [PK_EstadoSincronizacion] PRIMARY KEY ([Tabla])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    CREATE TABLE [TimeIntegracion].[Horas] (
        [Id] bigint NOT NULL,
        [Fecha] date NULL,
        [Horas] float NULL,
        [ActividadId] bigint NULL,
        [CreatedAt] datetime2 NULL,
        [UpdatedAt] datetime2 NULL,
        CONSTRAINT [PK_Horas] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    CREATE TABLE [TimeIntegracion].[Usuarios] (
        [Id] bigint NOT NULL,
        [Nombre] nvarchar(191) NULL,
        [Email] nvarchar(191) NULL,
        [DepartamentoId] bigint NULL,
        [Estatus] tinyint NULL,
        [CreatedAt] datetime2 NULL,
        [UpdatedAt] datetime2 NULL,
        CONSTRAINT [PK_Usuarios] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    CREATE INDEX [IX_Actividades_UsuarioId_ClaveId] ON [TimeIntegracion].[Actividades] ([UsuarioId], [ClaveId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    CREATE INDEX [IX_Claves_DepartamentoId] ON [TimeIntegracion].[Claves] ([DepartamentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    CREATE INDEX [IX_Horas_ActividadId] ON [TimeIntegracion].[Horas] ([ActividadId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    CREATE INDEX [IX_Horas_Fecha] ON [TimeIntegracion].[Horas] ([Fecha]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    CREATE INDEX [IX_Usuarios_DepartamentoId] ON [TimeIntegracion].[Usuarios] ([DepartamentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022205220_AddTimeIntegrationEntities'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261022205220_AddTimeIntegrationEntities', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022221334_AddTimeEmpresasGrupos'
)
BEGIN
    CREATE TABLE [TimeIntegracion].[Empresas] (
        [Id] bigint NOT NULL,
        [Nombre] nvarchar(150) NULL,
        [Tipo] tinyint NULL,
        [Estatus] tinyint NULL,
        [Incremental] int NULL,
        [GrupoId] bigint NULL,
        [Clave] nvarchar(7) NULL,
        [CreatedAt] datetime2 NULL,
        [UpdatedAt] datetime2 NULL,
        CONSTRAINT [PK_Empresas] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022221334_AddTimeEmpresasGrupos'
)
BEGIN
    CREATE TABLE [TimeIntegracion].[Grupos] (
        [Id] bigint NOT NULL,
        [Nombre] nvarchar(50) NULL,
        [Estatus] tinyint NULL,
        [CreatedAt] datetime2 NULL,
        [UpdatedAt] datetime2 NULL,
        CONSTRAINT [PK_Grupos] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022221334_AddTimeEmpresasGrupos'
)
BEGIN
    CREATE INDEX [IX_Empresas_GrupoId] ON [TimeIntegracion].[Empresas] ([GrupoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022221334_AddTimeEmpresasGrupos'
)
BEGIN
    CREATE INDEX [IX_Empresas_Nombre] ON [TimeIntegracion].[Empresas] ([Nombre]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022221334_AddTimeEmpresasGrupos'
)
BEGIN
    CREATE INDEX [IX_Grupos_Nombre] ON [TimeIntegracion].[Grupos] ([Nombre]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261022221334_AddTimeEmpresasGrupos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261022221334_AddTimeEmpresasGrupos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261028044633_AddTimeHallazgosConciliacion'
)
BEGIN
    CREATE TABLE [TimeIntegracion].[HallazgosConciliacion] (
        [Id] bigint NOT NULL IDENTITY,
        [TablaOrigen] nvarchar(50) NOT NULL,
        [RegistroOrigenId] bigint NOT NULL,
        [TipoHallazgo] nvarchar(50) NOT NULL,
        [Estado] nvarchar(30) NOT NULL,
        [PrimeraDeteccion] datetime2 NOT NULL,
        [UltimaRevision] datetime2 NOT NULL,
        [NumeroDetecciones] int NOT NULL,
        [FechaConfirmacion] datetime2 NULL,
        [FechaRecuperacion] datetime2 NULL,
        [Observaciones] nvarchar(1000) NULL,
        CONSTRAINT [PK_HallazgosConciliacion] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261028044633_AddTimeHallazgosConciliacion'
)
BEGIN
    CREATE INDEX [IX_HallazgosConciliacion_Estado_UltimaRevision] ON [TimeIntegracion].[HallazgosConciliacion] ([Estado], [UltimaRevision]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261028044633_AddTimeHallazgosConciliacion'
)
BEGIN
    CREATE UNIQUE INDEX [IX_HallazgosConciliacion_TablaOrigen_RegistroOrigenId_TipoHallazgo] ON [TimeIntegracion].[HallazgosConciliacion] ([TablaOrigen], [RegistroOrigenId], [TipoHallazgo]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261028044633_AddTimeHallazgosConciliacion'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261028044633_AddTimeHallazgosConciliacion', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261103195514_AddTimeEmpresaClasificacion'
)
BEGIN
    CREATE TABLE [TimeEmpresaClasificaciones] (
        [Id] int NOT NULL IDENTITY,
        [NombreEmpresa] nvarchar(300) NOT NULL,
        [Tipo] nvarchar(20) NOT NULL,
        CONSTRAINT [PK_TimeEmpresaClasificaciones] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261103195514_AddTimeEmpresaClasificacion'
)
BEGIN
    CREATE INDEX [IX_TimeEmpresaClasificaciones_NombreEmpresa] ON [TimeEmpresaClasificaciones] ([NombreEmpresa]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261103195514_AddTimeEmpresaClasificacion'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261103195514_AddTimeEmpresaClasificacion', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261103215748_AddTimeTipoClasificacion'
)
BEGIN
    CREATE TABLE [TimeTipoClasificaciones] (
        [Id] int NOT NULL IDENTITY,
        [NombreUsuario] nvarchar(300) NOT NULL,
        [NombreEmpresa] nvarchar(300) NOT NULL,
        [Actividad] nvarchar(300) NOT NULL,
        [Descripcion] nvarchar(1000) NOT NULL,
        [Tipo] nvarchar(50) NOT NULL,
        CONSTRAINT [PK_TimeTipoClasificaciones] PRIMARY KEY ([Id]),
        CONSTRAINT [CK_TimeTipoClasificaciones_Tipo] CHECK ([Tipo] IN ('Administrativa','Back Office','Clientes','Operativa'))
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261103215748_AddTimeTipoClasificacion'
)
BEGIN
    CREATE INDEX [IX_TimeTipoClasificaciones_Relacion] ON [TimeTipoClasificaciones] ([NombreUsuario], [NombreEmpresa], [Actividad], [Descripcion]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261103215748_AddTimeTipoClasificacion'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261103215748_AddTimeTipoClasificacion', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261105174820_HU2_DocumentosObligatoriosEmpresas'
)
BEGIN
    CREATE TABLE [EmpresasDocumentosObligatorios] (
        [EmpresaId] int NOT NULL,
        [TipoArchivoId] int NOT NULL,
        CONSTRAINT [PK_EmpresasDocumentosObligatorios] PRIMARY KEY ([EmpresaId], [TipoArchivoId]),
        CONSTRAINT [FK_EmpresasDocumentosObligatorios_Empresas_EmpresaId] FOREIGN KEY ([EmpresaId]) REFERENCES [Empresas] ([Id]),
        CONSTRAINT [FK_EmpresasDocumentosObligatorios_TipoArchivoEmpresa_TipoArchivoId] FOREIGN KEY ([TipoArchivoId]) REFERENCES [TipoArchivoEmpresa] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261105174820_HU2_DocumentosObligatoriosEmpresas'
)
BEGIN
    CREATE INDEX [IX_EmpresasDocumentosObligatorios_TipoArchivoId] ON [EmpresasDocumentosObligatorios] ([TipoArchivoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261105174820_HU2_DocumentosObligatoriosEmpresas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261105174820_HU2_DocumentosObligatoriosEmpresas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261105192041_HU2_ObligatoriedadGlobalEmpresas'
)
BEGIN
    ALTER TABLE [TipoArchivoEmpresa] ADD [EsObligatorio] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261105192041_HU2_ObligatoriedadGlobalEmpresas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261105192041_HU2_ObligatoriedadGlobalEmpresas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261105200502_HU2_EstadosDocumentalesNotificacionesBancos'
)
BEGIN
    CREATE TABLE [EmpresasEstadosDocumentalesHU2] (
        [EmpresaId] int NOT NULL,
        [FirmaRegla] nvarchar(64) NOT NULL,
        [Completo] bit NOT NULL,
        [FechaEvaluacion] datetime2 NOT NULL,
        [FechaUltimaNotificacion] datetime2 NULL,
        CONSTRAINT [PK_EmpresasEstadosDocumentalesHU2] PRIMARY KEY ([EmpresaId]),
        CONSTRAINT [FK_EmpresasEstadosDocumentalesHU2_Empresas_EmpresaId] FOREIGN KEY ([EmpresaId]) REFERENCES [Empresas] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261105200502_HU2_EstadosDocumentalesNotificacionesBancos'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261105200502_HU2_EstadosDocumentalesNotificacionesBancos', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261106161303_HU2_PermisosIndividualesEmpresas'
)
BEGIN
    CREATE TABLE [EmpresasPermisosUsuariosHU2] (
        [UserId] nvarchar(450) NOT NULL,
        [PuedeVisualizar] bit NOT NULL,
        [PuedeCrear] bit NOT NULL,
        [PuedeEditar] bit NOT NULL,
        [PuedeCargarDocumentos] bit NOT NULL,
        [PuedeDescargar] bit NOT NULL,
        [PuedeDesactivar] bit NOT NULL,
        [PuedeEditarBancos] bit NOT NULL,
        [FechaActualizacion] datetime2 NOT NULL,
        [ActualizadoPorUserId] nvarchar(450) NULL,
        CONSTRAINT [PK_EmpresasPermisosUsuariosHU2] PRIMARY KEY ([UserId]),
        CONSTRAINT [FK_EmpresasPermisosUsuariosHU2_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261106161303_HU2_PermisosIndividualesEmpresas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261106161303_HU2_PermisosIndividualesEmpresas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261107000618_AjustarIndiceTimeTipoClasificacion'
)
BEGIN
    DROP INDEX [IX_TimeTipoClasificaciones_Relacion] ON [TimeTipoClasificaciones];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261107000618_AjustarIndiceTimeTipoClasificacion'
)
BEGIN
    CREATE INDEX [IX_TimeTipoClasificaciones_Relacion] ON [TimeTipoClasificaciones] ([NombreUsuario]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261107000618_AjustarIndiceTimeTipoClasificacion'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261107000618_AjustarIndiceTimeTipoClasificacion', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109202209_AddAdquisicionesPagoParcialidades'
)
BEGIN
    CREATE TABLE [ADQ_SolicitudesPagoParcialidades] (
        [Id] int NOT NULL IDENTITY,
        [SolicitudPagoId] int NOT NULL,
        [NumeroParcialidad] int NOT NULL,
        [Porcentaje] decimal(9,4) NOT NULL,
        [Importe] decimal(18,2) NOT NULL,
        [Estatus] nvarchar(30) NOT NULL,
        [FechaPago] datetime2 NULL,
        [UsuarioPagoId] nvarchar(450) NULL,
        [ReferenciaPago] nvarchar(250) NULL,
        [FechaCreacion] datetime2 NOT NULL,
        [FechaActualizacion] datetime2 NULL,
        [Eliminado] bit NOT NULL,
        CONSTRAINT [PK_ADQ_SolicitudesPagoParcialidades] PRIMARY KEY ([Id]),
        CONSTRAINT [CK_ADQ_Parcialidad_Estatus] CHECK ([Estatus] IN ('Pendiente', 'Pagada')),
        CONSTRAINT [CK_ADQ_Parcialidad_Importe] CHECK ([Importe] > 0),
        CONSTRAINT [CK_ADQ_Parcialidad_Numero] CHECK ([NumeroParcialidad] > 0),
        CONSTRAINT [CK_ADQ_Parcialidad_Porcentaje] CHECK ([Porcentaje] > 0 AND [Porcentaje] <= 100),
        CONSTRAINT [FK_ADQ_SolicitudesPagoParcialidades_ADQ_SolicitudesPago_SolicitudPagoId] FOREIGN KEY ([SolicitudPagoId]) REFERENCES [ADQ_SolicitudesPago] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109202209_AddAdquisicionesPagoParcialidades'
)
BEGIN
    CREATE UNIQUE INDEX [IX_ADQ_SolicitudesPagoParcialidades_SolicitudPagoId_NumeroParcialidad] ON [ADQ_SolicitudesPagoParcialidades] ([SolicitudPagoId], [NumeroParcialidad]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109202209_AddAdquisicionesPagoParcialidades'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261109202209_AddAdquisicionesPagoParcialidades', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109214129_HU1_ComprobantePagoParcialidades'
)
BEGIN
    ALTER TABLE [ADQ_SolicitudesPagoParcialidades] ADD [ComprobanteHashSha256] nvarchar(64) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109214129_HU1_ComprobantePagoParcialidades'
)
BEGIN
    ALTER TABLE [ADQ_SolicitudesPagoParcialidades] ADD [ComprobanteNombreAlmacenado] nvarchar(80) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109214129_HU1_ComprobantePagoParcialidades'
)
BEGIN
    ALTER TABLE [ADQ_SolicitudesPagoParcialidades] ADD [ComprobanteNombreOriginal] nvarchar(260) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109214129_HU1_ComprobantePagoParcialidades'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261109214129_HU1_ComprobantePagoParcialidades', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109221938_AgregarPaginaInternetEmpresas'
)
BEGIN
    ALTER TABLE [Empresas] ADD [PaginaInternet] nvarchar(500) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109221938_AgregarPaginaInternetEmpresas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261109221938_AgregarPaginaInternetEmpresas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261110195858_CorreosDominios_NotificacionesConfigurables'
)
BEGIN
    CREATE TABLE [ConfiguracionesNotificacionesCorreosDominios] (
        [Id] int NOT NULL IDENTITY,
        [Habilitado] bit NOT NULL DEFAULT CAST(1 AS bit),
        [DiasAnticipacion] int NOT NULL DEFAULT 10,
        [DiasEscalamiento] int NOT NULL DEFAULT 2,
        [RecordatoriosDiarios] bit NOT NULL DEFAULT CAST(1 AS bit),
        [NotificarVencidos] bit NOT NULL DEFAULT CAST(1 AS bit),
        [FechaModificacion] datetime2 NULL,
        [UsuarioModificador] nvarchar(450) NULL,
        CONSTRAINT [PK_ConfiguracionesNotificacionesCorreosDominios] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261110195858_CorreosDominios_NotificacionesConfigurables'
)
BEGIN
    CREATE TABLE [DestinatariosNotificacionesCorreosDominios] (
        [Id] int NOT NULL IDENTITY,
        [UserId] nvarchar(450) NULL,
        [CorreoElectronico] nvarchar(256) NULL,
        [Nombre] nvarchar(150) NULL,
        [Activo] bit NOT NULL,
        [FechaCreacion] datetime2 NOT NULL,
        [UsuarioCreador] nvarchar(450) NULL,
        [FechaModificacion] datetime2 NULL,
        [UsuarioModificador] nvarchar(450) NULL,
        CONSTRAINT [PK_DestinatariosNotificacionesCorreosDominios] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DestinatariosNotificacionesCorreosDominios_AspNetUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261110195858_CorreosDominios_NotificacionesConfigurables'
)
BEGIN
    CREATE TABLE [HistorialNotificacionesCorreosDominios] (
        [Id] bigint NOT NULL IDENTITY,
        [CorreoDominioId] int NOT NULL,
        [FechaCaducacion] date NOT NULL,
        [FechaAviso] date NOT NULL,
        [DestinatarioClave] nvarchar(256) NOT NULL,
        [CorreoElectronico] nvarchar(256) NULL,
        [TipoAviso] nvarchar(30) NOT NULL,
        [Canal] nvarchar(30) NOT NULL,
        [Estado] nvarchar(30) NOT NULL,
        [Intentos] int NOT NULL,
        [FechaEnvio] datetime2 NULL,
        [Error] nvarchar(2000) NULL,
        CONSTRAINT [PK_HistorialNotificacionesCorreosDominios] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_HistorialNotificacionesCorreosDominios_CorreosDominios_CorreoDominioId] FOREIGN KEY ([CorreoDominioId]) REFERENCES [CorreosDominios] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261110195858_CorreosDominios_NotificacionesConfigurables'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'DiasAnticipacion', N'DiasEscalamiento', N'FechaModificacion', N'Habilitado', N'NotificarVencidos', N'RecordatoriosDiarios', N'UsuarioModificador') AND [object_id] = OBJECT_ID(N'[ConfiguracionesNotificacionesCorreosDominios]'))
        SET IDENTITY_INSERT [ConfiguracionesNotificacionesCorreosDominios] ON;
    EXEC(N'INSERT INTO [ConfiguracionesNotificacionesCorreosDominios] ([Id], [DiasAnticipacion], [DiasEscalamiento], [FechaModificacion], [Habilitado], [NotificarVencidos], [RecordatoriosDiarios], [UsuarioModificador])
    VALUES (1, 10, 2, NULL, CAST(1 AS bit), CAST(1 AS bit), CAST(1 AS bit), NULL)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'DiasAnticipacion', N'DiasEscalamiento', N'FechaModificacion', N'Habilitado', N'NotificarVencidos', N'RecordatoriosDiarios', N'UsuarioModificador') AND [object_id] = OBJECT_ID(N'[ConfiguracionesNotificacionesCorreosDominios]'))
        SET IDENTITY_INSERT [ConfiguracionesNotificacionesCorreosDominios] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261110195858_CorreosDominios_NotificacionesConfigurables'
)
BEGIN
    CREATE INDEX [IX_DestinatariosNotificacionesCorreosDominios_CorreoElectronico] ON [DestinatariosNotificacionesCorreosDominios] ([CorreoElectronico]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261110195858_CorreosDominios_NotificacionesConfigurables'
)
BEGIN
    CREATE INDEX [IX_DestinatariosNotificacionesCorreosDominios_UserId] ON [DestinatariosNotificacionesCorreosDominios] ([UserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261110195858_CorreosDominios_NotificacionesConfigurables'
)
BEGIN
    CREATE UNIQUE INDEX [UX_CorreosDominios_Historial_NotificacionDiaria] ON [HistorialNotificacionesCorreosDominios] ([CorreoDominioId], [FechaCaducacion], [FechaAviso], [DestinatarioClave], [Canal]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261110195858_CorreosDominios_NotificacionesConfigurables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261110195858_CorreosDominios_NotificacionesConfigurables', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261110211159_CorreosDominios_TiposDestinatarios'
)
BEGIN
    ALTER TABLE [DestinatariosNotificacionesCorreosDominios] ADD [TipoDestinatario] nvarchar(30) NOT NULL DEFAULT N'Escalamiento';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261110211159_CorreosDominios_TiposDestinatarios'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261110211159_CorreosDominios_TiposDestinatarios', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261112191350_AddTimeDepartamentoActividades'
)
BEGIN
    CREATE TABLE [TimeIntegracion].[DepartamentoActividades] (
        [Id] bigint NOT NULL,
        [Nombre] nvarchar(191) NULL,
        [DepartamentoId] bigint NULL,
        [Descripcion] nvarchar(2000) NULL,
        [Estatus] tinyint NULL,
        [CreatedAt] datetime2 NULL,
        [UpdatedAt] datetime2 NULL,
        CONSTRAINT [PK_DepartamentoActividades] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261112191350_AddTimeDepartamentoActividades'
)
BEGIN
    CREATE INDEX [IX_DepartamentoActividades_DepartamentoId] ON [TimeIntegracion].[DepartamentoActividades] ([DepartamentoId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261112191350_AddTimeDepartamentoActividades'
)
BEGIN
    CREATE INDEX [IX_Actividades_DepartamentoActividadId] ON [TimeIntegracion].[Actividades] ([DepartamentoActividadId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261112191350_AddTimeDepartamentoActividades'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261112191350_AddTimeDepartamentoActividades', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119000901_AddBioTimeIntegration'
)
BEGIN
    CREATE TABLE [BioTimeChecadas] (
        [Id] bigint NOT NULL,
        [EmpCode] nvarchar(40) NOT NULL,
        [FechaHora] datetime2 NOT NULL,
        [PunchState] nvarchar(20) NULL,
        [VerifyType] int NULL,
        [TerminalSn] nvarchar(100) NULL,
        [SincronizadoUtc] datetime2 NOT NULL,
        CONSTRAINT [PK_BioTimeChecadas] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119000901_AddBioTimeIntegration'
)
BEGIN
    CREATE TABLE [BioTimeEmpleados] (
        [EmpCode] nvarchar(40) NOT NULL,
        [Nombre] nvarchar(200) NULL,
        [Apellidos] nvarchar(200) NULL,
        [Departamento] nvarchar(250) NULL,
        [Puesto] nvarchar(250) NULL,
        [ActualizadoUtc] datetime2 NOT NULL,
        CONSTRAINT [PK_BioTimeEmpleados] PRIMARY KEY ([EmpCode])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119000901_AddBioTimeIntegration'
)
BEGIN
    CREATE TABLE [BioTimeSincronizaciones] (
        [Id] bigint NOT NULL IDENTITY,
        [InicioUtc] datetime2 NOT NULL,
        [FinUtc] datetime2 NULL,
        [FechaInicioConsulta] datetime2 NOT NULL,
        [FechaFinConsulta] datetime2 NOT NULL,
        [Estado] nvarchar(30) NOT NULL,
        [EmpleadosProcesados] int NOT NULL,
        [ChecadasInsertadas] int NOT NULL,
        [Error] nvarchar(250) NULL,
        CONSTRAINT [PK_BioTimeSincronizaciones] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119000901_AddBioTimeIntegration'
)
BEGIN
    CREATE INDEX [IX_BioTimeChecadas_EmpCode] ON [BioTimeChecadas] ([EmpCode]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119000901_AddBioTimeIntegration'
)
BEGIN
    CREATE INDEX [IX_BioTimeChecadas_FechaHora_EmpCode] ON [BioTimeChecadas] ([FechaHora], [EmpCode]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119000901_AddBioTimeIntegration'
)
BEGIN
    CREATE INDEX [IX_BioTimeSincronizaciones_InicioUtc] ON [BioTimeSincronizaciones] ([InicioUtc]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119000901_AddBioTimeIntegration'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261119000901_AddBioTimeIntegration', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE TABLE [TH_FolioConsecutivos] (
        [Id] int NOT NULL IDENTITY,
        [Tipo] int NOT NULL,
        [Anio] int NOT NULL,
        [UltimoConsecutivo] int NOT NULL,
        [FechaActualizacionUtc] datetime2 NOT NULL,
        [RowVersion] rowversion NOT NULL,
        CONSTRAINT [PK_TH_FolioConsecutivos] PRIMARY KEY ([Id]),
        CONSTRAINT [CK_TH_Folios_Anio] CHECK ([Anio] >= 2000),
        CONSTRAINT [CK_TH_Folios_Consecutivo] CHECK ([UltimoConsecutivo] >= 0)
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE TABLE [TH_Solicitudes] (
        [Id] bigint NOT NULL IDENTITY,
        [Folio] nvarchar(40) NOT NULL,
        [Tipo] int NOT NULL,
        [Estatus] int NOT NULL,
        [EmpleadoId] int NOT NULL,
        [SolicitanteUserId] nvarchar(450) NOT NULL,
        [NumeroEmpleado] nvarchar(40) NOT NULL,
        [NombreSolicitante] nvarchar(250) NOT NULL,
        [AreaSolicitante] nvarchar(200) NULL,
        [OficinaSolicitante] nvarchar(200) NULL,
        [AtendidoPorUserId] nvarchar(450) NULL,
        [FechaEnvioUtc] datetime2 NOT NULL,
        [FechaInicioAtencionUtc] datetime2 NULL,
        [FechaRespuestaUtc] datetime2 NULL,
        [FechaCierreUtc] datetime2 NULL,
        [FechaActualizacionUtc] datetime2 NULL,
        [DiasObjetivoSla] int NULL,
        [FechaLimiteSlaUtc] datetime2 NULL,
        [RespondidaAutomaticamente] bit NOT NULL,
        [RowVersion] rowversion NOT NULL,
        CONSTRAINT [PK_TH_Solicitudes] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_TH_Solicitudes_AspNetUsers_AtendidoPorUserId] FOREIGN KEY ([AtendidoPorUserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_TH_Solicitudes_AspNetUsers_SolicitanteUserId] FOREIGN KEY ([SolicitanteUserId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_TH_Solicitudes_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE TABLE [TH_HistorialSolicitudes] (
        [Id] bigint NOT NULL IDENTITY,
        [SolicitudId] bigint NOT NULL,
        [UsuarioId] nvarchar(450) NULL,
        [RolEjecutor] nvarchar(100) NOT NULL,
        [Accion] nvarchar(100) NOT NULL,
        [EstatusAnterior] int NULL,
        [EstatusNuevo] int NULL,
        [Comentario] nvarchar(2000) NULL,
        [FechaHoraUtc] datetime2 NOT NULL,
        [EjecutadoPorSistema] bit NOT NULL,
        [IpOrigen] nvarchar(64) NULL,
        CONSTRAINT [PK_TH_HistorialSolicitudes] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_TH_HistorialSolicitudes_AspNetUsers_UsuarioId] FOREIGN KEY ([UsuarioId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_TH_HistorialSolicitudes_TH_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [TH_Solicitudes] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE TABLE [TH_Respuestas] (
        [Id] bigint NOT NULL IDENTITY,
        [SolicitudId] bigint NOT NULL,
        [TipoRespuesta] nvarchar(40) NOT NULL,
        [Contenido] nvarchar(4000) NULL,
        [UsuarioRespuestaId] nvarchar(450) NULL,
        [EsAutomatica] bit NOT NULL,
        [EsRespuestaFinal] bit NOT NULL,
        [FechaRespuestaUtc] datetime2 NOT NULL,
        CONSTRAINT [PK_TH_Respuestas] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_TH_Respuestas_AspNetUsers_UsuarioRespuestaId] FOREIGN KEY ([UsuarioRespuestaId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_TH_Respuestas_TH_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [TH_Solicitudes] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE TABLE [TH_Documentos] (
        [Id] bigint NOT NULL IDENTITY,
        [SolicitudId] bigint NOT NULL,
        [RespuestaId] bigint NULL,
        [NombreOriginal] nvarchar(260) NOT NULL,
        [NombreAlmacenado] nvarchar(100) NULL,
        [TipoContenido] nvarchar(150) NULL,
        [TamanoBytes] bigint NULL,
        [Origen] nvarchar(30) NOT NULL,
        [DriveId] nvarchar(300) NULL,
        [DriveItemId] nvarchar(500) NULL,
        [RutaAlmacenamiento] nvarchar(1000) NULL,
        [HashSha256] nvarchar(64) NULL,
        [Anio] int NULL,
        [Periodo] nvarchar(50) NULL,
        [Formato] nvarchar(15) NULL,
        [UsuarioCargaId] nvarchar(450) NULL,
        [FechaRegistroUtc] datetime2 NOT NULL,
        [EntregadoAlSolicitante] bit NOT NULL,
        [FechaEntregaUtc] datetime2 NULL,
        CONSTRAINT [PK_TH_Documentos] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_TH_Documentos_AspNetUsers_UsuarioCargaId] FOREIGN KEY ([UsuarioCargaId]) REFERENCES [AspNetUsers] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_TH_Documentos_TH_Respuestas_RespuestaId] FOREIGN KEY ([RespuestaId]) REFERENCES [TH_Respuestas] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_TH_Documentos_TH_Solicitudes_SolicitudId] FOREIGN KEY ([SolicitudId]) REFERENCES [TH_Solicitudes] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE INDEX [IX_TH_Documentos_DriveId_DriveItemId] ON [TH_Documentos] ([DriveId], [DriveItemId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE INDEX [IX_TH_Documentos_RespuestaId] ON [TH_Documentos] ([RespuestaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE INDEX [IX_TH_Documentos_SolicitudId_FechaRegistroUtc] ON [TH_Documentos] ([SolicitudId], [FechaRegistroUtc]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE INDEX [IX_TH_Documentos_UsuarioCargaId] ON [TH_Documentos] ([UsuarioCargaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE UNIQUE INDEX [IX_TH_FolioConsecutivos_Tipo_Anio] ON [TH_FolioConsecutivos] ([Tipo], [Anio]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE INDEX [IX_TH_HistorialSolicitudes_SolicitudId_FechaHoraUtc] ON [TH_HistorialSolicitudes] ([SolicitudId], [FechaHoraUtc]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE INDEX [IX_TH_HistorialSolicitudes_UsuarioId] ON [TH_HistorialSolicitudes] ([UsuarioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE INDEX [IX_TH_Respuestas_SolicitudId_FechaRespuestaUtc] ON [TH_Respuestas] ([SolicitudId], [FechaRespuestaUtc]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE INDEX [IX_TH_Respuestas_UsuarioRespuestaId] ON [TH_Respuestas] ([UsuarioRespuestaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE INDEX [IX_TH_Solicitudes_AtendidoPorUserId] ON [TH_Solicitudes] ([AtendidoPorUserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE INDEX [IX_TH_Solicitudes_EmpleadoId_FechaEnvioUtc] ON [TH_Solicitudes] ([EmpleadoId], [FechaEnvioUtc]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE UNIQUE INDEX [IX_TH_Solicitudes_Folio] ON [TH_Solicitudes] ([Folio]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE INDEX [IX_TH_Solicitudes_SolicitanteUserId] ON [TH_Solicitudes] ([SolicitanteUserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    CREATE INDEX [IX_TH_Solicitudes_Tipo_Estatus_FechaEnvioUtc] ON [TH_Solicitudes] ([Tipo], [Estatus], [FechaEnvioUtc]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261119202350_AddPortalSolicitudesTalentoHumano'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261119202350_AddPortalSolicitudesTalentoHumano', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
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
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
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
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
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
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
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
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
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
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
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
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
    CREATE INDEX [IX_RC_Auditoria_AfectadoUserId_FechaUtc] ON [RC_Auditoria] ([AfectadoUserId], [FechaUtc]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
    CREATE INDEX [IX_RC_Auditoria_FechaUtc] ON [RC_Auditoria] ([FechaUtc]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
    CREATE INDEX [IX_RC_AutorizacionesModalidades_OficinaId] ON [RC_AutorizacionesModalidades] ([OficinaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
    CREATE INDEX [IX_RC_AutorizacionesModalidades_UserId_FechaInicio_FechaFin] ON [RC_AutorizacionesModalidades] ([UserId], [FechaInicio], [FechaFin]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
    CREATE UNIQUE INDEX [IX_RC_Checadas_IdempotencyKey] ON [RC_Checadas] ([IdempotencyKey]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
    CREATE INDEX [IX_RC_Checadas_JornadaId_FechaHoraUtc] ON [RC_Checadas] ([JornadaId], [FechaHoraUtc]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
    CREATE INDEX [IX_RC_Checadas_UserId_FechaHoraUtc] ON [RC_Checadas] ([UserId], [FechaHoraUtc]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
    CREATE UNIQUE INDEX [IX_RC_Evidencias_ChecadaId] ON [RC_Evidencias] ([ChecadaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
    CREATE INDEX [IX_RC_Jornadas_EmpleadoId_InicioUtc] ON [RC_Jornadas] ([EmpleadoId], [InicioUtc]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [IX_RC_Jornadas_UserId] ON [RC_Jornadas] ([UserId]) WHERE [Estado] = ''Abierta''');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
    CREATE UNIQUE INDEX [IX_RC_OficinasGeocercas_OficinaId] ON [RC_OficinasGeocercas] ([OficinaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123033927_AddRelojChecadorDigital'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261123033927_AddRelojChecadorDigital', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123233210_VincularAusenciasConRelojChecador'
)
BEGIN
    ALTER TABLE [RC_AutorizacionesModalidades] ADD [AusenciaId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123233210_VincularAusenciasConRelojChecador'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [UX_RC_AutorizacionesModalidades_AusenciaId] ON [RC_AutorizacionesModalidades] ([AusenciaId]) WHERE [AusenciaId] IS NOT NULL');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261123233210_VincularAusenciasConRelojChecador'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261123233210_VincularAusenciasConRelojChecador', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261126205416_HU6_AdquisicionesRolesAreas'
)
BEGIN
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
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261126205416_HU6_AdquisicionesRolesAreas'
)
BEGIN
    CREATE INDEX [IX_ADQ_RolesAreas_Alcance] ON [ADQ_RolesAreas] ([AreaId], [Activo], [Eliminado]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261126205416_HU6_AdquisicionesRolesAreas'
)
BEGIN
    CREATE UNIQUE INDEX [UX_ADQ_RolesAreas_Rol_Area] ON [ADQ_RolesAreas] ([RolId], [AreaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261126205416_HU6_AdquisicionesRolesAreas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261126205416_HU6_AdquisicionesRolesAreas', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261126222419_HU6_AdquisicionesAprobadoresPorArea'
)
BEGIN
    ALTER TABLE [ADQ_ConfiguracionAprobacionPresupuestal] ADD [AreaId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261126222419_HU6_AdquisicionesAprobadoresPorArea'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [UX_ADQ_Configuracion_Area_Orden] ON [ADQ_ConfiguracionAprobacionPresupuestal] ([AreaId], [Orden]) WHERE [AreaId] IS NOT NULL AND [Eliminado] = 0');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261126222419_HU6_AdquisicionesAprobadoresPorArea'
)
BEGIN
    ALTER TABLE [ADQ_ConfiguracionAprobacionPresupuestal] ADD CONSTRAINT [FK_ADQ_ConfiguracionAprobacionPresupuestal_Areas_AreaId] FOREIGN KEY ([AreaId]) REFERENCES [Areas] ([Id]) ON DELETE NO ACTION;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261126222419_HU6_AdquisicionesAprobadoresPorArea'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261126222419_HU6_AdquisicionesAprobadoresPorArea', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261127005520_HU6_AdquisicionesAutoautorizacion'
)
BEGIN
    ALTER TABLE [ADQ_PermisosUsuarios] ADD [PuedeAutoAutorizarSolicitud] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261127005520_HU6_AdquisicionesAutoautorizacion'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261127005520_HU6_AdquisicionesAutoautorizacion', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202192359_AddDetallesSolicitudesTH'
)
BEGIN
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
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202192359_AddDetallesSolicitudesTH'
)
BEGIN
    CREATE UNIQUE INDEX [UX_TH_DetallesSolicitudes_SolicitudId] ON [TH_DetallesSolicitudes] ([SolicitudId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202192359_AddDetallesSolicitudesTH'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261202192359_AddDetallesSolicitudesTH', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202233741_AddIdempotenciaSolicitudesTH'
)
BEGIN
    ALTER TABLE [TH_Solicitudes] ADD [ClaveIdempotencia] nvarchar(36) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202233741_AddIdempotenciaSolicitudesTH'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [UX_TH_Solicitudes_Usuario_ClaveIdempotencia] ON [TH_Solicitudes] ([SolicitanteUserId], [ClaveIdempotencia]) WHERE [ClaveIdempotencia] IS NOT NULL');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202233741_AddIdempotenciaSolicitudesTH'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261202233741_AddIdempotenciaSolicitudesTH', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    EXEC(N'UPDATE [PoliticasVacacionesDetalles] SET [DiasAguinaldo] = 20.0
    WHERE [Id] = 1;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    EXEC(N'UPDATE [PoliticasVacacionesDetalles] SET [DiasAguinaldo] = 20.0
    WHERE [Id] = 2;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    EXEC(N'UPDATE [PoliticasVacacionesDetalles] SET [DiasAguinaldo] = 20.0
    WHERE [Id] = 3;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    EXEC(N'UPDATE [PoliticasVacacionesDetalles] SET [DiasAguinaldo] = 20.0
    WHERE [Id] = 4;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    EXEC(N'UPDATE [PoliticasVacacionesDetalles] SET [DiasAguinaldo] = 20.0
    WHERE [Id] = 5;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    EXEC(N'UPDATE [PoliticasVacacionesDetalles] SET [DiasAguinaldo] = 20.0
    WHERE [Id] = 6;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    EXEC(N'UPDATE [PoliticasVacacionesDetalles] SET [DiasAguinaldo] = 20.0
    WHERE [Id] = 7;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    EXEC(N'UPDATE [PoliticasVacacionesDetalles] SET [DiasAguinaldo] = 20.0
    WHERE [Id] = 8;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    EXEC(N'UPDATE [PoliticasVacacionesDetalles] SET [DiasAguinaldo] = 20.0
    WHERE [Id] = 9;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    EXEC(N'UPDATE [PoliticasVacacionesDetalles] SET [DiasAguinaldo] = 20.0
    WHERE [Id] = 10;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    EXEC(N'UPDATE [PoliticasVacacionesDetalles] SET [DiasAguinaldo] = 20.0
    WHERE [Id] = 11;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    EXEC(N'UPDATE [PoliticasVacacionesDetalles] SET [DiasAguinaldo] = 20.0
    WHERE [Id] = 12;
    SELECT @@ROWCOUNT');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261202235829_UpdatePoliticaVacacionesDiasAguinaldo20', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261203164059_AddAjustesIndividualesSaldoVacaciones'
)
BEGIN
    CREATE TABLE [AjustesSaldosVacaciones] (
        [Id] int NOT NULL IDENTITY,
        [EmpleadoId] int NOT NULL,
        [SaldoAnterior] decimal(18,2) NOT NULL,
        [SaldoNuevo] decimal(18,2) NOT NULL,
        [DiasAjuste] decimal(18,2) NOT NULL,
        [Motivo] nvarchar(500) NOT NULL,
        [UsuarioId] nvarchar(450) NOT NULL,
        [UsuarioEjecutor] nvarchar(256) NOT NULL,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT [PK_AjustesSaldosVacaciones] PRIMARY KEY ([Id]),
        CONSTRAINT [CK_AjustesSaldosVacaciones_Consistencia] CHECK ([DiasAjuste] = [SaldoNuevo] - [SaldoAnterior]),
        CONSTRAINT [CK_AjustesSaldosVacaciones_DiasAjuste] CHECK ([DiasAjuste] <> 0),
        CONSTRAINT [CK_AjustesSaldosVacaciones_SaldoNuevo] CHECK ([SaldoNuevo] >= 0),
        CONSTRAINT [FK_AjustesSaldosVacaciones_Empleados_EmpleadoId] FOREIGN KEY ([EmpleadoId]) REFERENCES [Empleados] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261203164059_AddAjustesIndividualesSaldoVacaciones'
)
BEGIN
    CREATE INDEX [IX_AjustesSaldosVacaciones_Empleado_Fecha] ON [AjustesSaldosVacaciones] ([EmpleadoId], [FechaCreacion]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261203164059_AddAjustesIndividualesSaldoVacaciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261203164059_AddAjustesIndividualesSaldoVacaciones', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261203183723_AddAdquisicionesNivelesAprobacionOpcionalesHu7'
)
BEGIN
    DECLARE @var89 sysname;
    SELECT @var89 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ADQ_ConfiguracionAprobacionPresupuestal]') AND [c].[name] = N'UsuarioResponsableId');
    IF @var89 IS NOT NULL EXEC(N'ALTER TABLE [ADQ_ConfiguracionAprobacionPresupuestal] DROP CONSTRAINT [' + @var89 + '];');
    ALTER TABLE [ADQ_ConfiguracionAprobacionPresupuestal] ALTER COLUMN [UsuarioResponsableId] nvarchar(450) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261203183723_AddAdquisicionesNivelesAprobacionOpcionalesHu7'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261203183723_AddAdquisicionesNivelesAprobacionOpcionalesHu7', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207195422_AddAdquisicionesDobleValidacionHu8'
)
BEGIN
    ALTER TABLE [ADQ_Solicitudes] ADD [VersionFlujo] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207195422_AddAdquisicionesDobleValidacionHu8'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[ADQ_Estatus]'))
        SET IDENTITY_INSERT [ADQ_Estatus] ON;
    EXEC(N'INSERT INTO [ADQ_Estatus] ([Id], [Activo], [Codigo], [Descripcion], [Nombre], [Orden])
    VALUES (18, CAST(1 AS bit), N''PENDIENTE_REVISION_INICIAL'', N''Solicitud recibida por Adquisiciones central, pendiente de revisión y envío al jefe directo.'', N''Pendiente de revisión inicial de Adquisiciones'', 18),
    (19, CAST(1 AS bit), N''PENDIENTE_VALIDACION_FINAL'', N''Solicitud aprobada por el jefe directo, pendiente de validación final de Adquisiciones central.'', N''Pendiente de validación final de Adquisiciones'', 19)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'Id', N'Activo', N'Codigo', N'Descripcion', N'Nombre', N'Orden') AND [object_id] = OBJECT_ID(N'[ADQ_Estatus]'))
        SET IDENTITY_INSERT [ADQ_Estatus] OFF;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261207195422_AddAdquisicionesDobleValidacionHu8'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261207195422_AddAdquisicionesDobleValidacionHu8', N'8.0.7');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209170642_AddBioTimeTerminalesOficinas'
)
BEGIN
    ALTER TABLE [BioTimeChecadas] ADD [AreaAlias] nvarchar(150) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209170642_AddBioTimeTerminalesOficinas'
)
BEGIN
    ALTER TABLE [BioTimeChecadas] ADD [OficinaId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209170642_AddBioTimeTerminalesOficinas'
)
BEGIN
    ALTER TABLE [BioTimeChecadas] ADD [TerminalAlias] nvarchar(150) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209170642_AddBioTimeTerminalesOficinas'
)
BEGIN
    CREATE TABLE [dbo].[RC_TerminalesBioTime] (
        [Id] int NOT NULL IDENTITY,
        [TerminalSn] nvarchar(100) NOT NULL,
        [NombreTerminal] nvarchar(150) NULL,
        [ModeloTerminal] nvarchar(150) NULL,
        [AreaBioTimeId] int NULL,
        [CodigoAreaBioTime] nvarchar(100) NULL,
        [NombreAreaBioTime] nvarchar(150) NULL,
        [OficinaId] int NULL,
        [Activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [CreadoUtc] datetime2 NOT NULL DEFAULT (SYSUTCDATETIME()),
        [ActualizadoUtc] datetime2 NULL,
        [ActualizadoPorUserId] nvarchar(450) NULL,
        CONSTRAINT [PK_RC_TerminalesBioTime] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_RC_TerminalesBioTime_Oficinas_OficinaId] FOREIGN KEY ([OficinaId]) REFERENCES [Oficinas] ([Id]) ON DELETE NO ACTION
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209170642_AddBioTimeTerminalesOficinas'
)
BEGIN
    CREATE INDEX [IX_BioTimeChecadas_OficinaId_FechaHora] ON [BioTimeChecadas] ([OficinaId], [FechaHora]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209170642_AddBioTimeTerminalesOficinas'
)
BEGIN
    CREATE INDEX [IX_RC_TerminalesBioTime_OficinaId] ON [dbo].[RC_TerminalesBioTime] ([OficinaId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209170642_AddBioTimeTerminalesOficinas'
)
BEGIN
    CREATE UNIQUE INDEX [UX_RC_TerminalesBioTime_TerminalSn] ON [dbo].[RC_TerminalesBioTime] ([TerminalSn]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209170642_AddBioTimeTerminalesOficinas'
)
BEGIN
    ALTER TABLE [BioTimeChecadas] ADD CONSTRAINT [FK_BioTimeChecadas_Oficinas_OficinaId] FOREIGN KEY ([OficinaId]) REFERENCES [Oficinas] ([Id]) ON DELETE NO ACTION;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261209170642_AddBioTimeTerminalesOficinas'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261209170642_AddBioTimeTerminalesOficinas', N'8.0.7');
END;
GO

COMMIT;
GO


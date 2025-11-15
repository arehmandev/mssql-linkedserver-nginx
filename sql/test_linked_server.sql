-- test_linked_server.sql
-- Creates a linked server named mssql2_proxy that points to the second SQL instance
-- using the nginx proxy (host:1434) and runs a test query.

-- Drop if exists
IF EXISTS (SELECT * FROM sys.servers WHERE name = N'mssql2_proxy')
BEGIN
    EXEC sp_dropserver @server = N'mssql2_proxy', @droplogins = 'droplogins';
END
GO

-- Create linked server pointing to host.docker.internal:1434 (nginx proxy to mssql2)
EXEC sp_addlinkedserver @server = N'mssql2_proxy', @srvproduct = N'', @provider = N'SQLNCLI', @datasrc = N'host.docker.internal,1434';
GO

-- Configure remote login (map all local logins to remote sa)
EXEC sp_addlinkedsrvlogin @rmtsrvname = N'mssql2_proxy', @useself = N'False', @locallogin = NULL, @rmtuser = N'sa', @rmtpassword = N'YourStrong!Passw0rd';
GO

-- Verify linked server by running a simple query on the remote server
SELECT * FROM OPENQUERY(mssql2_proxy, 'SELECT @@SERVERNAME AS servername, DB_NAME() AS db');
GO
